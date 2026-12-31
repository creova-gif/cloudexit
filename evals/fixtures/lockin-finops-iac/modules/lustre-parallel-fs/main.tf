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
    storage_role = "lustre-parallel-scratch"
  }
}

resource "google_compute_disk" "lustre_ost_volume" {
  name    = "${var.org_id}-${var.environment}-lustre-ost"
  project = var.project_id
  zone    = var.zone
  type    = var.disk_type
  size    = var.capacity_gb
  labels  = local.common_labels
}

output "lustre_volume_name" {
  value       = google_compute_disk.lustre_ost_volume.name
  description = "Provisioned high-IOPS parallel scratch volume name."
}

output "lustre_capacity_gb" {
  value       = var.capacity_gb
  description = "Provisioned parallel scratch storage capacity in GB."
}
