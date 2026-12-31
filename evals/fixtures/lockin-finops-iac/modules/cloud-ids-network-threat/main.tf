terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_cloud_ids_endpoint" "ai_vpc_ids" {
  name              = var.endpoint_name
  project           = var.project_id
  location          = var.zone
  network           = var.network_id
  severity          = var.min_severity
  threat_exceptions = var.threat_exceptions
  description       = "Managed Cloud IDS threat detection endpoint for sovereign AI compute VPC (${var.workload_id})"
}
