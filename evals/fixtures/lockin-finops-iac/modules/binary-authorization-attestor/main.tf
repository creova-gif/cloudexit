terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_binary_authorization_policy" "ai_cluster_binauthz" {
  project                       = var.project_id
  global_policy_evaluation_mode = "ENABLE"
  description                   = "SLSA Binary Authorization container attestation policy for GKE AI clusters (${var.workload_id})"

  default_admission_rule {
    evaluation_mode         = "REQUIRE_ATTESTATION"
    enforcement_mode        = "ENFORCED_BLOCK_AND_AUDIT_LOG"
    require_attestations_by = [var.attestor_id]
  }
}
