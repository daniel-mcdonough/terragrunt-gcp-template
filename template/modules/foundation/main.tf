# Foundation Module
# Composes project, networking, and service account for a complete environment setup

locals {
  # Use provided project_id or get it from created project
  project_id = var.create_project ? module.gcp_project[0].project_id : var.project_id

  common_labels = merge(
    var.default_labels,
    {
      environment = var.environment
    },
    var.extra_labels
  )
}

# =============================================================================
# Project + VPC (optional)
# =============================================================================

module "gcp_project" {
  count  = var.create_project ? 1 : 0
  source = "../gcp-project"

  create_project  = true
  project_id      = var.project_id
  project_name    = var.project_name
  project_prefix  = var.naming_prefix
  org_id          = var.org_id
  billing_account = var.billing_account
  environment     = var.environment
  region          = var.region

  # Networking
  subnet_cidr          = var.subnet_cidr
  pods_cidr            = var.pods_cidr
  services_cidr        = var.services_cidr
  private_service_cidr = var.private_service_cidr

  # Firewall
  enable_firewall_internal      = var.enable_firewall_internal
  enable_firewall_iap_ssh       = var.enable_firewall_iap_ssh
  enable_firewall_iap_rdp       = var.enable_firewall_iap_rdp
  enable_firewall_health_checks = var.enable_firewall_health_checks
  enable_private_service_access = var.enable_private_service_access

  # Labels
  default_labels = local.common_labels
  extra_labels   = var.extra_labels

  # IAM
  iam_bindings = var.iam_bindings
}

# =============================================================================
# Runtime Service Account
# =============================================================================

module "runtime_sa" {
  source = "../shared/service-account"

  project_id   = local.project_id
  account_id   = "${var.naming_prefix}-${var.environment}-runtime"
  display_name = "${var.naming_prefix} ${var.environment} Runtime SA"
  description  = "Runtime service account for ${var.environment} workloads"

  project_roles = var.runtime_sa_roles

  depends_on = [module.gcp_project]
}

# =============================================================================
# Enable Additional APIs
# =============================================================================

resource "google_project_service" "run" {
  count   = var.enable_cloud_run_api ? 1 : 0
  project = local.project_id
  service = "run.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false

  depends_on = [module.gcp_project]
}

resource "google_project_service" "sql_admin" {
  count   = var.enable_sql_admin_api ? 1 : 0
  project = local.project_id
  service = "sqladmin.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false

  depends_on = [module.gcp_project]
}

# =============================================================================
# VPC Connector for Cloud Run (optional)
# =============================================================================

resource "google_vpc_access_connector" "main" {
  count = var.create_vpc_connector ? 1 : 0

  name          = "${var.naming_prefix}-${var.environment}-connector"
  project       = local.project_id
  region        = var.region
  network       = var.create_project ? module.gcp_project[0].network_name : var.network_name
  ip_cidr_range = var.vpc_connector_cidr

  min_instances = var.vpc_connector_min_instances
  max_instances = var.vpc_connector_max_instances

  depends_on = [module.gcp_project, google_project_service.run]
}
