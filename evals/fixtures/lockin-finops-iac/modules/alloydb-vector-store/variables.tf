variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "region" {
  description = "GCP region."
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

variable "network" {
  description = "Self-link or ID of the VPC network."
  type        = string
  default     = "projects/finops-ai/global/networks/ai-vpc"
}

variable "cpu_count" {
  description = "AlloyDB instance vCPU count (2, 4, 8, 16, 32, 64)."
  type        = number
  default     = 4
  validation {
    condition     = contains([2, 4, 8, 16, 32, 64], var.cpu_count)
    error_message = "cpu_count must be one of 2, 4, 8, 16, 32, or 64."
  }
}
