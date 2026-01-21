# API Component
# Creates: Cloud Run service for the URL shortener API

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("prod.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}/template/modules//workloads/cloud-run"
}

dependency "infrastructure" {
  config_path = "../infrastructure"

  mock_outputs = {
    project_id       = "mock-project"
    region           = "us-central1"
    runtime_sa_email = "mock@mock.iam.gserviceaccount.com"
    vpc_connector_id = "projects/mock/locations/us-central1/connectors/mock"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "database" {
  config_path = "../database"

  mock_outputs = {
    instance_connection_name = "mock-project:us-central1:mock-db"
    database_name            = "urls"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

dependency "storage" {
  config_path = "../storage"

  mock_outputs = {
    name = "mock-bucket"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id = dependency.infrastructure.outputs.project_id
  region     = dependency.infrastructure.outputs.region

  name                  = "${include.env.locals.naming_prefix}-api"
  image                 = "gcr.io/cloudrun/hello"  # Replace with your image
  service_account_email = dependency.infrastructure.outputs.runtime_sa_email

  # Prod: Higher resources
  cpu    = "2"
  memory = "1Gi"

  # Scaling
  min_instances = include.env.locals.min_instances
  max_instances = include.env.locals.max_instances

  # VPC access for Cloud SQL
  vpc_connector_id = dependency.infrastructure.outputs.vpc_connector_id
  vpc_egress       = "PRIVATE_RANGES_ONLY"

  # Cloud SQL connection
  cloudsql_connections = [dependency.database.outputs.instance_connection_name]

  # Environment variables from dependencies
  environment_variables = {
    DB_INSTANCE = dependency.database.outputs.instance_connection_name
    DB_NAME     = dependency.database.outputs.database_name
    BUCKET      = dependency.storage.outputs.name
  }

  # Health checks for prod
  startup_probe_path  = "/health"
  liveness_probe_path = "/health"

  # Access
  allow_unauthenticated = true

  default_labels = include.env.locals.default_labels
}
