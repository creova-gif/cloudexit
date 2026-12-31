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

resource "google_artifact_registry_repository" "container_repo" {
  project                = var.project_id
  location               = var.region
  repository_id          = "${var.org_id}-${var.environment}-containers"
  description            = "FinOps-governed container artifact repository for ${var.org_id} (${var.environment})"
  format                 = "DOCKER"
  labels                 = local.effective_labels
  cleanup_policy_dry_run = var.cleanup_policy_dry_run

  cleanup_policies {
    id     = "keep-recent-versions"
    action = "KEEP"
    most_recent_versions {
      keep_count = var.keep_recent_versions_count
    }
  }

  cleanup_policies {
    id     = "delete-untagged-older-than-30d"
    action = "DELETE"
    condition {
      tag_state  = "UNTAGGED"
      older_than = "2592000s"
    }
  }
}

output "repository_id" {
  value = google_artifact_registry_repository.container_repo.repository_id
}

output "effective_labels" {
  value = google_artifact_registry_repository.container_repo.labels
}
