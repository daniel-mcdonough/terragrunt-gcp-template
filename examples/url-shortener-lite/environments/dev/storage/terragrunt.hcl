# Storage Component
# Creates: GCS bucket for URL metadata/analytics

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("dev.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}/template/modules//storage/gcs-bucket"
}

dependency "infrastructure" {
  config_path = "../infrastructure"

  mock_outputs = {
    project_id       = "mock-project"
    runtime_sa_email = "mock@mock.iam.gserviceaccount.com"
    runtime_sa_member = "serviceAccount:mock@mock.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  project_id = dependency.infrastructure.outputs.project_id

  # Bucket name must be globally unique
  name     = "${include.env.locals.naming_prefix}-${include.env.locals.environment}-data"
  location = include.env.locals.region

  default_labels = include.env.locals.default_labels

  # Allow deletion in dev
  force_destroy      = include.env.locals.environment == "dev"
  versioning_enabled = include.env.locals.environment != "dev"

  # Grant access to runtime SA
  writers = [dependency.infrastructure.outputs.runtime_sa_member]
}
