variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the LiteLLM AI Gateway."
  default     = "us-central1"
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
  description = "Team or service owner label."
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center identifier."
}

variable "workload_id" {
  type        = string
  description = "Workload identifier."
}

variable "model_id" {
  type        = string
  description = "Primary model routed by the gateway."
}

variable "lease_ttl" {
  type        = string
  description = "Lease TTL tag."
  default     = "none"
}

variable "gateway_image" {
  type        = string
  description = "Container image for LiteLLM AI Gateway."
  default     = "ghcr.io/berriai/litellm:main-v1.45.0"
}

variable "min_instance_count" {
  type        = number
  description = "Minimum Cloud Run instances (must be 0 in ephemeral environments)."
  default     = 0
  validation {
    condition     = var.environment != "ephemeral" || var.min_instance_count == 0
    error_message = "Ephemeral environments must enforce scale-to-zero (min_instance_count = 0)."
  }
}

variable "max_instance_count" {
  type        = number
  description = "Maximum Cloud Run instances."
  default     = 10
}

variable "max_concurrency" {
  type        = number
  description = "Maximum concurrent requests per gateway instance."
  default     = 80
}

variable "cpu_limit" {
  type        = string
  description = "CPU limit per gateway container."
  default     = "2"
}

variable "memory_limit" {
  type        = string
  description = "Memory limit per gateway container."
  default     = "2Gi"
}

variable "monthly_virtual_key_budget_usd" {
  type        = number
  description = "Hard monthly USD cap per virtual key."
  default     = 500
  validation {
    condition     = var.monthly_virtual_key_budget_usd > 0 && var.monthly_virtual_key_budget_usd <= 50000
    error_message = "monthly_virtual_key_budget_usd must be between 1 and 50000."
  }
}

variable "agent_max_steps_circuit_breaker" {
  type        = number
  description = "Maximum agentic loop steps permitted before circuit breaker termination."
  default     = 12
  validation {
    condition     = var.agent_max_steps_circuit_breaker >= 1 && var.agent_max_steps_circuit_breaker <= 50
    error_message = "agent_max_steps_circuit_breaker must be between 1 and 50."
  }
}
