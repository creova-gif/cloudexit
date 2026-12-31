variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone for the Cloud IDS endpoint."
  default     = "us-central1-a"
}

variable "endpoint_name" {
  type        = string
  description = "Cloud IDS endpoint name."
}

variable "network_id" {
  type        = string
  description = "Full VPC network resource ID or self_link."
}

variable "min_severity" {
  type        = string
  description = "Minimum threat severity level to alert on (INFORMATIONAL, LOW, MEDIUM, HIGH)."
  default     = "MEDIUM"
  validation {
    condition     = contains(["INFORMATIONAL", "LOW", "MEDIUM", "HIGH"], var.min_severity)
    error_message = "min_severity must be one of INFORMATIONAL, LOW, MEDIUM, or HIGH."
  }
}

variable "threat_exceptions" {
  type        = list(string)
  description = "Optional list of exempted signature IDs."
  default     = []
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
