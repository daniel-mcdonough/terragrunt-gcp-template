locals {
  # Google's IAP IP range for tunneling
  iap_cidr = "35.235.240.0/20"

  # Google's health check IP ranges
  health_check_cidrs = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  common_labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

# Allow all internal traffic within the VPC
resource "google_compute_firewall" "allow_internal" {
  count = var.enable_internal_traffic ? 1 : 0

  name        = "${var.network_name}-allow-internal"
  project     = var.project_id
  network     = var.network_name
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

  source_ranges = ["10.0.0.0/8"]
}

# Allow SSH via Identity-Aware Proxy
resource "google_compute_firewall" "allow_iap_ssh" {
  count = var.enable_iap_ssh ? 1 : 0

  name        = "${var.network_name}-allow-iap-ssh"
  project     = var.project_id
  network     = var.network_name
  description = "Allow SSH access via Identity-Aware Proxy"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [local.iap_cidr]
  target_tags   = ["allow-ssh"]
}

# Allow RDP via Identity-Aware Proxy
resource "google_compute_firewall" "allow_iap_rdp" {
  count = var.enable_iap_rdp ? 1 : 0

  name        = "${var.network_name}-allow-iap-rdp"
  project     = var.project_id
  network     = var.network_name
  description = "Allow RDP access via Identity-Aware Proxy"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }

  source_ranges = [local.iap_cidr]
  target_tags   = ["allow-rdp"]
}

# Allow Google Cloud health check probes
resource "google_compute_firewall" "allow_health_checks" {
  count = var.enable_health_checks ? 1 : 0

  name        = "${var.network_name}-allow-health-checks"
  project     = var.project_id
  network     = var.network_name
  description = "Allow health check probes from Google Cloud load balancers"
  priority    = 1000
  direction   = "INGRESS"

  allow {
    protocol = "tcp"
  }

  source_ranges = local.health_check_cidrs
  target_tags   = ["allow-health-check"]
}

# Allow all egress to internet (explicit rule)
resource "google_compute_firewall" "allow_egress_internet" {
  count = var.enable_egress_internet ? 1 : 0

  name        = "${var.network_name}-allow-egress-internet"
  project     = var.project_id
  network     = var.network_name
  description = "Allow all egress traffic to the internet"
  priority    = 1000
  direction   = "EGRESS"

  allow {
    protocol = "all"
  }

  destination_ranges = ["0.0.0.0/0"]
}

# Custom firewall rules
resource "google_compute_firewall" "custom" {
  for_each = { for rule in var.custom_rules : rule.name => rule }

  name        = "${var.network_name}-${each.value.name}"
  project     = var.project_id
  network     = var.network_name
  description = each.value.description
  priority    = each.value.priority
  direction   = each.value.direction

  dynamic "allow" {
    for_each = each.value.allow
    content {
      protocol = allow.value.protocol
      ports    = allow.value.ports
    }
  }

  source_ranges      = each.value.direction == "INGRESS" ? each.value.ranges : null
  destination_ranges = each.value.direction == "EGRESS" ? each.value.ranges : null
  target_tags        = length(each.value.target_tags) > 0 ? each.value.target_tags : null
  source_tags        = each.value.direction == "INGRESS" && length(each.value.source_tags) > 0 ? each.value.source_tags : null
}
