# Infrastructure Component
# Creates: project (optional), VPC, service account, VPC connector

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("prod.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}/template/modules//foundation"
}

inputs = {
  # Project
  create_project  = include.env.locals.create_project
  project_id      = include.env.locals.project_id
  naming_prefix   = include.env.locals.naming_prefix
  environment     = include.env.locals.environment
  region          = include.env.locals.region

  # Labels
  default_labels = include.env.locals.default_labels

  # APIs and features
  enable_cloud_run_api = true
  enable_sql_admin_api = true
  create_vpc_connector = true

  # Prod: More VPC connector capacity
  vpc_connector_min_instances = 2
  vpc_connector_max_instances = 10

  # Grant Cloud SQL Client role to runtime SA
  runtime_sa_roles = [
    "roles/cloudsql.client",
    "roles/storage.objectUser",
    "roles/logging.logWriter",
    "roles/cloudtrace.agent",
  ]
}
