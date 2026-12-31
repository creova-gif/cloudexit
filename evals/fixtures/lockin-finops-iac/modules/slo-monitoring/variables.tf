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

variable "min_gpu_utilization_pct" {
  description = "Minimum GPU utilization percentage before firing idle zombie alert (1..90)."
  type        = number
  default     = 15
  validation {
    condition     = var.min_gpu_utilization_pct >= 1 && var.min_gpu_utilization_pct <= 90
    error_message = "min_gpu_utilization_pct must be between 1 and 90."
  }
}

variable "slo_p95_latency_ms" {
  description = "Maximum allowed p95 inference latency in milliseconds (10..60000)."
  type        = number
  default     = 600
  validation {
    condition     = var.slo_p95_latency_ms >= 10 && var.slo_p95_latency_ms <= 60000
    error_message = "slo_p95_latency_ms must be between 10 and 60000."
  }
}

variable "notification_channels" {
  description = "Optional Cloud Monitoring notification channel IDs."
  type        = list(string)
  default     = []
}
