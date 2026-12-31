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

resource "google_cloud_run_v2_service" "ai_inference" {
  name                = "${var.org_id}-${var.environment}-ai-inference"
  project             = var.project_id
  location            = var.region
  ingress             = var.ingress
  deletion_protection = var.environment == "prod"
  labels              = local.effective_labels

  template {
    scaling {
      min_instance_count = var.min_instance_count
      max_instance_count = var.max_instance_count
    }

    containers {
      image = var.container_image

      resources {
        limits = {
          cpu    = var.cpu_limit
          memory = var.memory_limit
        }
        cpu_idle = true
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.environment != "ephemeral" || var.min_instance_count == 0
      error_message = "Ephemeral Cloud Run inference services must scale to zero (min_instance_count == 0) when idle to prevent runaway spend."
    }
  }
}

output "service_name" {
  value = google_cloud_run_v2_service.ai_inference.name
}

output "effective_labels" {
  value = google_cloud_run_v2_service.ai_inference.labels
}

output "min_instance_count" {
  value = var.min_instance_count
}

output "max_instance_count" {
  value = var.max_instance_count
}
