variable "project_id" {
  type = string
}

variable "cluster_name" {
  type    = string
  default = "finops-ai-cluster"
}

variable "location" {
  type    = string
  default = "us-central1"
}

variable "org_id" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.org_id))
    error_message = "org_id must match ^[a-z0-9-]{3,32}$."
  }
}

variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of: dev, staging, prod, ephemeral."
  }
}

variable "cost_center" {
  type = string
  validation {
    condition     = length(trimspace(var.cost_center)) >= 2
    error_message = "cost_center must be at least 2 characters."
  }
}

variable "machine_type" {
  type    = string
  default = "g2-standard-8"
}

variable "spot" {
  type    = bool
  default = true
}

variable "gpu_type" {
  type    = string
  default = "nvidia-l4"
}

variable "gpu_count" {
  type    = number
  default = 1
  validation {
    condition     = var.gpu_count >= 1 && var.gpu_count <= 8
    error_message = "gpu_count must be between 1 and 8."
  }
}

variable "min_node_count" {
  type    = number
  default = 0
  validation {
    condition     = var.min_node_count >= 0 && var.min_node_count <= 10
    error_message = "min_node_count must be between 0 and 10."
  }
}

variable "max_node_count" {
  type    = number
  default = 4
  validation {
    condition     = var.max_node_count >= 1 && var.max_node_count <= 50
    error_message = "max_node_count must be between 1 and 50."
  }
}

variable "finops_pr_number" {
  type    = string
  default = ""
}

variable "finops_lease_expires_at" {
  type    = number
  default = 0
}
