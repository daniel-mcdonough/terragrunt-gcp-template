# QA Environment Configuration

locals {
  environment   = "qa"
  region        = "us-central1"
  naming_prefix = "urlshortener"

  # Project settings
  create_project = false                       # Set to true if you want to create a new project
  project_id     = "your-qa-project-id"        # Required if create_project = false

  # QA-specific settings
  db_tier             = "db-g1-small"
  db_ha               = "ZONAL"
  db_deletion_protect = false
  min_instances       = 1
  max_instances       = 5

  # Labels
  default_labels = {
    environment = "qa"
    managed_by  = "terraform"
    app         = "url-shortener"
  }
}
