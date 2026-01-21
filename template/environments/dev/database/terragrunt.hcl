include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("dev.hcl")
  expose = true
}

terraform {
  source = "../../../modules/workloads/cloud-sql"
}

dependency "infrastructure" {
  config_path = "../infrastructure"

  mock_outputs = {
    project_id                      = "mock-project-id"
    network_self_link               = "projects/mock/global/networks/mock-vpc"
    region                          = "us-central1"
    private_service_connection_id   = "mock-psc-id"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id                      = dependency.infrastructure.outputs.project_id
  region                          = dependency.infrastructure.outputs.region
  network_self_link               = dependency.infrastructure.outputs.network_self_link
  private_service_connection_id   = dependency.infrastructure.outputs.private_service_connection_id
  environment       = include.env.locals.environment
  default_labels    = include.env.locals.default_labels

  # Instance configuration
  name             = "app-db"
  database_version = "POSTGRES_15"
  tier             = "db-f1-micro"      # Dev: smallest tier
  disk_size        = 10

  # Dev: No HA, minimal backups
  availability_type              = "ZONAL"
  backup_enabled                 = true
  point_in_time_recovery_enabled = false
  retained_backups               = 3

  # Dev: Allow deletion
  deletion_protection = false

  # Database
  database_name = "app"
  database_user = "app"
}
