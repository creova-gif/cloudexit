variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the Cloud Tasks queue."
  default     = "us-central1"
}

variable "queue_name" {
  type        = string
  description = "Cloud Tasks rate-controlled queue name."
}

variable "max_dispatches_per_second" {
  type        = number
  description = "Maximum task dispatches per second (token-bucket rate ceiling)."
  default     = 50
  validation {
    condition     = var.max_dispatches_per_second >= 1 && var.max_dispatches_per_second <= 500
    error_message = "max_dispatches_per_second must be between 1 and 500."
  }
}

variable "max_concurrent_dispatches" {
  type        = number
  description = "Maximum concurrent in-flight task dispatches."
  default     = 32
  validation {
    condition     = var.max_concurrent_dispatches >= 1 && var.max_concurrent_dispatches <= 1000
    error_message = "max_concurrent_dispatches must be between 1 and 1000."
  }
}

variable "max_retry_attempts" {
  type        = number
  description = "Maximum retry attempts on transient 429/503 downstream errors."
  default     = 5
  validation {
    condition     = var.max_retry_attempts >= 1 && var.max_retry_attempts <= 20
    error_message = "max_retry_attempts must be between 1 and 20."
  }
}

variable "org_id" {
  type        = string
  description = "Organization identifier for FinOps cost attribution."
}

variable "environment" {
  type        = string
  description = "Deployment environment."
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center code."
}

variable "workload_id" {
  type        = string
  description = "AI workload identifier."
}
