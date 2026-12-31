variable "project_id" {
  description = "GCP project ID."
  type        = string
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

variable "ack_deadline_seconds" {
  description = "Pub/Sub message acknowledgement deadline in seconds (10..600)."
  type        = number
  default     = 300
  validation {
    condition     = var.ack_deadline_seconds >= 10 && var.ack_deadline_seconds <= 600
    error_message = "ack_deadline_seconds must be between 10 and 600."
  }
}

variable "max_delivery_attempts" {
  description = "Maximum delivery attempts before routing to dead-letter topic (5..100)."
  type        = number
  default     = 5
  validation {
    condition     = var.max_delivery_attempts >= 5 && var.max_delivery_attempts <= 100
    error_message = "max_delivery_attempts must be between 5 and 100."
  }
}
