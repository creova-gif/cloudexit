variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region for Memorystore Redis."
  type        = string
  default     = "us-central1"
}

variable "org_id" {
  description = "Tenant organization identifier."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.org_id))
    error_message = "org_id must match ^[a-z0-9-]{3,32}$."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of dev, staging, prod, or ephemeral."
  }
}

variable "cost_center" {
  description = "FinOps cost center attribution code."
  type        = string
  validation {
    condition     = length(trimspace(var.cost_center)) >= 2
    error_message = "cost_center must be non-empty."
  }
}

variable "memory_size_gb" {
  description = "Redis memory capacity in GB (1..64)."
  type        = number
  default     = 4
  validation {
    condition     = var.memory_size_gb >= 1 && var.memory_size_gb <= 64
    error_message = "memory_size_gb must be between 1 and 64."
  }
}
