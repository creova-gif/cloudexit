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

variable "network" {
  type    = string
  default = ""
  validation {
    condition     = var.network == "" || can(regex("^projects/[^/]+/global/networks/[^/]+$", var.network))
    error_message = "network must be empty or match projects/{project}/global/networks/{network}."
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
