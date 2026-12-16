# basic proprietary mix
resource "aws_sqs_queue" "jobs" {
  name = "jobs"
}

resource "aws_lambda_function" "worker" {
  function_name = "worker"
}

resource "google_pubsub_topic" "events" {
  name = "events"
}

resource "azurerm_cosmosdb_account" "docs" {
  name = "docs"
}

resource "aws_instance" "web" {
  ami = "ami-123"
}

resource "google_alloydb_cluster" "pg" {
  cluster_id = "pg"
}

resource "google_cloud_run_v2_service" "api" {
  name = "api"
}

resource "google_compute_network" "vpc" {
  name = "vpc"
}
