variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "service_name" {
  type        = string
  description = "Media CDN Edge Cache service name."
}

variable "origin_bucket_uri" {
  type        = string
  description = "GCS bucket URI or FQDN serving generative video/audio assets."
}

variable "domain_host" {
  type        = string
  description = "Public hostname for the Media CDN edge service."
  default     = "media.ai.example.com"
}

variable "default_ttl_seconds" {
  type        = number
  description = "Default edge cache TTL in seconds."
  default     = 3600
  validation {
    condition     = var.default_ttl_seconds >= 60 && var.default_ttl_seconds <= 86400
    error_message = "default_ttl_seconds must be between 60 and 86400."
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
