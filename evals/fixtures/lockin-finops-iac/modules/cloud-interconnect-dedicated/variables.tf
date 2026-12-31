variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "region" {
  type        = string
  description = "GCP region for the Interconnect VLAN attachment."
  default     = "us-central1"
}

variable "attachment_name" {
  type        = string
  description = "Dedicated Interconnect VLAN attachment name."
}

variable "cloud_router_id" {
  type        = string
  description = "Cloud Router resource ID or self_link."
}

variable "interconnect_id" {
  type        = string
  description = "Dedicated Interconnect physical link resource ID."
}

variable "bandwidth" {
  type        = string
  description = "Provisioned capacity (BPS_10G, BPS_20G, BPS_50G, BPS_100G)."
  default     = "BPS_50G"
  validation {
    condition     = contains(["BPS_10G", "BPS_20G", "BPS_50G", "BPS_100G"], var.bandwidth)
    error_message = "bandwidth must be one of BPS_10G, BPS_20G, BPS_50G, or BPS_100G."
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
