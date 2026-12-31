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
  effective_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
}

resource "google_alloydb_cluster" "vector_cluster" {
  cluster_id          = "${var.org_id}-${var.environment}-alloydb-vec"
  project             = var.project_id
  location            = var.region
  deletion_protection = var.environment == "prod"
  labels              = local.effective_labels

  network_config {
    network = var.network
  }
}

resource "google_alloydb_instance" "primary" {
  cluster       = google_alloydb_cluster.vector_cluster.name
  instance_id   = "${var.org_id}-${var.environment}-vec-primary"
  instance_type = "PRIMARY"
  labels        = local.effective_labels

  machine_config {
    cpu_count = var.cpu_count
  }

  database_flags = {
    "alloydb.iam_authentication" = "on"
  }
}

output "cluster_id" {
  value = google_alloydb_cluster.vector_cluster.cluster_id
}

output "instance_id" {
  value = google_alloydb_instance.primary.instance_id
}
