terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.30.0"
    }
  }
}

resource "google_compute_security_policy" "ai_inference_waf" {
  name        = "${var.org_id}-${var.environment}-ai-waf-policy"
  project     = var.project_id
  description = "Cloud Armor WAF and Denial-of-Wallet rate-limiting policy for ${var.org_id} (${var.environment})"

  rule {
    action   = "throttle"
    priority = 1000
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"
      rate_limit_threshold {
        count        = var.rate_limit_requests_per_minute
        interval_sec = 60
      }
    }
    description = "Per-IP rate limit (${var.rate_limit_requests_per_minute} req/min) to prevent token wallet exhaustion"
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

output "security_policy_name" {
  value = google_compute_security_policy.ai_inference_waf.name
}

output "rate_limit_requests_per_minute" {
  value = var.rate_limit_requests_per_minute
}
