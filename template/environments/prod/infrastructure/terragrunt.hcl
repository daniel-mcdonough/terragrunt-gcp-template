include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("prod.hcl")
  expose = true
}

terraform {
  source = "../../../modules/gcp-project"
}

inputs = {
  environment = include.env.locals.environment

  # Project creation settings
  create_project = true
  project_id     = ""
  project_name   = ""

  # From environment config
  machine_type   = include.env.locals.machine_type
  min_replicas   = include.env.locals.min_replicas
  max_replicas   = include.env.locals.max_replicas
  default_labels = include.env.locals.default_labels
}