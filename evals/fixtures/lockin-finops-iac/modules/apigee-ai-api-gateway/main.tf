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
    gateway_role = "apigee-ai-api-gateway"
  }
}

resource "google_compute_region_health_check" "ai_gateway_hc" {
  name                = "${var.org_id}-${var.environment}-ai-gw-hc"
  project             = var.project_id
  region              = var.region
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    port         = 8080
    request_path = "/healthz"
  }
}

resource "google_compute_region_backend_service" "ai_gateway_backend" {
  name                  = "${var.org_id}-${var.environment}-ai-gw-backend"
  project               = var.project_id
  region                = var.region
  protocol              = "HTTPS"
  load_balancing_scheme = "INTERNAL_MANAGED"
  timeout_sec           = var.backend_timeout_seconds
  health_checks         = [google_compute_region_health_check.ai_gateway_hc.id]
}

output "gateway_backend_name" {
  value       = google_compute_region_backend_service.ai_gateway_backend.name
  description = "Regional HTTPS AI API Gateway backend service name."
}

output "health_check_name" {
  value       = google_compute_region_health_check.ai_gateway_hc.name
  description = "Health check resource name polling /healthz."
}
