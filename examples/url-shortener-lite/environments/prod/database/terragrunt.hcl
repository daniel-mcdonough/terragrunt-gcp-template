# Database Component
# Creates: Cloud SQL PostgreSQL instance

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("prod.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}/template/modules//workloads/cloud-sql"
}

dependency "infrastructure" {
  config_path = "../infrastructure"

  mock_outputs = {
    project_id                    = "mock-project"
    network_self_link             = "projects/mock/global/networks/mock-vpc"
    region                        = "us-central1"
    private_service_connection_id = "mock-psc"
    runtime_sa_email              = "mock@mock.iam.gserviceaccount.com"
    runtime_sa_member             = "serviceAccount:mock@mock.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id                    = dependency.infrastructure.outputs.project_id
  region                        = dependency.infrastructure.outputs.region
  network_self_link             = dependency.infrastructure.outputs.network_self_link
  private_service_connection_id = dependency.infrastructure.outputs.private_service_connection_id

  environment    = include.env.locals.environment
  default_labels = include.env.locals.default_labels

  # Instance settings
  name             = "${include.env.locals.naming_prefix}-db"
  database_version = "POSTGRES_15"
  tier             = include.env.locals.db_tier
  disk_size        = 50

  # Prod: HA and full backups
  availability_type              = include.env.locals.db_ha
  backup_enabled                 = true
  point_in_time_recovery_enabled = true
  retained_backups               = 14
  transaction_log_retention_days = 7

  deletion_protection = include.env.locals.db_deletion_protect

  # Database
  database_name = "urls"
  database_user = "urlshortener"

  # IAM access for runtime SA
  iam_users = [dependency.infrastructure.outputs.runtime_sa_member]
}
