variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for Vertex AI Feature Online Store."
  default     = "us-central1"
}

variable "store_name" {
  type        = string
  description = "Vertex AI Feature Online Store name (underscores only)."
}

variable "min_node_count" {
  type        = number
  description = "Minimum online store serving nodes."
  default     = 1
  validation {
    condition     = var.min_node_count >= 1 && var.min_node_count <= 20
    error_message = "min_node_count must be between 1 and 20."
  }
}

variable "max_node_count" {
  type        = number
  description = "Maximum online store serving nodes (hard FinOps ceiling)."
  default     = 6
  validation {
    condition     = var.max_node_count >= 1 && var.max_node_count <= 50
    error_message = "max_node_count must be between 1 and 50."
  }
}

variable "cpu_utilization_target" {
  type        = number
  description = "Target CPU utilization percentage for online store autoscaling."
  default     = 60
  validation {
    condition     = var.cpu_utilization_target >= 20 && var.cpu_utilization_target <= 80
    error_message = "cpu_utilization_target must be between 20 and 80."
  }
}

variable "kms_key_name" {
  type        = string
  description = "Customer-managed Cloud KMS key resource ID for CMEK encryption."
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
