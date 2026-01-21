# Template

Copy this directory to start a new project.

## Structure

```
├── root.hcl              # Backend + providers (edit this first)
├── environments/
│   ├── dev/
│   │   ├── dev.hcl       # Env-specific settings
│   │   ├── infrastructure/
│   │   └── database/
│   ├── qa/
│   └── prod/
└── modules/
    ├── foundation/       # Start here - project + VPC + SA + VPC connector
    ├── gcp-project/      # Lower-level, more control
    ├── workloads/
    │   ├── cloud-sql/
    │   └── cloud-run/
    ├── storage/gcs-bucket/
    └── shared/service-account/
```

## Modules

### foundation

Does everything for a new environment:
- GCP project (optional - can use existing)
- VPC + subnets + NAT
- Firewall rules (internal, IAP, health checks)
- Private Service Access (for Cloud SQL)
- VPC connector (for Cloud Run)
- Runtime service account with sensible roles

```hcl
inputs = {
  create_project = false
  project_id     = "my-project"
  naming_prefix  = "myapp"
  environment    = "dev"
  region         = "us-central1"
}
```

Outputs: `project_id`, `region`, `network_self_link`, `vpc_connector_id`, `runtime_sa_email`, `runtime_sa_member`, `private_service_connection_id`

### workloads/cloud-sql

Cloud SQL with private IP, IAM auth, backups.

```hcl
inputs = {
  project_id                    = dependency.infrastructure.outputs.project_id
  network_self_link             = dependency.infrastructure.outputs.network_self_link
  private_service_connection_id = dependency.infrastructure.outputs.private_service_connection_id
  name                          = "app-db"
  database_version              = "POSTGRES_15"
  iam_users                     = [dependency.infrastructure.outputs.runtime_sa_member]
}
```

### workloads/cloud-run

Cloud Run with VPC connector and Cloud SQL socket.

```hcl
inputs = {
  project_id            = dependency.infrastructure.outputs.project_id
  service_account_email = dependency.infrastructure.outputs.runtime_sa_email
  vpc_connector_id      = dependency.infrastructure.outputs.vpc_connector_id
  name                  = "my-api"
  image                 = "gcr.io/my-project/my-image:latest"
  cloudsql_connections  = [dependency.database.outputs.instance_connection_name]
}
```

### storage/gcs-bucket

```hcl
inputs = {
  project_id = dependency.infrastructure.outputs.project_id
  name       = "my-bucket"
  writers    = [dependency.infrastructure.outputs.runtime_sa_member]
}
```

## Config Pattern

**root.hcl** - backend + providers, inherited everywhere:

```hcl
remote_state {
  backend = "gcs"
  config = {
    bucket = "my-state-bucket"
    prefix = "${path_relative_to_include()}/terraform.tfstate"
  }
}

inputs = {
  region          = "us-central1"
  billing_account = "XXXXXX-XXXXXX-XXXXXX"
}
```

**{env}.hcl** - shared settings for an environment:

```hcl
locals {
  environment    = "dev"
  create_project = false
  project_id     = "my-dev-project"
  default_labels = { environment = "dev", managed_by = "terraform" }
}
```

**component terragrunt.hcl** - includes + dependencies + inputs:

```hcl
include "root" { path = find_in_parent_folders("root.hcl"); expose = true }
include "env"  { path = find_in_parent_folders("dev.hcl"); expose = true }

terraform { source = "../../../modules/workloads/cloud-sql" }

dependency "infrastructure" {
  config_path = "../infrastructure"
  mock_outputs = { project_id = "mock", network_self_link = "mock" }
}

inputs = {
  project_id = dependency.infrastructure.outputs.project_id
  environment = include.env.locals.environment
}
```

## Adding a Workload

1. Create module in `modules/workloads/my-thing/`
2. `mkdir -p environments/{dev,qa,prod}/my-thing`
3. Add `terragrunt.hcl` in each with dependencies and inputs
4. `terragrunt run-all apply`

## Gotchas

**All modules need a `region` variable** - the generated provider.tf uses `var.region`.

**No nested includes** - Terragrunt doesn't allow include files that include other files. Keep root.hcl self-contained.
