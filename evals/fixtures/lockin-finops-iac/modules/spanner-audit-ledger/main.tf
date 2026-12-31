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
    environment = var.environment
    owner       = var.owner
    cost_center = var.cost_center
    workload_id = var.workload_id
    model_id    = var.model_id
    lease_ttl   = var.lease_ttl
    org_id      = var.org_id
    managed_by  = "terraform"
    data_role   = "spanner-audit-ledger"
  }
}

resource "google_spanner_instance" "audit_ledger_instance" {
  name             = "${var.org_id}-${var.environment}-audit-spanner"
  project          = var.project_id
  config           = var.instance_config
  display_name     = "${var.org_id} FinOps SHA-256 Audit Ledger"
  processing_units = var.processing_units
  labels           = local.common_labels
  force_destroy    = var.environment == "ephemeral"
}

resource "google_spanner_database" "audit_ledger_db" {
  instance            = google_spanner_instance.audit_ledger_instance.name
  name                = "finops_audit_chain"
  project             = var.project_id
  deletion_protection = var.environment == "prod"
}

output "spanner_instance_name" {
  value       = google_spanner_instance.audit_ledger_instance.name
  description = "Cloud Spanner instance name for the tamper-evident FinOps audit ledger."
}

output "spanner_database_name" {
  value       = google_spanner_database.audit_ledger_db.name
  description = "Cloud Spanner database name storing SHA-256 hash-chained audit entries."
}
