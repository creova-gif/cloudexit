variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone for the TPU multislice node pool."
  default     = "us-central1-a"
}

variable "cluster_name" {
  type        = string
  description = "Target GKE cluster name."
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

variable "tpu_machine_type" {
  type        = string
  description = "Cloud TPU machine family (ct5lp-hightpu-4t, ct5p-hightpu-4t, ct6e-standard-4t)."
  default     = "ct5lp-hightpu-4t"
  validation {
    condition     = can(regex("^ct(5lp|5p|6e)-(hightpu|standard)-(1t|4t|8t)$", var.tpu_machine_type))
    error_message = "tpu_machine_type must be a valid Cloud TPU v5e/v5p/v6e machine type."
  }
}

variable "tpu_topology" {
  type        = string
  description = "TPU Inter-Chip Interconnect (ICI) physical topology."
  default     = "2x4"
  validation {
    condition     = contains(["1x1", "2x2", "2x4", "4x4", "2x2x2", "2x4x4"], var.tpu_topology)
    error_message = "tpu_topology must be one of 1x1, 2x2, 2x4, 4x4, 2x2x2, 2x4x4."
  }
}

variable "spot_enabled" {
  type        = bool
  description = "Enable Spot TPU VM pricing."
  default     = true
}

variable "min_node_count" {
  type        = number
  description = "Minimum TPU nodes (must be 0 in ephemeral environments)."
  default     = 0
  validation {
    condition     = var.environment != "ephemeral" || var.min_node_count == 0
    error_message = "Ephemeral environments must enforce scale-to-zero (min_node_count = 0)."
  }
}

variable "max_node_count" {
  type        = number
  description = "Maximum TPU nodes."
  default     = 4
}
