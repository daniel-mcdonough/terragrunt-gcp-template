# Terragrunt for Terraform Users

Quick primer if you know Terraform but not Terragrunt.

## Why Terragrunt

| Terraform pain | Terragrunt fix |
|----------------|----------------|
| Copy-paste backend configs | `remote_state` inherited everywhere |
| Duplicate provider blocks | `generate` creates them |
| Multi-env management | `include` for shared config |
| Cross-module refs via remote state | `dependency` blocks |
| Deploy modules one at a time | `run-all` |

## Core Concepts

**root.hcl** - define backend + provider once:

```hcl
remote_state {
  backend = "gcs"
  config = {
    bucket = "my-state"
    prefix = "${path_relative_to_include()}/terraform.tfstate"  # auto-unique paths
  }
}

generate "provider" {
  path     = "provider.tf"
  contents = <<EOF
provider "google" { region = var.region }
EOF
}
```

**include** - child configs inherit from parent:

```hcl
include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}
```

**dependency** - cross-module references without remote_state data sources:

```hcl
dependency "infra" {
  config_path  = "../infrastructure"
  mock_outputs = { project_id = "mock" }  # needed for plan before infra exists
}

inputs = {
  project_id = dependency.infra.outputs.project_id
}
```

## Deploy

```bash
# Single module
cd environments/dev/database
terragrunt apply

# All modules in order
cd environments/dev
terragrunt run-all apply

# Destroy in reverse order
terragrunt run-all destroy
```

## How It Works

Terragrunt doesn't run in place. It:
1. Creates `.terragrunt-cache/`
2. Copies module + generates backend.tf + provider.tf
3. Runs terraform there

If something's weird, nuke the cache: `rm -rf .terragrunt-cache`

## Gotchas

```hcl
# Wrong - defaults to looking for terragrunt.hcl
path = find_in_parent_folders()

# Right
path = find_in_parent_folders("root.hcl")
```

Mock outputs required for `terragrunt plan` when dependency doesn't exist yet.

`run-all` respects dependency order automatically.

## Modules Are Just Terraform

The `modules/` dir is pure Terraform. No Terragrunt-specific code. You could use them with vanilla Terraform if you wanted.
