// line comment with fake resource "aws_sqs_queue" "nope" { }
/* block comment
   resource "aws_dynamodb_table" "alsofake" { } */
# resource "aws_sns_topic" "commented" { }

resource "aws_db_instance" "main" {
  engine            = "postgres"
  # mid-block comment
  allocated_storage = 20
}

resource "aws_kinesis_stream" "events" {
  shard_count = 2
}

data "aws_caller_identity" "current" {}

resource "helm_release" "app" {
  chart = "app"
  values = [<<-EOT
    resource "aws_sqs_queue" "inside_heredoc" { }
  EOT
  ]
}
