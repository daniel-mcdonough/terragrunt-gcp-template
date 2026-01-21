include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "env" {
  path   = find_in_parent_folders("dev.hcl")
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

  # IAM Bindings - map of principal to list of roles
  # iam_bindings = {
  #   "serviceAccount:my-app@project.iam.gserviceaccount.com" = [
  #     "roles/compute.viewer",
  #     "roles/storage.objectViewer"
  #   ]
  #   "user:developer@example.com" = [
  #     "roles/viewer"
  #   ]
  #   "group:dev-team@example.com" = [
  #     "roles/editor"
  #   ]
  # }
}