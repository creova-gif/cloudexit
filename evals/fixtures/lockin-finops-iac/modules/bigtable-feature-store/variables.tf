variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone for the primary Bigtable SSD cluster."
  default     = "us-central1-a"
}

variable "instance_name" {
  type        = string
  description = "Cloud Bigtable instance name for online feature serving and GraphRAG adjacency lookups."
}

variable "table_name" {
  type        = string
  description = "Cloud Bigtable table name."
  default     = "ai-feature-graph-store"
}

variable "min_nodes" {
  type        = number
  description = "Minimum autoscaled Bigtable SSD nodes."
  default     = 1
  validation {
    condition     = var.min_nodes >= 1 && var.min_nodes <= 30
    error_message = "min_nodes must be between 1 and 30."
  }
}

variable "max_nodes" {
  type        = number
  description = "Maximum autoscaled Bigtable SSD nodes (hard FinOps ceiling)."
  default     = 6
  validation {
    condition     = var.max_nodes >= 1 && var.max_nodes <= 50
    error_message = "max_nodes must be between 1 and 50."
  }
}

variable "cpu_target_percent" {
  type        = number
  description = "Target CPU utilization percentage for Bigtable cluster autoscaling."
  default     = 65
  validation {
    condition     = var.cpu_target_percent >= 30 && var.cpu_target_percent <= 80
    error_message = "cpu_target_percent must be between 30 and 80."
  }
}

variable "kms_key_name" {
  type        = string
  description = "Customer-managed Cloud KMS key resource ID for CMEK encryption at rest."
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
