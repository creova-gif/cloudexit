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
    compute_role = "tpu-multislice-cluster"
  }
}

resource "google_container_node_pool" "tpu_slice_pool" {
  name       = "${var.org_id}-${var.environment}-tpu-pool"
  project    = var.project_id
  location   = var.zone
  cluster    = var.cluster_name
  node_count = var.min_node_count

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  placement_policy {
    type         = "COMPACT"
    tpu_topology = var.tpu_topology
  }

  node_config {
    machine_type = var.tpu_machine_type
    spot         = var.spot_enabled
    labels       = local.common_labels

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
  }
}

output "tpu_node_pool_name" {
  value       = google_container_node_pool.tpu_slice_pool.name
  description = "Provisioned GKE Cloud TPU multislice node pool name."
}

output "tpu_topology" {
  value       = var.tpu_topology
  description = "Configured TPU Inter-Chip Interconnect (ICI) topology."
}
