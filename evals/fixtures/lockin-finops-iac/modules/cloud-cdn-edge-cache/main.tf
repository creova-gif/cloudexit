terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_compute_backend_bucket" "edge_model_cdn" {
  name             = var.backend_bucket_name
  project          = var.project_id
  bucket_name      = var.gcs_bucket_name
  enable_cdn       = true
  compression_mode = "AUTOMATIC"
  description      = "Cloud CDN edge cache for quantized WebGPU/NPU SLM model weights (${var.workload_id})"

  cdn_policy {
    cache_mode                   = "CACHE_ALL_STATIC"
    default_ttl                  = var.default_ttl_seconds
    max_ttl                      = 86400
    client_ttl                   = var.default_ttl_seconds
    negative_caching             = true
    serve_while_stale            = 86400
    signed_url_cache_max_age_sec = 7200
  }
}
