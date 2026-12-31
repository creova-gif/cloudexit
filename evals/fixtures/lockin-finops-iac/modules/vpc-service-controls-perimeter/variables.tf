variable "access_policy_id" {
  type        = string
  description = "Organization Access Context Manager numeric policy ID."
}

variable "perimeter_name" {
  type        = string
  description = "VPC Service Controls perimeter identifier."
}

variable "project_number" {
  type        = string
  description = "Numeric GCP project number enclosed within the VPC-SC perimeter."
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
