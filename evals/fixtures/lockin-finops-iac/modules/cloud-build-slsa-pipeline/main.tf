terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_cloudbuild_trigger" "slsa_ai_container_build" {
  name            = var.trigger_name
  project         = var.project_id
  location        = var.region
  description     = "SLSA Level 3 verifiable container build pipeline for AI serving images (${var.workload_id})"
  service_account = var.builder_service_account_id
  filename        = var.cloudbuild_yaml_path

  repository_event_config {
    repository = var.repository_resource_id
    push {
      branch = "^main$"
    }
  }

  approval_config {
    approval_required = var.require_build_approval
  }
}
