terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_data_loss_prevention_inspect_template" "ai_pii_inspector" {
  parent       = "projects/${var.project_id}/locations/${var.region}"
  description  = "Cloud DLP PII/PHI inspection template for AI prompt and RAG corpus redaction (${var.workload_id})"
  display_name = var.template_display_name

  inspect_config {
    min_likelihood = var.min_likelihood
    include_quote  = false

    info_types {
      name = "EMAIL_ADDRESS"
    }
    info_types {
      name = "PHONE_NUMBER"
    }
    info_types {
      name = "CREDIT_CARD_NUMBER"
    }
    info_types {
      name = "US_SOCIAL_SECURITY_NUMBER"
    }
    info_types {
      name = "MEDICAL_RECORD_NUMBER"
    }
  }
}
