# GCP Project Module
# This module creates a complete GCP project setup with common resources

locals {
  # Build project ID: prefix-env-suffix or env-suffix if no prefix
  project_id_base = var.project_prefix != "" ? "${var.project_prefix}-${var.environment}" : var.environment

  # Compute project ID for labels before project creation (avoids cycle)
  computed_project_id = var.project_id != "" ? var.project_id : (
    var.create_project ? "${local.project_id_base}-${random_id.project_suffix[0].hex}" : ""
  )
  # Actual project ID (for use after project exists)
  project_id = var.create_project ? google_project.project[0].project_id : var.project_id

  # Merge labels: default_labels <- resource labels <- extra_labels
  # Later maps override earlier ones
  common_labels = merge(
    var.default_labels,
    {
      project = local.computed_project_id
    },
    var.extra_labels
  )
}

# Create GCP Project (optional)
resource "google_project" "project" {
  count           = var.create_project ? 1 : 0
  name            = var.project_name != "" ? var.project_name : "${local.project_id_base} project"
  project_id      = var.project_id != "" ? var.project_id : "${local.project_id_base}-${random_id.project_suffix[0].hex}"
  org_id          = var.org_id != "" ? var.org_id : null
  billing_account = var.billing_account

  labels = local.common_labels

  lifecycle {
    prevent_destroy = true
  }
}

# Random suffix for project ID uniqueness
resource "random_id" "project_suffix" {
  count       = var.create_project && var.project_id == "" ? 1 : 0
  byte_length = 3 # 6 hex characters
}

# Enable required APIs
resource "google_project_service" "required_apis" {
  for_each = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "storage-api.googleapis.com",
    "cloudbuild.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "servicenetworking.googleapis.com"
  ])

  project = local.project_id
  service = each.value

  disable_dependent_services = true
}

# VPC Network
resource "google_compute_network" "main" {
  name                    = "${local.project_id}-vpc"
  auto_create_subnetworks = false
  project                 = local.project_id

  depends_on = [google_project_service.required_apis]
}

# Subnet
resource "google_compute_subnetwork" "main" {
  name          = "${local.project_id}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.main.id
  project       = local.project_id

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = var.services_cidr
  }
}

# Cloud NAT for private instances
resource "google_compute_router" "main" {
  name    = "${local.project_id}-router"
  region  = var.region
  network = google_compute_network.main.id
  project = local.project_id
}

resource "google_compute_router_nat" "main" {
  name                               = "${local.project_id}-nat"
  router                             = google_compute_router.main.name
  region                             = var.region
  project                            = local.project_id
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# =============================================================================
# Private Service Access (for Cloud SQL, AlloyDB, Memorystore, etc.)
# =============================================================================

# Reserve IP range for Google managed services
resource "google_compute_global_address" "private_service_range" {
  count = var.enable_private_service_access ? 1 : 0

  name          = "${local.project_id}-private-service-range"
  project       = local.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = tonumber(split("/", var.private_service_cidr)[1])
  address       = split("/", var.private_service_cidr)[0]
  network       = google_compute_network.main.id

  depends_on = [google_project_service.required_apis]
}

# Create private connection to Google services
resource "google_service_networking_connection" "private_service_connection" {
  count = var.enable_private_service_access ? 1 : 0

  network                 = google_compute_network.main.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_service_range[0].name]

  depends_on = [google_project_service.required_apis]
}

# =============================================================================
# Firewall Rules
# =============================================================================

locals {
  # Google's IAP IP range for secure tunneling
  iap_cidr = "35.235.240.0/20"

  # Google's health check IP ranges (load balancers, managed instance groups)
  health_check_cidrs = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]
}

# Allow all internal traffic within the VPC
resource "google_compute_firewall" "allow_internal" {
  count = var.enable_firewall_internal ? 1 : 0

  name        = "${google_compute_network.main.name}-allow-internal"
  project     = local.project_id
  network     = google_compute_network.main.name
  description = "Allow all traffic between instances in the VPC"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.subnet_cidr, var.pods_cidr, var.services_cidr]

  depends_on = [google_project_service.required_apis]
}

# Allow SSH via Identity-Aware Proxy (more secure than opening port 22 publicly)
resource "google_compute_firewall" "allow_iap_ssh" {
  count = var.enable_firewall_iap_ssh ? 1 : 0

  name        = "${google_compute_network.main.name}-allow-iap-ssh"
  project     = local.project_id
  network     = google_compute_network.main.name
  description = "Allow SSH access via Identity-Aware Proxy"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [local.iap_cidr]
  target_tags   = ["allow-ssh"]

  depends_on = [google_project_service.required_apis]
}

# Allow RDP via Identity-Aware Proxy (for Windows instances)
resource "google_compute_firewall" "allow_iap_rdp" {
  count = var.enable_firewall_iap_rdp ? 1 : 0

  name        = "${google_compute_network.main.name}-allow-iap-rdp"
  project     = local.project_id
  network     = google_compute_network.main.name
  description = "Allow RDP access via Identity-Aware Proxy"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }

  source_ranges = [local.iap_cidr]
  target_tags   = ["allow-rdp"]

  depends_on = [google_project_service.required_apis]
}

# Allow Google Cloud health check probes (required for load balancers)
resource "google_compute_firewall" "allow_health_checks" {
  count = var.enable_firewall_health_checks ? 1 : 0

  name        = "${google_compute_network.main.name}-allow-health-checks"
  project     = local.project_id
  network     = google_compute_network.main.name
  description = "Allow health check probes from Google Cloud load balancers"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
  }

  source_ranges = local.health_check_cidrs
  target_tags   = ["allow-health-check"]

  depends_on = [google_project_service.required_apis]
}

# =============================================================================
# IAM Bindings
# =============================================================================

locals {
  # Flatten the iam_bindings map into a list of {principal, role} pairs
  iam_bindings_flat = flatten([
    for principal, roles in var.iam_bindings : [
      for role in roles : {
        principal = principal
        role      = role
      }
    ]
  ])
}

# Grant project-level IAM roles
resource "google_project_iam_member" "bindings" {
  for_each = {
    for binding in local.iam_bindings_flat :
    "${binding.principal}-${binding.role}" => binding
  }

  project = local.project_id
  role    = each.value.role
  member  = each.value.principal

  depends_on = [google_project.project]
}