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
    service_role = "model-armor-guardrails"
  }
}

resource "google_cloud_run_v2_service" "model_armor_proxy" {
  name                = "${var.org_id}-${var.environment}-model-armor"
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

    containers {
      image = var.guardrail_image

      env {
        name  = "GUARDRAIL_MAX_OUTPUT_TOKENS"
        value = tostring(var.max_output_tokens_cap)
      }

      env {
        name  = "GUARDRAIL_PII_REDACTION_MODE"
        value = var.pii_redaction_mode
      }

      env {
        name  = "GUARDRAIL_BLOCK_PROMPT_INJECTION"
        value = tostring(var.block_prompt_injection)
      }
    }
  }
}

output "guardrail_service_name" {
  value       = google_cloud_run_v2_service.model_armor_proxy.name
  description = "Cloud Run v2 Model Armor guardrail proxy service name."
}

output "guardrail_uri" {
  value       = google_cloud_run_v2_service.model_armor_proxy.uri
  description = "Internal URI for the Model Armor guardrail proxy."
}
