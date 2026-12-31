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
    network_role = "fleet-broker-dns"
  }
}

resource "google_dns_managed_zone" "fleet_private_zone" {
  name        = "${var.org_id}-${var.environment}-ai-fleet-zone"
  project     = var.project_id
  dns_name    = var.dns_zone_domain
  description = "Private DNS zone for multi-pool AI inference fleet routing"
  visibility  = "private"
  labels      = local.common_labels
}

output "managed_zone_name" {
  value       = google_dns_managed_zone.fleet_private_zone.name
  description = "Cloud DNS private managed zone name."
}

output "dns_zone_domain" {
  value       = google_dns_managed_zone.fleet_private_zone.dns_name
  description = "Configured DNS domain for the AI fleet."
}
