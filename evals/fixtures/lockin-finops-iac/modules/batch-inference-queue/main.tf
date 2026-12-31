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

resource "google_pubsub_topic" "batch_dlq" {
  name    = "${var.org_id}-${var.environment}-ai-batch-dlq"
  project = var.project_id
  labels  = local.effective_labels
}

resource "google_pubsub_topic" "batch_requests" {
  name                       = "${var.org_id}-${var.environment}-ai-batch-requests"
  project                    = var.project_id
  message_retention_duration = "86400s"
  labels                     = local.effective_labels
}

resource "google_pubsub_subscription" "batch_worker_sub" {
  name                 = "${var.org_id}-${var.environment}-ai-batch-worker-sub"
  project              = var.project_id
  topic                = google_pubsub_topic.batch_requests.id
  ack_deadline_seconds = var.ack_deadline_seconds
  labels               = local.effective_labels

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.batch_dlq.id
    max_delivery_attempts = var.max_delivery_attempts
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }
}

output "batch_topic_id" {
  value = google_pubsub_topic.batch_requests.id
}

output "dlq_topic_id" {
  value = google_pubsub_topic.batch_dlq.id
}

output "subscription_id" {
  value = google_pubsub_subscription.batch_worker_sub.id
}
