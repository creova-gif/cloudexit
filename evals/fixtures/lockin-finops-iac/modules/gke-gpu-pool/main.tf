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
  base_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
  ephemeral_labels = var.environment == "ephemeral" ? {
    finops_pr_number        = var.finops_pr_number
    finops_lease_expires_at = tostring(var.finops_lease_expires_at)
  } : {}
  effective_labels = merge(local.base_labels, local.ephemeral_labels)
}

resource "google_container_node_pool" "gpu_pool" {
  name     = "${var.org_id}-${var.environment}-gpu-pool"
  project  = var.project_id
  location = var.location
  cluster  = var.cluster_name

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    machine_type    = var.machine_type
    spot            = var.spot
    resource_labels = local.effective_labels

    guest_accelerator {
      type  = var.gpu_type
      count = var.gpu_count
    }
  }

  lifecycle {
    precondition {
      condition     = var.environment != "ephemeral" || var.min_node_count == 0
      error_message = "Ephemeral GKE GPU node pools must scale to zero (min_node_count == 0) when idle to prevent runaway spend."
    }
  }
}

output "node_pool_name" {
  value = google_container_node_pool.gpu_pool.name
}

output "effective_labels" {
  value = google_container_node_pool.gpu_pool.node_config[0].resource_labels
}

output "min_node_count" {
  value = var.min_node_count
}

output "max_node_count" {
  value = var.max_node_count
}
