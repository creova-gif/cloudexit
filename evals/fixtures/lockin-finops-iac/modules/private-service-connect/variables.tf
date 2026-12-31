variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for Private Service Connect."
  default     = "us-central1"
}

variable "org_id" {
  type        = string
  description = "Tenant organization identifier."
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$", var.org_id))
    error_message = "org_id must be lowercase alphanumeric with hyphens (3-32 chars)."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment."
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of dev, staging, prod, ephemeral."
  }
}

variable "owner" {
  type        = string
  description = "Team or service owner."
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center."
}

variable "workload_id" {
  type        = string
  description = "Workload identifier."
}

variable "model_id" {
  type        = string
  description = "Model identifier."
}

variable "lease_ttl" {
  type        = string
  description = "Lease TTL tag."
  default     = "none"
}

variable "network_self_link" {
  type        = string
  description = "Self-link or name of the consumer VPC network."
}

variable "subnetwork_self_link" {
  type        = string
  description = "Self-link or name of the private consumer subnetwork."
}

variable "target_service_attachment" {
  type        = string
  description = "Target Private Service Connect service attachment URI."
  validation {
    condition     = can(regex("^projects/[a-z0-9-]+/regions/[a-z0-9-]+/serviceAttachments/[a-z0-9-]+$", var.target_service_attachment))
    error_message = "target_service_attachment must match projects/<p>/regions/<r>/serviceAttachments/<s>."
  }
}
