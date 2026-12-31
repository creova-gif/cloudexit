terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

locals {
  base_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
  ephemeral_labels = var.environment == "ephemeral" ? {
    finops_pr_number        = var.finops_pr_number
    finops_lease_expires_at = tostring(var.finops_lease_expires_at)
  } : {}
  effective_labels = merge(local.base_labels, local.ephemeral_labels)
}

resource "google_vertex_ai_endpoint" "ai_endpoint" {
  name         = "${var.org_id}-${var.environment}-vertex-endpoint"
  display_name = "${var.org_id}-${var.environment}-vertex-endpoint"
  description  = "FinOps-governed Vertex AI endpoint for ${var.org_id} (${var.environment})"
  project      = var.project_id
  location     = var.region
  labels       = local.effective_labels
  network      = var.network
}

output "endpoint_name" {
  value = google_vertex_ai_endpoint.ai_endpoint.name
}

output "effective_labels" {
  value = google_vertex_ai_endpoint.ai_endpoint.labels
}
