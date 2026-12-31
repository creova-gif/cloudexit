terraform {
  required_version = ">= 1.7.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 5.0"
    }
  }
}

resource "google_compute_interconnect_attachment" "dedicated_ai_fabric" {
  name         = var.attachment_name
  project      = var.project_id
  region       = var.region
  router       = var.cloud_router_id
  interconnect = var.interconnect_id
  type         = "DEDICATED"
  bandwidth    = var.bandwidth
  mtu          = "8896"
  encryption   = "IPSEC"
  description  = "Dedicated IPsec jumbo-frame interconnect attachment for AI training/silo transport (${var.workload_id})"
}
