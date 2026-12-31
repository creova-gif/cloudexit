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

variable "rate_limit_requests_per_minute" {
  description = "Maximum allowed requests per minute per client IP before HTTP 429 throttling (10..10000)."
  type        = number
  default     = 120
  validation {
    condition     = var.rate_limit_requests_per_minute >= 10 && var.rate_limit_requests_per_minute <= 10000
    error_message = "rate_limit_requests_per_minute must be between 10 and 10000."
  }
}
