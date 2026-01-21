variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "network_name" {
  description = "The name of the VPC network to apply firewall rules to"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, qa, prod)"
  type        = string
}

# Feature flags for enabling/disabling specific firewall rules
variable "enable_internal_traffic" {
  description = "Allow all traffic between instances in the VPC"
  type        = bool
  default     = true
}

variable "enable_iap_ssh" {
  description = "Allow SSH access via Identity-Aware Proxy"
  type        = bool
  default     = true
}

variable "enable_iap_rdp" {
  description = "Allow RDP access via Identity-Aware Proxy"
  type        = bool
  default     = true
}

variable "enable_health_checks" {
  description = "Allow Google Cloud health check probes"
  type        = bool
  default     = true
}

variable "enable_egress_internet" {
  description = "Allow all egress to the internet"
  type        = bool
  default     = true
}

# Optional custom rules
variable "custom_rules" {
  description = "List of custom firewall rules"
  type = list(object({
    name        = string
    description = string
    direction   = string
    priority    = number
    ranges      = list(string)
    allow = list(object({
      protocol = string
      ports    = list(string)
    }))
    target_tags = list(string)
    source_tags = list(string)
  }))
  default = []
}
