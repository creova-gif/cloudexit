variable "project_id" {
  type        = string
  description = "GCP project ID."
}

variable "zone" {
  type        = string
  description = "GCP zone for the Confidential AI instance."
  default     = "us-central1-a"
}

variable "org_id" {
  type        = string
  description = "Tenant organization identifier."
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$", var.org_id))
    error_message = "org_id must be lowercase alphanumeric with hyphens (3-32 chars)."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment."
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of dev, staging, prod, ephemeral."
  }
}

variable "owner" {
  type        = string
  description = "Team or service owner."
}

variable "cost_center" {
  type        = string
  description = "FinOps cost center."
}

variable "workload_id" {
  type        = string
  description = "Workload identifier."
}

variable "model_id" {
  type        = string
  description = "Model identifier."
}

variable "lease_ttl" {
  type        = string
  description = "Lease TTL tag."
  default     = "none"
}

variable "machine_type" {
  type        = string
  description = "Confidential VM machine type (n2d-standard-8, n2d-standard-16, c3d-standard-8)."
  default     = "n2d-standard-8"
}

variable "confidential_instance_type" {
  type        = string
  description = "Hardware memory encryption mode (SEV or SEV_SNP)."
  default     = "SEV_SNP"
  validation {
    condition     = contains(["SEV", "SEV_SNP"], var.confidential_instance_type)
    error_message = "confidential_instance_type must be SEV or SEV_SNP."
  }
}

variable "subnetwork_self_link" {
  type        = string
  description = "Private subnetwork self-link."
}
