locals {
  environment = "dev"

  # Dev-specific defaults
  machine_type = "e2-micro"
  min_replicas = 1
  max_replicas = 3

  # Default labels applied to all resources (merged with resource-specific labels)
  default_labels = {
    environment = "dev"
    managed_by  = "terraform"
  }
}
