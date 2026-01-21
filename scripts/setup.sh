#!/bin/bash
set -e

# Setup script to help configure the Terragrunt project
# This script helps gather required GCP information

echo "=== GCP Terraform Project Setup ==="
echo

# Check if gcloud is authenticated
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | head -n1 > /dev/null 2>&1; then
    echo "❌ Please authenticate with gcloud first:"
    echo "   gcloud auth login"
    echo "   gcloud auth application-default login"
    exit 1
fi

CURRENT_USER=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" | head -n1)
echo "✅ Authenticated as: $CURRENT_USER"

# Get organization ID
echo
echo "🏢 Finding your organization..."
ORG_ID=$(gcloud organizations list --format="value(name)" 2>/dev/null | head -n1)
if [ -n "$ORG_ID" ]; then
    ORG_DISPLAY_NAME=$(gcloud organizations list --format="value(displayName)" 2>/dev/null | head -n1)
    echo "✅ Found organization: $ORG_DISPLAY_NAME ($ORG_ID)"
else
    echo "❌ No organization found. You may need organization-level permissions."
    echo "   Please get your organization ID from your GCP admin."
fi

# Get billing accounts
echo
echo "💳 Finding your billing accounts..."
BILLING_ACCOUNTS=$(gcloud billing accounts list --format="value(name,displayName)" 2>/dev/null)
if [ -n "$BILLING_ACCOUNTS" ]; then
    echo "✅ Available billing accounts:"
    gcloud billing accounts list --format="table(name,displayName,open)" 2>/dev/null
    BILLING_ID=$(gcloud billing accounts list --filter="open:true" --format="value(name)" 2>/dev/null | head -n1)
    if [ -n "$BILLING_ID" ]; then
        echo
        echo "💡 Suggested billing account: $BILLING_ID"
    fi
else
    echo "❌ No billing accounts found. You may need billing permissions."
    echo "   Please get your billing account ID from your GCP admin."
fi

# Generate terragrunt.hcl with discovered values
echo
echo "📝 Updating terragrunt.hcl with discovered values..."

if [ -n "$ORG_ID" ] && [ -n "$BILLING_ID" ]; then
    # Create backup
    cp terragrunt.hcl terragrunt.hcl.backup
    
    # Update the file
    sed -i "s/org_id          = \"123456789012\"/org_id          = \"$ORG_ID\"/" terragrunt.hcl
    sed -i "s/billing_account = \"012345-678901-234567\"/billing_account = \"$BILLING_ID\"/" terragrunt.hcl
    
    echo "✅ Updated terragrunt.hcl with:"
    echo "   Organization ID: $ORG_ID"
    echo "   Billing Account: $BILLING_ID"
    echo "   (Backup saved as terragrunt.hcl.backup)"
else
    echo "⚠️  Could not auto-update terragrunt.hcl"
    echo "   Please manually update the following values:"
    [ -z "$ORG_ID" ] && echo "   - org_id: [ask your GCP admin]"
    [ -z "$BILLING_ID" ] && echo "   - billing_account: [ask your GCP admin]"
fi

echo
echo "🚀 Next steps:"
echo "1. Review terragrunt.hcl settings"
echo "2. Update project_prefix if desired"
echo "3. Run: ./scripts/deploy.sh dev plan"