terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_access_context_manager_service_perimeter" "ai_sovereign_perimeter" {
  parent         = "accessPolicies/${var.access_policy_id}"
  name           = "accessPolicies/${var.access_policy_id}/servicePerimeters/${var.perimeter_name}"
  title          = var.perimeter_name
  perimeter_type = "PERIMETER_TYPE_REGULAR"
  description    = "Zero-exfiltration VPC Service Controls perimeter for sovereign AI workloads (${var.workload_id})"

  status {
    resources = ["projects/${var.project_number}"]
    restricted_services = [
      "aiplatform.googleapis.com",
      "storage.googleapis.com",
      "bigquery.googleapis.com",
      "spanner.googleapis.com",
      "bigtable.googleapis.com",
    ]
  }
}
