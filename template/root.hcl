# Root terragrunt.hcl
# This file contains common configuration that will be inherited by all environments

remote_state {
  backend = "gcs"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    project                     = "YOUR_STATE_PROJECT"
    bucket                      = "YOUR_STATE_BUCKET"
    prefix                      = "${path_relative_to_include()}/terraform.tfstate"
    location                    = "US"
    skip_bucket_creation        = false
    skip_bucket_versioning      = false
    enable_bucket_policy_only   = true
  }
}

generate "provider" {
  path = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 7.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "google" {
  # No project set - allows creating new projects with org-level permissions
  region = var.region
}

provider "google-beta" {
  region = var.region
}
EOF
}

inputs = {
  region = "us-central1"

  # Project creation settings
  project_prefix  = ""                           # Empty = dev-abc123, or set prefix like "mycompany" = mycompany-dev-abc123
  org_id          = ""                           # Optional: your GCP org ID
  billing_account = "XXXXXX-XXXXXX-XXXXXX"       # Required: your billing account ID
}