variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the Dataproc curation cluster."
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
  description = "Target model corpus identifier."
}

variable "lease_ttl" {
  type        = string
  description = "Lease TTL tag."
  default     = "4h"
}

variable "master_machine_type" {
  type        = string
  description = "Machine type for the Dataproc driver/master node."
  default     = "n2-standard-4"
}

variable "worker_machine_type" {
  type        = string
  description = "Machine type for Dataproc Spark workers."
  default     = "n2-standard-8"
}

variable "primary_worker_count" {
  type        = number
  description = "Number of primary on-demand Spark workers."
  default     = 2
  validation {
    condition     = var.primary_worker_count >= 2 && var.primary_worker_count <= 16
    error_message = "primary_worker_count must be between 2 and 16."
  }
}

variable "spot_secondary_worker_count" {
  type        = number
  description = "Number of Spot secondary Spark workers."
  default     = 8
  validation {
    condition     = var.spot_secondary_worker_count >= 0 && var.spot_secondary_worker_count <= 128
    error_message = "spot_secondary_worker_count must be between 0 and 128."
  }
}
