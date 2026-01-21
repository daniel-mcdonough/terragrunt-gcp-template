variable "project_id" {
  description = "GCP project ID for terraform state (must be globally unique)"
  type        = string
}

variable "random_project_suffix" {
  description = "Append 5 random characters to project_id for uniqueness"
  type        = bool
  default     = false
}

variable "project_name" {
  description = "Display name for the project"
  type        = string
  default     = "Terraform State"
}

variable "org_id" {
  description = "GCP Organization ID (optional - omit for standalone project)"
  type        = string
  default     = ""
}

variable "billing_account" {
  description = "Billing account ID to link to the project"
  type        = string
}

variable "region" {
  description = "GCS bucket location"
  type        = string
  default     = "US"
}

variable "bucket_name" {
  description = "Name for the terraform state bucket (defaults to terraform-state-{project_id})"
  type        = string
  default     = ""
}
