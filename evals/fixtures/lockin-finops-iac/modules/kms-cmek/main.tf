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

resource "google_kms_key_ring" "ai_keyring" {
  name     = "${var.org_id}-${var.environment}-ai-keyring"
  project  = var.project_id
  location = var.location
}

resource "google_kms_crypto_key" "ai_cmek" {
  name            = "${var.org_id}-${var.environment}-ai-cmek"
  key_ring        = google_kms_key_ring.ai_keyring.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = "${var.rotation_period_days * 86400}s"
  labels          = local.effective_labels
}

output "crypto_key_id" {
  value = google_kms_crypto_key.ai_cmek.id
}

output "effective_labels" {
  value = google_kms_crypto_key.ai_cmek.labels
}
