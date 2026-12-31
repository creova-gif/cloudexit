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
  effective_labels = {
    org_id      = var.org_id
    environment = var.environment
    cost_center = var.cost_center
    managed_by  = "terraform"
  }
}

resource "google_monitoring_alert_policy" "gpu_idle_zombie_alert" {
  project               = var.project_id
  display_name          = "${var.org_id}-${var.environment}-gpu-idle-zombie"
  combiner              = "OR"
  notification_channels = var.notification_channels
  user_labels           = local.effective_labels

  conditions {
    display_name = "GPU utilization below ${var.min_gpu_utilization_pct}% threshold"
    condition_threshold {
      filter          = "resource.type = \"gce_instance\" AND metric.type = \"agent.googleapis.com/gpu/utilization\""
      duration        = "1800s"
      comparison      = "COMPARISON_LT"
      threshold_value = var.min_gpu_utilization_pct
      aggregations {
        alignment_period   = "300s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }
}

resource "google_monitoring_alert_policy" "inference_latency_slo_alert" {
  project               = var.project_id
  display_name          = "${var.org_id}-${var.environment}-inference-p95-latency-slo"
  combiner              = "OR"
  notification_channels = var.notification_channels
  user_labels           = local.effective_labels

  conditions {
    display_name = "Inference p95 latency exceeds ${var.slo_p95_latency_ms} ms SLO"
    condition_threshold {
      filter          = "resource.type = \"cloud_run_revision\" AND metric.type = \"run.googleapis.com/request_latencies\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.slo_p95_latency_ms
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_PERCENTILE_95"
      }
    }
  }
}

output "gpu_zombie_alert_id" {
  value = google_monitoring_alert_policy.gpu_idle_zombie_alert.id
}

output "latency_slo_alert_id" {
  value = google_monitoring_alert_policy.inference_latency_slo_alert.id
}

output "effective_labels" {
  value = google_monitoring_alert_policy.gpu_idle_zombie_alert.user_labels
}
