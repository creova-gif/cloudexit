terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

resource "google_secret_manager_secret" "tenant_secret" {
  for_each  = toset(var.secret_names)
  project   = var.project_id
  secret_id = "${var.org_id}-${var.environment}-${each.key}"

  replication {
    auto {}
  }

  labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
}

variable "project_id" {
  type = string
}

variable "org_id" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.org_id))
    error_message = "org_id must match ^[a-z0-9-]{3,32}$."
  }
}

variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod", "ephemeral"], var.environment)
    error_message = "environment must be one of: dev, staging, prod, ephemeral."
  }
}

variable "cost_center" {
  type = string
}

variable "secret_names" {
  type        = list(string)
  default     = ["model-registry-token", "telemetry-ingest-key"]
  description = "Logical secret names scoped under org_id and environment"
}

output "secret_ids" {
  value = { for k, v in google_secret_manager_secret.tenant_secret : k => v.secret_id }
}
