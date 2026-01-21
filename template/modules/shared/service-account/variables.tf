variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "account_id" {
  description = "Service account ID (the part before @)"
  type        = string
}

variable "display_name" {
  description = "Display name for the service account"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description of the service account"
  type        = string
  default     = "Managed by Terraform"
}

variable "project_roles" {
  description = "List of IAM roles to grant to this service account at project level"
  type        = list(string)
  default     = []
}
