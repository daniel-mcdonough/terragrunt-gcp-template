include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("prod.hcl")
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
  environment                     = include.env.locals.environment
  default_labels    = include.env.locals.default_labels

  # Instance configuration
  name             = "app-db"
  database_version = "POSTGRES_15"
  tier             = "db-custom-2-4096"  # Prod: 2 vCPU, 4GB RAM
  disk_size        = 50
  disk_autoresize  = true

  # Prod: Regional HA, full backups
  availability_type              = "REGIONAL"
  backup_enabled                 = true
  point_in_time_recovery_enabled = true
  transaction_log_retention_days = 7
  retained_backups               = 14

  # Prod: Deletion protected
  deletion_protection = true

  # Prod: Require SSL
  ssl_mode = "ENCRYPTED_ONLY"

  # Database
  database_name = "app"
  database_user = "app"

  # Prod: Performance flags
  database_flags = [
    {
      name  = "log_checkpoints"
      value = "on"
    },
    {
      name  = "log_connections"
      value = "on"
    },
    {
      name  = "log_disconnections"
      value = "on"
    }
  ]
}
