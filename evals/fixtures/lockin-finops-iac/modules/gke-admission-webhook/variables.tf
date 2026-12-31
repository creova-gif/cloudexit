variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region."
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

variable "webhook_image" {
  type        = string
  description = "Container image for the tf-thermostat admission webhook."
  default     = "ghcr.io/creova-gif/tf-thermostat:2.2.0"
}

variable "policy_id" {
  type        = string
  description = "Policy ID enforced by the admission webhook."
  default     = "finops-gcp-ai-v1"
}

variable "max_lease_ttl_seconds" {
  type        = number
  description = "Maximum ephemeral Pod lease TTL in seconds (<= 14400)."
  default     = 14400
  validation {
    condition     = var.max_lease_ttl_seconds >= 300 && var.max_lease_ttl_seconds <= 14400
    error_message = "max_lease_ttl_seconds must be between 300 and 14400 seconds."
  }
}

variable "min_instance_count" {
  type        = number
  description = "Minimum webhook instances (must be 0 in ephemeral environments)."
  default     = 0
  validation {
    condition     = var.environment != "ephemeral" || var.min_instance_count == 0
    error_message = "Ephemeral environments must enforce scale-to-zero (min_instance_count = 0)."
  }
}

variable "max_instance_count" {
  type        = number
  description = "Maximum webhook instances."
  default     = 4
}
