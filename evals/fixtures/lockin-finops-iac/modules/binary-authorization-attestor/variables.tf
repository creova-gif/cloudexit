variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "attestor_id" {
  type        = string
  description = "Full Binary Authorization attestor resource ID (projects/*/attestors/*)."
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
