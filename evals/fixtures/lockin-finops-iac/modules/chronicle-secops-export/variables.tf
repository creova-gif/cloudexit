variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "sink_name" {
  type        = string
  description = "Cloud Logging project sink name for SecOps export."
}

variable "destination_uri" {
  type        = string
  description = "Destination URI (e.g. bigquery.googleapis.com/projects/... or storage.googleapis.com/...)."
}

variable "log_filter" {
  type        = string
  description = "Cloud Logging filter expression for AI security and FinOps audit events."
  default     = "resource.type=(\"cloud_run_revision\" OR \"ids.googleapis.com/Endpoint\" OR \"gce_instance\") AND severity>=NOTICE"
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
