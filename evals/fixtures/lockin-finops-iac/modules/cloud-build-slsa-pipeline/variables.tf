variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the Cloud Build trigger."
  default     = "us-central1"
}

variable "trigger_name" {
  type        = string
  description = "Cloud Build SLSA pipeline trigger name."
}

variable "repository_resource_id" {
  type        = string
  description = "Cloud Build 2nd-gen repository resource ID."
}

variable "builder_service_account_id" {
  type        = string
  description = "Dedicated least-privilege Cloud Build service account resource ID."
}

variable "cloudbuild_yaml_path" {
  type        = string
  description = "Path to cloudbuild.yaml in the repository."
  default     = "cloudbuild.yaml"
}

variable "require_build_approval" {
  type        = bool
  description = "Whether human approval is required before executing production builds."
  default     = true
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
