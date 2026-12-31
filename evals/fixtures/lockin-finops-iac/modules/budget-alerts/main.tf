terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

resource "google_pubsub_topic" "budget_alerts" {
  name    = "${var.org_id}-${var.environment}-finops-budget-alerts"
  project = var.project_id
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

variable "monthly_budget_usd" {
  type        = number
  description = "Monthly FinOps budget cap in USD"
  validation {
    condition     = var.monthly_budget_usd > 0
    error_message = "monthly_budget_usd must be greater than 0."
  }
}

output "budget_alert_topic_id" {
  value = google_pubsub_topic.budget_alerts.id
}

output "monthly_budget_usd" {
  value = var.monthly_budget_usd
}
