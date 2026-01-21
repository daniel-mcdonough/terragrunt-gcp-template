# GCP Terragrunt Template

Opinionated Terragrunt setup for GCP. Includes reusable modules and a working example.

## Layout

```
├── template/                    # Copy this to start a new project
│   ├── root.hcl                 # Backend + provider config
│   ├── environments/            # dev/qa/prod configs
│   └── modules/
│       ├── foundation/          # Project + VPC + SA (use this one)
│       ├── gcp-project/         # Lower-level if you need more control
│       ├── workloads/
│       │   ├── cloud-sql/
│       │   └── cloud-run/
│       └── storage/gcs-bucket/
│
├── examples/url-shortener-lite/ # Working example that uses template/modules
├── bootstrap/                   # Creates GCS bucket for state
└── scripts/
```

## Running the Example

```bash
# 1. Auth
gcloud auth application-default login

# 2. Bootstrap state bucket (once)
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
# edit with your billing_account
terraform init && terraform apply

# 3. Update template/root.hcl with bootstrap outputs

# 4. Deploy
cd examples/url-shortener-lite/environments/dev
terragrunt run-all plan
terragrunt run-all apply
```

## How It Works

Example components reference template modules via local paths:

```hcl
terraform {
  source = "${get_repo_root()}/template/modules//workloads/cloud-run"
}

dependency "infrastructure" {
  config_path = "../infrastructure"
}

inputs = {
  project_id = dependency.infrastructure.outputs.project_id
}
```

The `foundation` module handles the annoying stuff: project creation, VPC, NAT, firewall rules, private service access, VPC connector for Cloud Run, and a runtime service account with the right roles.

## Modules

| Module | What it does |
|--------|--------------|
| `foundation` | Project + VPC + runtime SA + VPC connector. Start here. |
| `gcp-project` | Just project + VPC. Use if foundation is too opinionated. |
| `workloads/cloud-sql` | Cloud SQL with private IP, IAM auth, backups |
| `workloads/cloud-run` | Cloud Run with VPC connector + Cloud SQL socket |
| `storage/gcs-bucket` | GCS bucket with IAM bindings |

## Example Dependency Graph

```
infrastructure ──┬── database ──┐
                 │              ├── api
                 └── storage ───┘
```

## Using This Template

1. Copy `template/` to your repo
2. Run bootstrap for state bucket
3. Update `root.hcl` with your backend
4. Create your environments and workloads

## Requirements

- Terraform >= 1.0
- Terragrunt
- `gcloud` authenticated
- Org Admin + Billing Account User (if creating projects)

## Security Defaults

- Cloud SQL: private IP only, IAM auth, SSL required
- SSH/RDP via IAP only
- Service accounts with least-privilege roles
