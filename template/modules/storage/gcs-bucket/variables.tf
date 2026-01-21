variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region (used by provider)"
  type        = string
  default     = "us-central1"
}

variable "name" {
  description = "Bucket name (must be globally unique)"
  type        = string
}

variable "location" {
  description = "Bucket location (region or multi-region)"
  type        = string
  default     = "US"
}

variable "storage_class" {
  description = "Storage class (STANDARD, NEARLINE, COLDLINE, ARCHIVE)"
  type        = string
  default     = "STANDARD"
}

variable "force_destroy" {
  description = "Allow bucket deletion even if not empty"
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Enable object versioning"
  type        = bool
  default     = false
}

variable "lifecycle_rules" {
  description = "Lifecycle rules for the bucket"
  type = list(object({
    action_type           = string
    storage_class         = optional(string)
    age                   = optional(number)
    num_newer_versions    = optional(number)
    matches_storage_class = optional(list(string))
  }))
  default = []
}

# CORS configuration
variable "cors_origins" {
  description = "CORS allowed origins (null to disable CORS)"
  type        = list(string)
  default     = null
}

variable "cors_methods" {
  description = "CORS allowed methods"
  type        = list(string)
  default     = ["GET", "HEAD", "PUT", "POST", "DELETE"]
}

variable "cors_response_headers" {
  description = "CORS allowed response headers"
  type        = list(string)
  default     = ["*"]
}

variable "cors_max_age_seconds" {
  description = "CORS max age in seconds"
  type        = number
  default     = 3600
}

# IAM access
variable "readers" {
  description = "List of IAM members with read access"
  type        = list(string)
  default     = []
}

variable "writers" {
  description = "List of IAM members with read/write access"
  type        = list(string)
  default     = []
}

variable "admins" {
  description = "List of IAM members with admin access"
  type        = list(string)
  default     = []
}

# Labels
variable "default_labels" {
  description = "Default labels from environment"
  type        = map(string)
  default     = {}
}

variable "extra_labels" {
  description = "Additional labels for this bucket"
  type        = map(string)
  default     = {}
}
