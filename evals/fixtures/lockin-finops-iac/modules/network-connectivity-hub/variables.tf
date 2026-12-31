variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "hub_name" {
  type        = string
  description = "Network Connectivity Center hub name."
}

variable "vpc_network_uri" {
  type        = string
  description = "URI of the AI compute VPC network linked as a spoke."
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
