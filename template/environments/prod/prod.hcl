locals {
  environment = "prod"

  # Prod-specific defaults
  machine_type = "e2-standard-2"
  min_replicas = 3
  max_replicas = 10

  # Default labels applied to all resources (merged with resource-specific labels)
  default_labels = {
    environment = "prod"
    managed_by  = "terraform"
  }
}
