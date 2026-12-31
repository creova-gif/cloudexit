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
  base_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
  ephemeral_labels = var.environment == "ephemeral" ? {
    finops_pr_number        = var.finops_pr_number
    finops_lease_expires_at = tostring(var.finops_lease_expires_at)
  } : {}
  effective_labels = merge(local.base_labels, local.ephemeral_labels)
}

resource "google_compute_instance" "ai_sandbox" {
  name         = "${var.org_id}-${var.environment}-ai-sandbox"
  project      = var.project_id
  zone         = var.zone
  machine_type = var.machine_type
  labels       = local.effective_labels

  boot_disk {
    initialize_params {
      image = var.boot_image
      size  = var.boot_disk_gb
      type  = "pd-ssd"
    }
  }

  network_interface {
    subnetwork = var.subnetwork
  }

  dynamic "guest_accelerator" {
    for_each = var.gpu_count > 0 && var.gpu_type != "" ? [1] : []
    content {
      type  = var.gpu_type
      count = var.gpu_count
    }
  }

  scheduling {
    provisioning_model          = var.provisioning_model
    preemptible                 = var.provisioning_model == "SPOT"
    automatic_restart           = var.provisioning_model == "STANDARD" && var.lease_ttl_seconds == 0
    on_host_maintenance         = "TERMINATE"
    instance_termination_action = var.lease_ttl_seconds > 0 || var.provisioning_model == "SPOT" ? "DELETE" : null

    dynamic "max_run_duration" {
      for_each = var.lease_ttl_seconds > 0 ? [1] : []
      content {
        seconds = var.lease_ttl_seconds
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.environment != "ephemeral" || (var.lease_ttl_seconds > 0 && var.finops_pr_number != "" && var.finops_lease_expires_at > 0)
      error_message = "Ephemeral environments must specify lease_ttl_seconds > 0, finops_pr_number, and finops_lease_expires_at."
    }
  }
}

output "instance_name" {
  value = google_compute_instance.ai_sandbox.name
}

output "effective_labels" {
  value = google_compute_instance.ai_sandbox.labels
}

output "max_run_duration_seconds" {
  value = var.lease_ttl_seconds
}
