variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}

variable "name" {
  description = "Name of the Cloud SQL instance"
  type        = string
}

variable "database_version" {
  description = "Database version (POSTGRES_15, POSTGRES_14, MYSQL_8_0, etc.)"
  type        = string
  default     = "POSTGRES_15"
}

variable "tier" {
  description = "Machine tier (db-f1-micro, db-g1-small, db-custom-2-4096, etc.)"
  type        = string
  default     = "db-f1-micro"
}

variable "disk_size" {
  description = "Disk size in GB"
  type        = number
  default     = 10
}

variable "disk_type" {
  description = "Disk type (PD_SSD or PD_HDD)"
  type        = string
  default     = "PD_SSD"
}

variable "disk_autoresize" {
  description = "Enable disk autoresize"
  type        = bool
  default     = true
}

variable "disk_autoresize_limit" {
  description = "Maximum disk size for autoresize (0 = unlimited)"
  type        = number
  default     = 0
}

# Networking
variable "network_self_link" {
  description = "Self-link of the VPC network for private IP"
  type        = string
}

variable "private_service_connection_id" {
  description = "ID of the private service connection (ensures Cloud SQL waits for PSA)"
  type        = string
  default     = null
}

variable "ssl_mode" {
  description = "SSL mode (ALLOW_UNENCRYPTED_AND_ENCRYPTED, ENCRYPTED_ONLY, TRUSTED_CLIENT_CERTIFICATE_REQUIRED)"
  type        = string
  default     = "ENCRYPTED_ONLY"
}

variable "ipv4_enabled" {
  description = "Enable public IP (not recommended)"
  type        = bool
  default     = false
}

variable "authorized_networks" {
  description = "Authorized networks for public IP access"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

# High Availability
variable "availability_type" {
  description = "Availability type (ZONAL or REGIONAL for HA)"
  type        = string
  default     = "ZONAL"
}

# Backup
variable "backup_enabled" {
  description = "Enable automated backups"
  type        = bool
  default     = true
}

variable "backup_start_time" {
  description = "Start time for backups (HH:MM format, UTC)"
  type        = string
  default     = "03:00"
}

variable "backup_location" {
  description = "Backup location (region)"
  type        = string
  default     = null
}

variable "point_in_time_recovery_enabled" {
  description = "Enable point-in-time recovery"
  type        = bool
  default     = true
}

variable "transaction_log_retention_days" {
  description = "Days to retain transaction logs (1-7)"
  type        = number
  default     = 7
}

variable "retained_backups" {
  description = "Number of backups to retain"
  type        = number
  default     = 7
}

# Maintenance
variable "maintenance_window_day" {
  description = "Day for maintenance window (1=Mon, 7=Sun)"
  type        = number
  default     = 7
}

variable "maintenance_window_hour" {
  description = "Hour for maintenance window (0-23, UTC)"
  type        = number
  default     = 3
}

variable "maintenance_window_update_track" {
  description = "Update track (stable, canary)"
  type        = string
  default     = "stable"
}

# Database and User
variable "database_name" {
  description = "Name of the default database to create"
  type        = string
  default     = "app"
}

variable "database_user" {
  description = "Name of the default database user"
  type        = string
  default     = "app"
}

variable "database_flags" {
  description = "Database flags"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

# Deletion protection
variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

# IAM Access
variable "iam_users" {
  description = "List of IAM principals for database user access (e.g., user:email@example.com, serviceAccount:sa@project.iam.gserviceaccount.com)"
  type        = list(string)
  default     = []
}

variable "iam_admins" {
  description = "List of IAM principals for database admin access"
  type        = list(string)
  default     = []
}

variable "enable_iam_authentication" {
  description = "Enable IAM database authentication (allows IAM users to authenticate without passwords)"
  type        = bool
  default     = true
}

# Labels
variable "default_labels" {
  description = "Default labels from environment"
  type        = map(string)
  default     = {}
}

variable "extra_labels" {
  description = "Additional labels for this instance"
  type        = map(string)
  default     = {}
}
