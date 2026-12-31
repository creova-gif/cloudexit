variable "project_id" {
  type        = string
  description = "GCP project ID."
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

variable "enable_adaptive_protection" {
  type        = bool
  description = "Enable Cloud Armor Layer-7 Adaptive DDoS Protection."
  default     = true
}

variable "blocked_region_codes" {
  type        = list(string)
  description = "ISO 3166-1 alpha-2 region codes blocked at the edge."
  default     = ["KP", "IR"]
  validation {
    condition     = length(var.blocked_region_codes) >= 1
    error_message = "blocked_region_codes must contain at least one region code."
  }
}
