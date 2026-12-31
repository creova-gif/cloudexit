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
  effective_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
  sanitized_dataset_id = replace("${var.org_id}_${var.environment}_finops_ledger", "-", "_")
}

resource "google_bigquery_dataset" "finops_ledger" {
  project       = var.project_id
  dataset_id    = local.sanitized_dataset_id
  location      = var.location
  friendly_name = "${var.org_id} (${var.environment}) FinOps Receipt & Token Economics Ledger"
  labels        = local.effective_labels
}

resource "google_bigquery_table" "receipt_events" {
  project             = var.project_id
  dataset_id          = google_bigquery_dataset.finops_ledger.dataset_id
  table_id            = "receipt_events"
  deletion_protection = var.environment == "prod"
  labels              = local.effective_labels

  time_partitioning {
    type          = "DAY"
    expiration_ms = var.partition_expiration_days * 86400000
  }
}

output "dataset_id" {
  value = google_bigquery_dataset.finops_ledger.dataset_id
}

output "table_id" {
  value = google_bigquery_table.receipt_events.table_id
}
