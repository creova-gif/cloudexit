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

resource "google_vertex_ai_feature_online_store" "online_store" {
  name          = var.store_name
  project       = var.project_id
  region        = var.region
  force_destroy = false
  labels        = local.common_labels

  bigtable {
    auto_scaling {
      min_node_count         = var.min_node_count
      max_node_count         = var.max_node_count
      cpu_utilization_target = var.cpu_utilization_target
    }
  }

  encryption_spec {
    kms_key_name = var.kms_key_name
  }
}
