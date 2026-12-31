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
    storage_role = "model-weights-and-lora"
  }
}

resource "google_storage_bucket" "model_weights" {
  name                        = "${var.project_id}-${var.org_id}-${var.environment}-weights"
  location                    = var.region
  project                     = var.project_id
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.environment == "ephemeral"
  labels                      = local.common_labels

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = var.archive_checkpoint_days
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  lifecycle_rule {
    condition {
      num_newer_versions = var.max_retained_checkpoint_versions
    }
    action {
      type = "Delete"
    }
  }
}

output "weights_bucket_name" {
  value       = google_storage_bucket.model_weights.name
  description = "GCS bucket name storing quantized model weights and LoRA adapters."
}

output "weights_bucket_url" {
  value       = google_storage_bucket.model_weights.url
  description = "gs:// URI for the model weights bucket."
}
