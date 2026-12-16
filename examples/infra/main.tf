# Synthetic demo stack — NOT real infrastructure
resource "aws_sqs_queue" "jobs" {
  name = "jobs"
}

resource "aws_lambda_function" "worker" {
  function_name = "worker"
  runtime       = "python3.12"
}

resource "aws_dynamodb_table" "sessions" {
  hash_key = "id"
}

resource "aws_eks_cluster" "main" {
  name = "prod"
}

resource "aws_elasticache_cluster" "cache" {
  engine = "redis"
}

resource "aws_instance" "bastion" {
  ami           = "ami-000000"
  instance_type = "t3.micro"
}
