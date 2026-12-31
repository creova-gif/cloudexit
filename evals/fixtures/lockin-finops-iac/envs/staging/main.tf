terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

variable "project_id" {
  type    = string
  default = "finops-ai-staging"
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
  default = "cc-ai-platform"
}

module "network" {
  source      = "../../modules/vpc-network"
  project_id  = var.project_id
  org_id      = var.org_id
  environment = "staging"
  cost_center = var.cost_center
}

module "budgets" {
  source             = "../../modules/budget-alerts"
  project_id         = var.project_id
  org_id             = var.org_id
  environment        = "staging"
  cost_center        = var.cost_center
  monthly_budget_usd = 1000
}

module "ai_sandbox" {
  source             = "../../modules/ai-compute-sandbox"
  project_id         = var.project_id
  org_id             = var.org_id
  environment        = "staging"
  cost_center        = var.cost_center
  subnetwork         = module.network.subnetwork_id
  machine_type       = "g2-standard-8"
  gpu_type           = "nvidia-l4"
  gpu_count          = 1
  provisioning_model = "SPOT"
}
