# Bootstrap configuration
# Creates a GCP project and GCS bucket for Terraform state storage
# Run this once before using Terragrunt

terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
  # Uses local state - this is the bootstrap, no remote state yet
}

provider "google" {
}

resource "random_id" "project_suffix" {
  count       = var.random_project_suffix ? 1 : 0
  byte_length = 3  # 5 hex characters (rounded)
}

locals {
  suffix      = var.random_project_suffix ? random_id.project_suffix[0].hex : ""
  project_id  = var.random_project_suffix ? "${var.project_id}-${local.suffix}" : var.project_id
  bucket_name = var.bucket_name != "" ? var.bucket_name : (
    var.random_project_suffix ? "terraform-state-${local.suffix}" : "terraform-state-${var.project_id}"
  )
}

# Create the project for terraform state
resource "google_project" "terraform_state" {
  name            = var.project_name
  project_id      = local.project_id
  org_id          = var.org_id != "" ? var.org_id : null
  billing_account = var.billing_account

  labels = {
    purpose    = "terraform-state"
    managed_by = "terraform"
  }
}

# Enable required APIs
resource "google_project_service" "storage" {
  project = google_project.terraform_state.project_id
  service = "storage.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false
}

resource "google_project_service" "resourcemanager" {
  project = google_project.terraform_state.project_id
  service = "cloudresourcemanager.googleapis.com"

  disable_dependent_services = false
  disable_on_destroy         = false
}

# GCS bucket for Terraform state
resource "google_storage_bucket" "terraform_state" {
  name          = local.bucket_name
  project       = google_project.terraform_state.project_id
  location      = var.region
  force_destroy = false

  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }

  soft_delete_policy {
    retention_duration_seconds = 604800  # 7 days
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 5
    }
    action {
      type = "Delete"
    }
  }

  depends_on = [google_project_service.storage]
}
