variable "project_id" {
  description = "GCP project ID."
  type        = string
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

variable "location" {
  description = "BigQuery dataset location."
  type        = string
  default     = "US"
}

variable "partition_expiration_days" {
  description = "Number of days to retain daily partitions (30..3650)."
  type        = number
  default     = 365
  validation {
    condition     = var.partition_expiration_days >= 30 && var.partition_expiration_days <= 3650
    error_message = "partition_expiration_days must be between 30 and 3650."
  }
}
