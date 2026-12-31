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
    environment   = var.environment
    owner         = var.owner
    cost_center   = var.cost_center
    workload_id   = var.workload_id
    model_id      = var.model_id
    lease_ttl     = var.lease_ttl
    org_id        = var.org_id
    managed_by    = "terraform"
    security_tier = "confidential-computing-sev-snp"
  }
}

resource "google_compute_instance" "confidential_ai_vm" {
  name         = "${var.org_id}-${var.environment}-conf-ai"
  project      = var.project_id
  zone         = var.zone
  machine_type = var.machine_type
  labels       = local.common_labels

  confidential_instance_config {
    enable_confidential_compute = true
    confidential_instance_type  = var.confidential_instance_type
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  scheduling {
    on_host_maintenance = "TERMINATE"
  }

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/family/debian-12"
      size  = 100
      type  = "pd-ssd"
    }
  }

  network_interface {
    subnetwork = var.subnetwork_self_link
  }
}

output "confidential_instance_name" {
  value       = google_compute_instance.confidential_ai_vm.name
  description = "Confidential AI compute instance name."
}

output "confidential_type" {
  value       = var.confidential_instance_type
  description = "Hardware memory encryption technology (SEV or SEV_SNP)."
}
