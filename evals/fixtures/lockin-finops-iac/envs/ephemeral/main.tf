terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
  # Backend prefix configured dynamically in CI:
  # terraform init -backend-config="prefix=envs/ephemeral/pr-<N>"
  # -> gs://<state-bucket>/envs/ephemeral/pr-<N>/default.tfstate
}

variable "project_id" {
  type    = string
  default = "finops-ai-ephemeral"
}

variable "org_id" {
  type    = string
  default = "acme-ai"
  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.org_id))
    error_message = "org_id must match ^[a-z0-9-]{3,32}$."
  }
}

variable "cost_center" {
  type    = string
  default = "cc-ai-eval"
}

variable "lease_ttl_seconds" {
  type    = number
  default = 3600
}

variable "finops_pr_number" {
  type    = string
  default = "pr-1"
}

variable "finops_lease_expires_at" {
  type    = number
  default = 1893456000
}

module "ai_sandbox" {
  source                  = "../../modules/ai-compute-sandbox"
  project_id              = var.project_id
  org_id                  = var.org_id
  environment             = "ephemeral"
  cost_center             = var.cost_center
  machine_type            = "g2-standard-8"
  gpu_type                = "nvidia-l4"
  gpu_count               = 1
  provisioning_model      = "SPOT"
  lease_ttl_seconds       = var.lease_ttl_seconds
  finops_pr_number        = var.finops_pr_number
  finops_lease_expires_at = var.finops_lease_expires_at
}
