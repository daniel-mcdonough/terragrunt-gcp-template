# Prod Environment Configuration

locals {
  environment   = "prod"
  region        = "us-central1"
  naming_prefix = "urlshortener"

  # Project settings
  create_project = false                        # Set to true if you want to create a new project
  project_id     = "your-prod-project-id"       # Required if create_project = false

  # Prod-specific settings
  db_tier             = "db-custom-2-4096"
  db_ha               = "REGIONAL"
  db_deletion_protect = true
  min_instances       = 2
  max_instances       = 100

  # Labels
  default_labels = {
    environment = "prod"
    managed_by  = "terraform"
    app         = "url-shortener"
  }
}
