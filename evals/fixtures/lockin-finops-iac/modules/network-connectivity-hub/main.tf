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

resource "google_network_connectivity_hub" "ai_backbone_hub" {
  name        = var.hub_name
  project     = var.project_id
  description = "Network Connectivity Center hub for multi-region AI cluster mesh (${var.workload_id})"
  labels      = local.common_labels
}

resource "google_network_connectivity_spoke" "ai_vpc_spoke" {
  name        = "${var.hub_name}-vpc-spoke"
  project     = var.project_id
  location    = "global"
  hub         = google_network_connectivity_hub.ai_backbone_hub.id
  description = "Primary AI compute VPC spoke attached to NCC hub (${var.workload_id})"
  labels      = local.common_labels

  linked_vpc_network {
    uri = var.vpc_network_uri
  }
}
