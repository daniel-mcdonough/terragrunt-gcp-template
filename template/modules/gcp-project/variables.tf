variable "create_project" {
  description = "Whether to create a new GCP project"
  type        = bool
  default     = true
}

variable "project_id" {
  description = "The GCP project ID (required if create_project is false, optional if true)"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "The GCP project name (defaults to project_prefix-environment if not specified)"
  type        = string
  default     = ""
}

variable "project_prefix" {
  description = "Prefix for the project name and ID"
  type        = string
  default     = "my-project"
}

variable "org_id" {
  description = "The organization ID (required if create_project is true)"
  type        = string
  default     = ""
}

variable "billing_account" {
  description = "The billing account ID (required if create_project is true)"
  type        = string
  default     = ""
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

variable "machine_type" {
  description = "Machine type for compute instances"
  type        = string
  default     = "e2-micro"
}

variable "min_replicas" {
  description = "Minimum number of replicas"
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of replicas"
  type        = number
  default     = 3
}

# Firewall configuration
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
  default     = true
}

variable "enable_firewall_health_checks" {
  description = "Allow Google Cloud health check probes"
  type        = bool
  default     = true
}

# Private Service Access (for Cloud SQL, AlloyDB, Memorystore, etc.)
variable "enable_private_service_access" {
  description = "Enable Private Service Access for managed databases"
  type        = bool
  default     = true
}

variable "private_service_cidr" {
  description = "CIDR range for Private Service Access (must be /16 or larger)"
  type        = string
  default     = "10.3.0.0/16"
}

# IAM Bindings
variable "iam_bindings" {
  description = "Map of principals to list of roles to grant at project level"
  type        = map(list(string))
  default     = {}
  # Example:
  # {
  #   "serviceAccount:my-sa@project.iam.gserviceaccount.com" = ["roles/compute.viewer", "roles/storage.objectViewer"]
  #   "user:developer@example.com" = ["roles/viewer"]
  # }
}

# Labels
variable "default_labels" {
  description = "Default labels to apply to all resources (merged with resource-specific labels)"
  type        = map(string)
  default     = {}
}

variable "extra_labels" {
  description = "Additional labels for this specific deployment"
  type        = map(string)
  default     = {}
}