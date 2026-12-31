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
    compute_role = "kuberay-distributed-cluster"
  }
}

resource "google_container_node_pool" "ray_head_pool" {
  name       = "${var.org_id}-${var.environment}-ray-head"
  project    = var.project_id
  location   = var.zone
  cluster    = var.cluster_name
  node_count = 1

  node_config {
    machine_type = var.head_machine_type
    spot         = var.environment == "ephemeral"
    labels       = merge(local.common_labels, { ray_node_type = "head" })

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
  }
}

resource "google_container_node_pool" "ray_gpu_workers" {
  name       = "${var.org_id}-${var.environment}-ray-workers"
  project    = var.project_id
  location   = var.zone
  cluster    = var.cluster_name
  node_count = var.min_worker_nodes

  autoscaling {
    min_node_count = var.min_worker_nodes
    max_node_count = var.max_worker_nodes
  }

  node_config {
    machine_type = var.worker_machine_type
    spot         = var.spot_workers
    labels       = merge(local.common_labels, { ray_node_type = "worker" })

    guest_accelerator {
      type  = var.worker_gpu_type
      count = var.worker_gpu_count
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
  }
}

output "ray_head_pool_name" {
  value       = google_container_node_pool.ray_head_pool.name
  description = "KubeRay head node pool name."
}

output "ray_worker_pool_name" {
  value       = google_container_node_pool.ray_gpu_workers.name
  description = "KubeRay GPU worker node pool name."
}
