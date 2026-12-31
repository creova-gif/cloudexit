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
    pipeline_tag = "dataproc-data-curation"
  }
}

resource "google_dataproc_cluster" "curation_cluster" {
  name    = "${var.org_id}-${var.environment}-curation"
  project = var.project_id
  region  = var.region
  labels  = local.common_labels

  cluster_config {
    master_config {
      num_instances = 1
      machine_type  = var.master_machine_type
    }

    worker_config {
      num_instances = var.primary_worker_count
      machine_type  = var.worker_machine_type
    }

    preemptible_worker_config {
      num_instances  = var.spot_secondary_worker_count
      preemptibility = "SPOT"
    }
  }
}

output "dataproc_cluster_name" {
  value       = google_dataproc_cluster.curation_cluster.name
  description = "Cloud Dataproc data curation and deduplication cluster name."
}

output "spot_secondary_workers" {
  value       = var.spot_secondary_worker_count
  description = "Provisioned Spot secondary workers for elastic Spark curation."
}
