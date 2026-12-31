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

variable "instance_config" {
  type        = string
  description = "Cloud Spanner regional or multi-region configuration."
  default     = "regional-us-central1"
}

variable "processing_units" {
  type        = number
  description = "Spanner compute capacity in processing units (100 to 2000)."
  default     = 100
  validation {
    condition     = var.processing_units >= 100 && var.processing_units <= 2000
    error_message = "processing_units must be between 100 and 2000."
  }
}
