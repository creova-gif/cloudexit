variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone or region for the Cloud Filestore instance."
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

variable "network_name" {
  type        = string
  description = "VPC network name for private NFS mounting."
}

variable "filestore_tier" {
  type        = string
  description = "Cloud Filestore performance tier."
  default     = "ZONAL"
  validation {
    condition     = contains(["BASIC_HDD", "BASIC_SSD", "ZONAL", "ENTERPRISE"], var.filestore_tier)
    error_message = "filestore_tier must be one of BASIC_HDD, BASIC_SSD, ZONAL, ENTERPRISE."
  }
}

variable "capacity_gb" {
  type        = number
  description = "Provisioned capacity in GB for shared model weights and LoRA adapters."
  default     = 1024
  validation {
    condition     = var.capacity_gb >= 1024 && var.capacity_gb <= 10240
    error_message = "capacity_gb must be between 1024 GB (1 TiB) and 10240 GB (10 TiB)."
  }
}
