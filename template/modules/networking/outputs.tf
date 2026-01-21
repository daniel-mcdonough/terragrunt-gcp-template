output "internal_firewall_rule_name" {
  description = "Name of the internal traffic firewall rule"
  value       = var.enable_internal_traffic ? google_compute_firewall.allow_internal[0].name : null
}

output "iap_ssh_firewall_rule_name" {
  description = "Name of the IAP SSH firewall rule"
  value       = var.enable_iap_ssh ? google_compute_firewall.allow_iap_ssh[0].name : null
}

output "iap_rdp_firewall_rule_name" {
  description = "Name of the IAP RDP firewall rule"
  value       = var.enable_iap_rdp ? google_compute_firewall.allow_iap_rdp[0].name : null
}

output "health_check_firewall_rule_name" {
  description = "Name of the health check firewall rule"
  value       = var.enable_health_checks ? google_compute_firewall.allow_health_checks[0].name : null
}

output "egress_firewall_rule_name" {
  description = "Name of the egress firewall rule"
  value       = var.enable_egress_internet ? google_compute_firewall.allow_egress_internet[0].name : null
}

output "custom_firewall_rule_names" {
  description = "Names of custom firewall rules"
  value       = [for rule in google_compute_firewall.custom : rule.name]
}
