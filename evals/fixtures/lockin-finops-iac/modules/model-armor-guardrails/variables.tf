variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the Model Armor guardrail proxy."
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
  description = "Protected model identifier."
}

variable "lease_ttl" {
  type        = string
  description = "Lease TTL tag."
  default     = "none"
}

variable "guardrail_image" {
  type        = string
  description = "Container image for the Model Armor guardrail proxy."
  default     = "us-docker.pkg.dev/cloudrun/container/hello:latest"
}

variable "min_instance_count" {
  type        = number
  description = "Minimum guardrail instances (must be 0 in ephemeral environments)."
  default     = 0
  validation {
    condition     = var.environment != "ephemeral" || var.min_instance_count == 0
    error_message = "Ephemeral environments must enforce scale-to-zero (min_instance_count = 0)."
  }
}

variable "max_instance_count" {
  type        = number
  description = "Maximum guardrail instances."
  default     = 8
}

variable "max_output_tokens_cap" {
  type        = number
  description = "Hard per-request output token ceiling enforced by the guardrail."
  default     = 4096
  validation {
    condition     = var.max_output_tokens_cap >= 128 && var.max_output_tokens_cap <= 32768
    error_message = "max_output_tokens_cap must be between 128 and 32768 tokens."
  }
}

variable "pii_redaction_mode" {
  type        = string
  description = "PII/PHI redaction enforcement mode."
  default     = "STRICT_MASK"
  validation {
    condition     = contains(["STRICT_MASK", "AUDIT_ONLY", "BLOCK_REQUEST"], var.pii_redaction_mode)
    error_message = "pii_redaction_mode must be one of STRICT_MASK, AUDIT_ONLY, BLOCK_REQUEST."
  }
}

variable "block_prompt_injection" {
  type        = bool
  description = "Block requests flagged for prompt injection or jailbreak."
  default     = true
}
