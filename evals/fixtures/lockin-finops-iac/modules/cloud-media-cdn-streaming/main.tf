terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

locals {
  common_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    workload_id = var.workload_id
    managed_by  = "terraform-finops-iac"
  }
}

resource "google_network_services_edge_cache_origin" "media_origin" {
  name           = "${var.service_name}-origin"
  project        = var.project_id
  origin_address = var.origin_bucket_uri
  description    = "Media CDN origin for generative DiT video and full-duplex audio assets (${var.workload_id})"
  max_attempts   = 3
  protocol       = "HTTPS"
  labels         = local.common_labels
}

resource "google_network_services_edge_cache_service" "media_cdn" {
  name        = var.service_name
  project     = var.project_id
  description = "Low-latency Media CDN streaming service (${var.workload_id})"
  labels      = local.common_labels

  routing {
    host_rule {
      hosts        = [var.domain_host]
      path_matcher = "media-paths"
    }

    path_matcher {
      name = "media-paths"
      route_rule {
        priority = "1"
        origin   = google_network_services_edge_cache_origin.media_origin.name
        match_rule {
          prefix_match = "/"
        }
        route_action {
          cdn_policy {
            cache_mode  = "CACHE_ALL_STATIC"
            default_ttl = "${var.default_ttl_seconds}s"
          }
        }
      }
    }
  }
}
