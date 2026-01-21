# Dev Environment Configuration

locals {
  environment   = "dev"
  region        = "us-central1"
  naming_prefix = "urlshortener"

  # Project settings
  create_project = false                        # Set to true if you want to create a new project
  project_id     = "your-dev-project-id"        # Required if create_project = false

  # Dev-specific settings
  db_tier             = "db-f1-micro"
  db_ha               = "ZONAL"
  db_deletion_protect = false
  min_instances       = 0
  max_instances       = 2

  # Labels
  default_labels = {
    environment = "dev"
    managed_by  = "terraform"
    app         = "url-shortener"
  }
}
