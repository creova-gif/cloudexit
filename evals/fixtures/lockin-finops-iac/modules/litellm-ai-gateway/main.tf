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
    service_role = "litellm-ai-gateway"
  }
}

resource "google_cloud_run_v2_service" "litellm_gateway" {
  name                = "${var.org_id}-${var.environment}-litellm-gw"
  location            = var.region
  project             = var.project_id
  deletion_protection = var.environment == "prod"
  ingress             = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
  labels              = local.common_labels

  template {
    scaling {
      min_instance_count = var.min_instance_count
      max_instance_count = var.max_instance_count
    }

    max_instance_request_concurrency = var.max_concurrency

    containers {
      image = var.gateway_image

      resources {
        limits = {
          cpu    = var.cpu_limit
          memory = var.memory_limit
        }
      }

      env {
        name  = "LITELLM_MAX_BUDGET_USD"
        value = tostring(var.monthly_virtual_key_budget_usd)
      }

      env {
        name  = "LITELLM_DEFAULT_MAX_STEPS"
        value = tostring(var.agent_max_steps_circuit_breaker)
      }
    }
  }
}

output "gateway_service_name" {
  value       = google_cloud_run_v2_service.litellm_gateway.name
  description = "Cloud Run v2 LiteLLM AI Gateway service name."
}

output "gateway_uri" {
  value       = google_cloud_run_v2_service.litellm_gateway.uri
  description = "Internal URI of the LiteLLM AI Gateway proxy."
}
