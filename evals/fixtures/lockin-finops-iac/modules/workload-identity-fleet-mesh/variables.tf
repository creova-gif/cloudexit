variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "location" {
  type        = string
  description = "GKE Hub membership location (global or regional)."
  default     = "global"
}

variable "membership_id" {
  type        = string
  description = "GKE Fleet membership identifier."
}

variable "gke_cluster_resource_link" {
  type        = string
  description = "Full resource link of the GKE cluster (//container.googleapis.com/projects/*/locations/*/clusters/*)."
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
