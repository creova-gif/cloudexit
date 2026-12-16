# CloudExit dossier — sample section

Edition: oss-core | Inputs: `examples/infra`, `examples/billing/egress.csv`

---

# Lock-in audit — examples/infra

Resources scanned: 6 | Proprietary: 5 | Portable/other: 1

| # | Resource | Type | Open equivalent | Evidence |
|---|----------|------|-----------------|----------|
| 1 | `aws_sqs_queue.jobs` | queue | NATS JetStream / RabbitMQ | `main.tf:2` |
| 2 | `aws_lambda_function.worker` | serverless | Knative / OpenFaaS | `main.tf:6` |
| 3 | `aws_dynamodb_table.sessions` | kv-document | PostgreSQL / ScyllaDB | `main.tf:11` |
| 4 | `aws_eks_cluster.main` | orchestration | vanilla Kubernetes (k3s/Talos) | `main.tf:15` |
| 5 | `aws_elasticache_cluster.cache` | cache | Valkey / Redis / Dragonfly | `main.tf:19` |

Top lock-in services:

- `aws_sqs_queue` × 1
- `aws_lambda_function` × 1
- `aws_dynamodb_table` × 1
- `aws_eks_cluster` × 1
- `aws_elasticache_cluster` × 1

---

# Egress run-rate — examples/billing/egress.csv

Periods observed: 5 (2026-07..2026-11)

| Metric | Value | Evidence |
|--------|-------|----------|
| Monthly egress volume (mean) | 9,120 GB | examples/billing/egress.csv lines 2-6 (5 periods) |
| Monthly egress cost (mean) | $820.80 | examples/billing/egress.csv lines 2-6 (5 periods) |
| Annualized egress fees (today) | $9,849.60 | mean × 12 |
| Post-Data-Act annual egress cost | $0.00 | EU Data Act effective 2027-01-12 |
| Projected annual savings (post-Act) | $9,849.60 | egress line removed |

_Assumption: constant run-rate; no growth, reserved capacity, or commit-discount effects._
