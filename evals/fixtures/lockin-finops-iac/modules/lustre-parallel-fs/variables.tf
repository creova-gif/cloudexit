variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone for the high-IOPS parallel scratch volume."
  default     = "us-central1-a"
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

variable "disk_type" {
  type        = string
  description = "High-throughput persistent disk type."
  default     = "pd-ssd"
  validation {
    condition     = contains(["pd-ssd", "pd-balanced", "hyperdisk-balanced"], var.disk_type)
    error_message = "disk_type must be one of pd-ssd, pd-balanced, hyperdisk-balanced."
  }
}

variable "capacity_gb" {
  type        = number
  description = "Scratch filesystem capacity in GB."
  default     = 2048
  validation {
    condition     = var.capacity_gb >= 500 && var.capacity_gb <= 65536
    error_message = "capacity_gb must be between 500 GB and 65536 GB."
  }
}
