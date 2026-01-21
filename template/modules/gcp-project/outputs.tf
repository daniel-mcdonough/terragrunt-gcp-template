output "project_id" {
  description = "The project ID"
  value       = local.project_id
}

output "project_number" {
  description = "The project number"
  value       = var.create_project ? google_project.project[0].number : ""
}

output "network_name" {
  description = "The name of the VPC network"
  value       = google_compute_network.main.name
}

output "network_self_link" {
  description = "The self-link of the VPC network"
  value       = google_compute_network.main.self_link
}

output "subnet_name" {
  description = "The name of the subnet"
  value       = google_compute_subnetwork.main.name
}

output "subnet_self_link" {
  description = "The self-link of the subnet"
  value       = google_compute_subnetwork.main.self_link
}

output "region" {
  description = "The region"
  value       = var.region
}

output "environment" {
  description = "The environment"
  value       = var.environment
}

# Firewall rule outputs
output "firewall_internal_name" {
  description = "Name of the internal traffic firewall rule"
  value       = var.enable_firewall_internal ? google_compute_firewall.allow_internal[0].name : null
}

output "firewall_iap_ssh_name" {
  description = "Name of the IAP SSH firewall rule"
  value       = var.enable_firewall_iap_ssh ? google_compute_firewall.allow_iap_ssh[0].name : null
}

output "firewall_iap_rdp_name" {
  description = "Name of the IAP RDP firewall rule"
  value       = var.enable_firewall_iap_rdp ? google_compute_firewall.allow_iap_rdp[0].name : null
}

output "firewall_health_check_name" {
  description = "Name of the health check firewall rule"
  value       = var.enable_firewall_health_checks ? google_compute_firewall.allow_health_checks[0].name : null
}

# Private Service Access outputs
output "private_service_range_name" {
  description = "Name of the private service access IP range"
  value       = var.enable_private_service_access ? google_compute_global_address.private_service_range[0].name : null
}

output "private_service_range_address" {
  description = "The private service access IP range"
  value       = var.enable_private_service_access ? google_compute_global_address.private_service_range[0].address : null
}

output "private_service_connection_id" {
  description = "ID of the private service connection (use as dependency for Cloud SQL)"
  value       = var.enable_private_service_access ? google_service_networking_connection.private_service_connection[0].id : null
}

# IAM Bindings output
output "iam_bindings" {
  description = "Map of IAM bindings applied to the project"
  value       = var.iam_bindings
}