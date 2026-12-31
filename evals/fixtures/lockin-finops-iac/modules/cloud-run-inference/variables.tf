variable "project_id" {
  type = string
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

variable "region" {
  type    = string
  default = "us-central1"
}

variable "container_image" {
  type    = string
  default = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "cpu_limit" {
  type    = string
  default = "2"
}

variable "memory_limit" {
  type    = string
  default = "4Gi"
}

variable "min_instance_count" {
  type    = number
  default = 0
  validation {
    condition     = var.min_instance_count >= 0 && var.min_instance_count <= 10
    error_message = "min_instance_count must be between 0 and 10."
  }
}

variable "max_instance_count" {
  type    = number
  default = 10
  validation {
    condition     = var.max_instance_count >= 1 && var.max_instance_count <= 100
    error_message = "max_instance_count must be between 1 and 100."
  }
}

variable "ingress" {
  type    = string
  default = "INGRESS_TRAFFIC_INTERNAL_ONLY"
}

variable "finops_pr_number" {
  type    = string
  default = ""
}

variable "finops_lease_expires_at" {
  type    = number
  default = 0
}
