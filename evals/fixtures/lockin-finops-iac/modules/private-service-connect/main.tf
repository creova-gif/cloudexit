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
    network_role = "private-service-connect"
  }
}

resource "google_compute_address" "psc_endpoint_ip" {
  name         = "${var.org_id}-${var.environment}-psc-ip"
  project      = var.project_id
  region       = var.region
  subnetwork   = var.subnetwork_self_link
  address_type = "INTERNAL"
  purpose      = "GCE_ENDPOINT"
  labels       = local.common_labels
}

resource "google_compute_forwarding_rule" "psc_inference_rule" {
  name                  = "${var.org_id}-${var.environment}-psc-fwd"
  project               = var.project_id
  region                = var.region
  network               = var.network_self_link
  ip_address            = google_compute_address.psc_endpoint_ip.self_link
  load_balancing_scheme = ""
  target                = var.target_service_attachment
  labels                = local.common_labels
}

output "psc_ip_address_name" {
  value       = google_compute_address.psc_endpoint_ip.name
  description = "Allocated internal IP resource name for the PSC endpoint."
}

output "psc_forwarding_rule_name" {
  value       = google_compute_forwarding_rule.psc_inference_rule.name
  description = "Private Service Connect forwarding rule name."
}
