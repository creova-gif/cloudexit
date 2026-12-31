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

resource "google_bigtable_instance" "feature_store" {
  name                = var.instance_name
  project             = var.project_id
  deletion_protection = true
  labels              = local.common_labels

  cluster {
    cluster_id   = "${var.instance_name}-c1"
    zone         = var.zone
    storage_type = "SSD"
    kms_key_name = var.kms_key_name

    autoscaling_config {
      min_nodes      = var.min_nodes
      max_nodes      = var.max_nodes
      cpu_target     = var.cpu_target_percent
      storage_target = 2560
    }
  }
}

resource "google_bigtable_table" "feature_vectors" {
  name          = var.table_name
  project       = var.project_id
  instance_name = google_bigtable_instance.feature_store.name

  column_family {
    family = "embeddings"
  }

  column_family {
    family = "graph_adjacency"
  }
}
