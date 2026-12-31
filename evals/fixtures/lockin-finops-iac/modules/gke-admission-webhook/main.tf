terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

locals {
  common_labels = {
    environment  = var.environment
    owner        = var.owner
    cost_center  = var.cost_center
    workload_id  = var.workload_id
    model_id     = var.model_id
    lease_ttl    = var.lease_ttl
    org_id       = var.org_id
    managed_by   = "terraform"
    service_role = "gke-admission-webhook"
  }
}

resource "google_cloud_run_v2_service" "admission_webhook" {
  name                = "${var.org_id}-${var.environment}-k8s-webhook"
  location            = var.region
  project             = var.project_id
  deletion_protection = var.environment == "prod"
  ingress             = "INGRESS_TRAFFIC_INTERNAL_ONLY"
  labels              = local.common_labels

  template {
    scaling {
      min_instance_count = var.min_instance_count
      max_instance_count = var.max_instance_count
    }

    containers {
      image = var.webhook_image

      env {
        name  = "THERMOSTAT_POLICY_ID"
        value = var.policy_id
      }

      env {
        name  = "THERMOSTAT_MAX_LEASE_TTL_SECONDS"
        value = tostring(var.max_lease_ttl_seconds)
      }
    }
  }
}

output "webhook_service_name" {
  value       = google_cloud_run_v2_service.admission_webhook.name
  description = "Cloud Run v2 GKE Admission Webhook service name."
}

output "webhook_uri" {
  value       = google_cloud_run_v2_service.admission_webhook.uri
  description = "Internal URI for the GKE Admission Webhook service."
}
