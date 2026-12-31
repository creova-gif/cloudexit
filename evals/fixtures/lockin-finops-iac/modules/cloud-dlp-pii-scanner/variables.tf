variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the Cloud DLP inspection template."
  default     = "us-central1"
}

variable "template_display_name" {
  type        = string
  description = "Display name for the Cloud DLP PII/PHI inspection template."
  default     = "ai-prompt-rag-pii-inspector"
}

variable "min_likelihood" {
  type        = string
  description = "Minimum DLP detection likelihood (POSSIBLE, LIKELY, VERY_LIKELY)."
  default     = "POSSIBLE"
  validation {
    condition     = contains(["POSSIBLE", "LIKELY", "VERY_LIKELY"], var.min_likelihood)
    error_message = "min_likelihood must be one of POSSIBLE, LIKELY, or VERY_LIKELY."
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
