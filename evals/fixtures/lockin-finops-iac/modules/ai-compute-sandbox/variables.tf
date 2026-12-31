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

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "subnetwork" {
  type    = string
  default = "default"
}

variable "machine_type" {
  type    = string
  default = "g2-standard-8"
}

variable "gpu_type" {
  type    = string
  default = "nvidia-l4"
}

variable "gpu_count" {
  type    = number
  default = 1
  validation {
    condition     = var.gpu_count >= 0 && var.gpu_count <= 8
    error_message = "gpu_count must be between 0 and 8."
  }
}

variable "provisioning_model" {
  type    = string
  default = "SPOT"
  validation {
    condition     = contains(["SPOT", "STANDARD"], var.provisioning_model)
    error_message = "provisioning_model must be SPOT or STANDARD."
  }
}

variable "lease_ttl_seconds" {
  type        = number
  default     = 0
  description = "Hard VM runtime cap in seconds (max 14400s / 4h for ephemeral runs)"
  validation {
    condition     = var.lease_ttl_seconds >= 0 && var.lease_ttl_seconds <= 14400
    error_message = "lease_ttl_seconds must be between 0 and 14400 seconds (4 hours)."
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

variable "boot_image" {
  type    = string
  default = "projects/deeplearning-platform-release/global/images/family/common-cu121-debian-11-py310"
}

variable "boot_disk_gb" {
  type    = number
  default = 100
}
