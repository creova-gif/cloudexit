variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "backend_bucket_name" {
  type        = string
  description = "Cloud CDN backend bucket resource name."
}

variable "gcs_bucket_name" {
  type        = string
  description = "Underlying GCS bucket storing quantized edge SLM weights (.gguf / .onnx / .safetensors)."
}

variable "default_ttl_seconds" {
  type        = number
  description = "Default CDN edge cache TTL in seconds (300 to 86400)."
  default     = 3600
  validation {
    condition     = var.default_ttl_seconds >= 300 && var.default_ttl_seconds <= 86400
    error_message = "default_ttl_seconds must be between 300 and 86400."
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
