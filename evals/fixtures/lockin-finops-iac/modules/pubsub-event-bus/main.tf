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

resource "google_pubsub_topic" "dlq" {
  name                       = "${var.topic_name}-dlq"
  project                    = var.project_id
  kms_key_name               = var.kms_key_name
  message_retention_duration = "604800s"
  labels                     = local.common_labels
}

resource "google_pubsub_topic" "event_bus" {
  name                       = var.topic_name
  project                    = var.project_id
  kms_key_name               = var.kms_key_name
  message_retention_duration = "${var.retention_hours * 3600}s"
  labels                     = local.common_labels
}

resource "google_pubsub_subscription" "worker_sub" {
  name                       = "${var.topic_name}-worker-sub"
  project                    = var.project_id
  topic                      = google_pubsub_topic.event_bus.id
  ack_deadline_seconds       = var.ack_deadline_seconds
  message_retention_duration = "${var.retention_hours * 3600}s"
  retain_acked_messages      = false
  enable_message_ordering    = true
  labels                     = local.common_labels

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dlq.id
    max_delivery_attempts = var.max_delivery_attempts
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }
}
