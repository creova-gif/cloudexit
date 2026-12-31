terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_logging_project_sink" "secops_chronicle_sink" {
  name                   = var.sink_name
  project                = var.project_id
  destination            = var.destination_uri
  filter                 = var.log_filter
  unique_writer_identity = true
  description            = "Chronicle SecOps SIEM export sink for AI Control Plane, Cloud IDS, and Model Armor (${var.workload_id})"
}
