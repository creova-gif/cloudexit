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

resource "google_gke_hub_membership" "ai_fleet_membership" {
  membership_id = var.membership_id
  project       = var.project_id
  location      = var.location
  labels        = local.common_labels

  endpoint {
    gke_cluster {
      resource_link = var.gke_cluster_resource_link
    }
  }

  authority {
    issuer = "https://container.googleapis.com/v1/${var.gke_cluster_resource_link}"
  }
}
