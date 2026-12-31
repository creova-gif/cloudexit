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
    storage_role = "filestore-nfs-model-cache"
  }
}

resource "google_filestore_instance" "model_cache" {
  name     = "${var.org_id}-${var.environment}-model-nfs"
  location = var.zone
  project  = var.project_id
  tier     = var.filestore_tier
  labels   = local.common_labels

  file_shares {
    capacity_gb = var.capacity_gb
    name        = "model_weights"
  }

  networks {
    network = var.network_name
    modes   = ["MODE_IPV4"]
  }
}

output "filestore_instance_name" {
  value       = google_filestore_instance.model_cache.name
  description = "Cloud Filestore NFS model weight cache instance name."
}

output "filestore_capacity_gb" {
  value       = var.capacity_gb
  description = "Provisioned NFS model weight cache capacity in GB."
}
