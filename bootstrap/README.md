# Bootstrap

Run this **once** before using Terragrunt to create the GCP project and GCS bucket for remote state storage.

## Prerequisites

- GCP Organization Admin permissions
- Billing Account Admin permissions

```bash
# Get your org ID(if you are using one)
gcloud organizations list

# Get billing account ID
gcloud billing accounts list
```

## Usage

```bash
cd bootstrap

# Create tfvars file
cp terraform.tfvars.example terraform.tfvars
# Edit with your org_id, billing_account, and desired project_id

# Initialize and apply
terraform init
terraform plan
terraform apply
```

## What it creates

- GCP Project for terraform state
- Storage API enabled
- Resource Manager API enabled
- GCS bucket with versioning
- Lifecycle rule to keep only 5 versions

## After bootstrap

Update `root.hcl` with the output values:

```hcl
config = {
  project = "your-terraform-state-project-id"
  bucket  = "terraform-state-your-project-id"
  ...
}
```

Then run Terragrunt from the environments directory.
