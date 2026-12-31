variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "topic_name" {
  type        = string
  description = "Cloud Pub/Sub event bus topic name."
}

variable "kms_key_name" {
  type        = string
  description = "Customer-managed Cloud KMS key resource ID for CMEK topic encryption."
}

variable "retention_hours" {
  type        = number
  description = "Message retention window in hours (1 to 168)."
  default     = 24
  validation {
    condition     = var.retention_hours >= 1 && var.retention_hours <= 168
    error_message = "retention_hours must be between 1 and 168."
  }
}

variable "ack_deadline_seconds" {
  type        = number
  description = "Subscription acknowledgement deadline in seconds (10 to 600)."
  default     = 60
  validation {
    condition     = var.ack_deadline_seconds >= 10 && var.ack_deadline_seconds <= 600
    error_message = "ack_deadline_seconds must be between 10 and 600."
  }
}

variable "max_delivery_attempts" {
  type        = number
  description = "Maximum delivery attempts before routing poison messages to the dead-letter topic."
  default     = 5
  validation {
    condition     = var.max_delivery_attempts >= 5 && var.max_delivery_attempts <= 100
    error_message = "max_delivery_attempts must be between 5 and 100."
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
