variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "location" {
  description = "GCP KMS location."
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

variable "rotation_period_days" {
  description = "Automated key rotation period in days (1..90)."
  type        = number
  default     = 90
  validation {
    condition     = var.rotation_period_days >= 1 && var.rotation_period_days <= 90
    error_message = "rotation_period_days must be between 1 and 90 days."
  }
}
