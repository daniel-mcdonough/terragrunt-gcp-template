# =============================================================================
# Project Settings
# =============================================================================

variable "create_project" {
  description = "Whether to create a new GCP project"
  type        = bool
  default     = false
}

variable "project_id" {
  description = "GCP project ID (required if create_project is false)"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Project display name (only used if create_project is true)"
  type        = string
  default     = ""
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., 'urlshortener')"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "org_id" {
  description = "GCP organization ID (optional, for project creation)"
  type        = string
  default     = ""
}

variable "billing_account" {
  description = "GCP billing account (required if create_project is true)"
  type        = string
  default     = ""
}

# =============================================================================
# Networking
# =============================================================================

variable "network_name" {
  description = "VPC network name (only used if create_project is false)"
  type        = string
  default     = ""
}

variable "subnet_cidr" {
  description = "CIDR range for the subnet"
  type        = string
  default     = "10.0.0.0/24"
}

variable "pods_cidr" {
  description = "CIDR range for GKE pods"
  type        = string
  default     = "10.1.0.0/16"
}

variable "services_cidr" {
  description = "CIDR range for GKE services"
  type        = string
  default     = "10.2.0.0/16"
}

variable "private_service_cidr" {
  description = "CIDR range for Private Service Access"
  type        = string
  default     = "10.3.0.0/16"
}

# =============================================================================
# Firewall
# =============================================================================

variable "enable_firewall_internal" {
  description = "Allow all traffic between instances in the VPC"
  type        = bool
  default     = true
}

variable "enable_firewall_iap_ssh" {
  description = "Allow SSH access via Identity-Aware Proxy"
  type        = bool
  default     = true
}

variable "enable_firewall_iap_rdp" {
  description = "Allow RDP access via Identity-Aware Proxy"
  type        = bool
  default     = false
}

variable "enable_firewall_health_checks" {
  description = "Allow Google Cloud health check probes"
  type        = bool
  default     = true
}

variable "enable_private_service_access" {
  description = "Enable Private Service Access for managed databases"
  type        = bool
  default     = true
}

# =============================================================================
# VPC Connector (for Cloud Run)
# =============================================================================

variable "create_vpc_connector" {
  description = "Create a VPC connector for Cloud Run"
  type        = bool
  default     = true
}

variable "vpc_connector_cidr" {
  description = "CIDR range for VPC connector"
  type        = string
  default     = "10.8.0.0/28"
}

variable "vpc_connector_min_instances" {
  description = "Minimum instances for VPC connector"
  type        = number
  default     = 2
}

variable "vpc_connector_max_instances" {
  description = "Maximum instances for VPC connector"
  type        = number
  default     = 3
}

# =============================================================================
# APIs
# =============================================================================

variable "enable_cloud_run_api" {
  description = "Enable Cloud Run API"
  type        = bool
  default     = true
}

variable "enable_sql_admin_api" {
  description = "Enable Cloud SQL Admin API"
  type        = bool
  default     = true
}

# =============================================================================
# Service Account
# =============================================================================

variable "runtime_sa_roles" {
  description = "IAM roles to grant to the runtime service account"
  type        = list(string)
  default = [
    "roles/cloudsql.client",
    "roles/storage.objectUser",
    "roles/logging.logWriter",
    "roles/cloudtrace.agent",
  ]
}

# =============================================================================
# IAM
# =============================================================================

variable "iam_bindings" {
  description = "Map of principals to list of roles to grant at project level"
  type        = map(list(string))
  default     = {}
}

# =============================================================================
# Labels
# =============================================================================

variable "default_labels" {
  description = "Default labels to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "extra_labels" {
  description = "Additional labels for this deployment"
  type        = map(string)
  default     = {}
}
