# URL Shortener Lite Example

A minimal URL shortener demonstrating how to use the template modules. This example creates:

- **Infrastructure**: Project setup, VPC, service account, VPC connector
- **Database**: Cloud SQL PostgreSQL for storing URL mappings
- **Storage**: GCS bucket for analytics/metadata
- **API**: Cloud Run service for the shortener API

## Dependency Graph

```
                    ┌─────────────────┐
                    │  infrastructure │
                    │    (foundation) │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
              ▼              ▼              ▼
        ┌──────────┐  ┌───────────┐  ┌───────────┐
        │ database │  │  storage  │  │    ...    │
        │(cloud-sql)│  │(gcs-bucket)│  │           │
        └─────┬────┘  └─────┬─────┘  └───────────┘
              │             │
              └──────┬──────┘
                     │
                     ▼
               ┌───────────┐
               │    api    │
               │(cloud-run)│
               └───────────┘
```

## How It Works

Each component references template modules via local paths:

```hcl
# examples/url-shortener-lite/environments/dev/api/terragrunt.hcl
terraform {
  source = "${get_repo_root()}/template/modules//workloads/cloud-run"
}
```

Dependencies wire outputs to inputs:

```hcl
dependency "infrastructure" {
  config_path = "../infrastructure"
}

dependency "database" {
  config_path = "../database"
}

inputs = {
  project_id           = dependency.infrastructure.outputs.project_id
  service_account_email = dependency.infrastructure.outputs.runtime_sa_email
  cloudsql_connections = [dependency.database.outputs.instance_connection_name]

  environment_variables = {
    DB_INSTANCE = dependency.database.outputs.instance_connection_name
    DB_NAME     = dependency.database.outputs.database_name
    BUCKET      = dependency.storage.outputs.name
  }
}
```

## Quick Start

### 1. Configure Environment

Edit `environments/dev/dev.hcl`:

```hcl
locals {
  # Option A: Use existing project
  create_project = false
  project_id     = "your-existing-project-id"

  # Option B: Create new project
  # create_project = true
  # project_id     = ""  # Will be auto-generated
}
```

### 2. Deploy

```bash
cd environments/dev

# See what will be created
terragrunt run-all plan

# Deploy all components in dependency order
terragrunt run-all apply
```

### 3. Access the API

After deployment, get the Cloud Run URL:

```bash
cd api
terragrunt output uri
```

## Environment Differences

| Setting | Dev | QA | Prod |
|---------|-----|-----|------|
| DB Tier | db-f1-micro | db-g1-small | db-custom-2-4096 |
| DB HA | ZONAL | ZONAL | REGIONAL |
| Min Instances | 0 | 1 | 2 |
| Max Instances | 2 | 5 | 100 |
| Deletion Protection | No | No | Yes |
| PITR | No | Yes | Yes |

## File Structure

```
url-shortener-lite/
├── root.hcl                           # Includes template/root.hcl
└── environments/
    ├── dev/
    │   ├── dev.hcl                   # Dev settings
    │   ├── infrastructure/
    │   │   └── terragrunt.hcl        # → template/modules/foundation
    │   ├── database/
    │   │   └── terragrunt.hcl        # → template/modules/workloads/cloud-sql
    │   ├── storage/
    │   │   └── terragrunt.hcl        # → template/modules/storage/gcs-bucket
    │   └── api/
    │       └── terragrunt.hcl        # → template/modules/workloads/cloud-run
    ├── qa/
    │   └── ...
    └── prod/
        └── ...
```

## Component Details

### infrastructure

Uses `foundation` module to create:
- Runtime service account with Cloud SQL Client role
- VPC connector for Cloud Run
- APIs enabled (Cloud Run, SQL Admin)

### database

Cloud SQL PostgreSQL 15 with:
- Private IP (via VPC from infrastructure)
- IAM authentication enabled
- Runtime SA granted access

### storage

GCS bucket for URL metadata:
- Runtime SA granted writer access
- Versioning in non-dev environments

### api

Cloud Run service:
- Uses runtime SA from infrastructure
- VPC connector for Cloud SQL access
- Environment variables injected from all dependencies

## Deploying Individual Components

```bash
# Deploy just the database
cd environments/dev/database
terragrunt apply

# Re-deploy only the API
cd environments/dev/api
terragrunt apply
```

## Destroying

```bash
cd environments/dev
terragrunt run-all destroy
```

Components are destroyed in reverse dependency order.
