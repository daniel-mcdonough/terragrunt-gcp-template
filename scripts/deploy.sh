#!/bin/bash
set -e

# Deploy script for Terragrunt environments
# Usage: ./scripts/deploy.sh <environment> [action]
# Example: ./scripts/deploy.sh dev plan
# Example: ./scripts/deploy.sh prod apply

ENVIRONMENT=$1
ACTION=${2:-plan}

if [ -z "$ENVIRONMENT" ]; then
    echo "Usage: $0 <environment> [action]"
    echo "Environments: dev, qa, prod"
    echo "Actions: plan, apply, destroy"
    exit 1
fi

if [ ! -d "environments/$ENVIRONMENT" ]; then
    echo "Environment $ENVIRONMENT does not exist"
    exit 1
fi

echo "Running terragrunt $ACTION for $ENVIRONMENT environment..."

cd "environments/$ENVIRONMENT"

case $ACTION in
    plan)
        terragrunt plan
        ;;
    apply)
        terragrunt apply
        ;;
    destroy)
        terragrunt destroy
        ;;
    *)
        echo "Unknown action: $ACTION"
        echo "Available actions: plan, apply, destroy"
        exit 1
        ;;
esac