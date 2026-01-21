# =============================================================================
# Project
# =============================================================================

output "project_id" {
  description = "The project ID"
  value       = local.project_id
}

output "project_number" {
  description = "The project number (only if project was created)"
  value       = var.create_project ? module.gcp_project[0].project_number : null
}

# =============================================================================
# Networking
# =============================================================================

output "region" {
  description = "The region"
  value       = var.region
}

output "network_name" {
  description = "Name of the VPC network"
  value       = var.create_project ? module.gcp_project[0].network_name : var.network_name
}

output "network_self_link" {
  description = "Self-link of the VPC network"
  value       = var.create_project ? module.gcp_project[0].network_self_link : null
}

output "subnet_name" {
  description = "Name of the subnet"
  value       = var.create_project ? module.gcp_project[0].subnet_name : null
}

output "subnet_self_link" {
  description = "Self-link of the subnet"
  value       = var.create_project ? module.gcp_project[0].subnet_self_link : null
}

output "private_service_connection_id" {
  description = "ID of the private service connection"
  value       = var.create_project ? module.gcp_project[0].private_service_connection_id : null
}

# =============================================================================
# VPC Connector
# =============================================================================

output "vpc_connector_id" {
  description = "ID of the VPC connector"
  value       = var.create_vpc_connector ? google_vpc_access_connector.main[0].id : null
}

output "vpc_connector_name" {
  description = "Name of the VPC connector"
  value       = var.create_vpc_connector ? google_vpc_access_connector.main[0].name : null
}

# =============================================================================
# Service Account
# =============================================================================

output "runtime_sa_email" {
  description = "Email of the runtime service account"
  value       = module.runtime_sa.email
}

output "runtime_sa_member" {
  description = "IAM member string for the runtime service account"
  value       = module.runtime_sa.member
}

# =============================================================================
# Environment
# =============================================================================

output "environment" {
  description = "The environment name"
  value       = var.environment
}

output "naming_prefix" {
  description = "The naming prefix"
  value       = var.naming_prefix
}
