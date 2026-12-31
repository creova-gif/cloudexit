variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "Bucket region."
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

variable "archive_checkpoint_days" {
  type        = number
  description = "Days before transitioning model checkpoints to NEARLINE storage."
  default     = 30
  validation {
    condition     = var.archive_checkpoint_days >= 7 && var.archive_checkpoint_days <= 365
    error_message = "archive_checkpoint_days must be between 7 and 365."
  }
}

variable "max_retained_checkpoint_versions" {
  type        = number
  description = "Maximum number of noncurrent checkpoint versions retained before deletion."
  default     = 3
  validation {
    condition     = var.max_retained_checkpoint_versions >= 1 && var.max_retained_checkpoint_versions <= 10
    error_message = "max_retained_checkpoint_versions must be between 1 and 10."
  }
}
