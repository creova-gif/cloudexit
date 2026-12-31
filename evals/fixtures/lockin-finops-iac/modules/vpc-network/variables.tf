variable "project_id" {
  type        = string
  description = "GCP project ID"
}

variable "org_id" {
  type        = string
  description = "Tenant organization identifier"
  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.org_id))
    error_message = "org_id must match ^[a-z0-9-]{3,32}$."
  }
}

variable "environment" {
  type        = string
  description = "Target deployment environment"
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of: dev, staging, prod, ephemeral."
  }
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center attribution code"
  validation {
    condition     = length(trimspace(var.cost_center)) >= 2
    error_message = "cost_center must be at least 2 characters."
  }
}

variable "region" {
  type        = string
  default     = "us-central1"
  description = "GCP region"
}

variable "subnet_cidr" {
  type        = string
  default     = "10.20.0.0/20"
  description = "CIDR block for private AI compute subnet"
}

output "network_id" {
  value       = google_compute_network.vpc.id
  description = "VPC network ID"
}

output "subnetwork_id" {
  value       = google_compute_subnetwork.private.id
  description = "Private subnetwork ID"
}

output "common_labels" {
  value       = local.common_labels
  description = "Standardized FinOps and tenant labels"
}
