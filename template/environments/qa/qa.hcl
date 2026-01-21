locals {
  environment = "qa"

  # QA-specific defaults
  machine_type = "e2-small"
  min_replicas = 2
  max_replicas = 5

  # Default labels applied to all resources (merged with resource-specific labels)
  default_labels = {
    environment = "qa"
    managed_by  = "terraform"
  }
}
