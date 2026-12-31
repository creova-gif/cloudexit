terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

locals {
  common_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    workload_id = var.workload_id
    managed_by  = "terraform-finops-iac"
  }
}

resource "google_privateca_ca_pool" "ai_mtls_pool" {
  name     = var.ca_pool_name
  project  = var.project_id
  location = var.region
  tier     = "ENTERPRISE"
  labels   = local.common_labels

  publishing_options {
    publish_ca_cert = true
    publish_crl     = true
  }
}
