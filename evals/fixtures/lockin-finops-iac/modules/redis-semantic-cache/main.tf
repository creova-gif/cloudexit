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

resource "google_redis_instance" "semantic_cache" {
  name                    = "${var.org_id}-${var.environment}-semantic-cache"
  project                 = var.project_id
  region                  = var.region
  tier                    = var.environment == "prod" ? "STANDARD_HA" : "BASIC"
  memory_size_gb          = var.memory_size_gb
  redis_version           = "REDIS_7_0"
  transit_encryption_mode = "SERVER_AUTHENTICATION"
  auth_enabled            = true
  labels                  = local.effective_labels
}

output "redis_instance_name" {
  value = google_redis_instance.semantic_cache.name
}

output "effective_labels" {
  value = google_redis_instance.semantic_cache.labels
}
