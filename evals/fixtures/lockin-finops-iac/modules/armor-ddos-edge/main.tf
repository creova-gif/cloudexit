terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

resource "google_compute_security_policy" "edge_ddos_policy" {
  name        = "${var.org_id}-${var.environment}-edge-ddos"
  project     = var.project_id
  description = "Cloud Armor Layer-7 Adaptive Protection and Geo/ASN edge throttling policy"

  adaptive_protection_config {
    layer_7_ddos_defense_config {
      enable          = var.enable_adaptive_protection
      rule_visibility = "STANDARD"
    }
  }

  rule {
    action   = "deny(403)"
    priority = 1000
    match {
      expr {
        expression = "origin.region_code in [${join(",", formatlist("'%s'", var.blocked_region_codes))}]"
      }
    }
    description = "Block traffic from restricted sovereign regions"
  }

  rule {
    action   = "allow"
    priority = 2147483647
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Default allow rule"
  }
}

output "edge_security_policy_name" {
  value       = google_compute_security_policy.edge_ddos_policy.name
  description = "Cloud Armor edge DDoS and adaptive protection security policy name."
}
