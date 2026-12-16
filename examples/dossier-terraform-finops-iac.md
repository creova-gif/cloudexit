# CloudExit dossier — sample section

Edition: oss-core | Inputs: `../terraform-finops-iac`, `examples/billing/egress.csv`

---

# Lock-in audit — ../terraform-finops-iac

Resources scanned: 72 | Proprietary: 59 | Portable/other: 13

| # | Resource | Type | Open equivalent | Evidence |
|---|----------|------|-----------------|----------|
| 1 | `google_alloydb_cluster.vector_cluster` | relational-db | PostgreSQL (CloudNativePG on K8s) | `modules/alloydb-vector-store/main.tf:20` |
| 2 | `google_alloydb_instance.primary` | relational-db | PostgreSQL (CloudNativePG on K8s) | `modules/alloydb-vector-store/main.tf:32` |
| 3 | `google_compute_security_policy.edge_ddos_policy` | security | Cloudflare WAF / ModSecurity | `modules/armor-ddos-edge/main.tf:11` |
| 4 | `google_artifact_registry_repository.container_repo` | registry | Harbor / Zot registry | `modules/artifact-registry/main.tf:25` |
| 5 | `google_pubsub_topic.batch_dlq` | pubsub | NATS JetStream / Kafka | `modules/batch-inference-queue/main.tf:20` |
| 6 | `google_pubsub_topic.batch_requests` | pubsub | NATS JetStream / Kafka | `modules/batch-inference-queue/main.tf:26` |
| 7 | `google_pubsub_subscription.batch_worker_sub` | pubsub | NATS JetStream / Kafka consumer | `modules/batch-inference-queue/main.tf:33` |
| 8 | `google_bigquery_dataset.finops_ledger` | warehouse | ClickHouse / DuckDB | `modules/bigquery-finops-export/main.tf:21` |
| 9 | `google_bigquery_table.receipt_events` | warehouse | ClickHouse / DuckDB | `modules/bigquery-finops-export/main.tf:29` |
| 10 | `google_bigtable_instance.feature_store` | wide-column | ScyllaDB / Apache HBase | `modules/bigtable-feature-store/main.tf:21` |
| 11 | `google_bigtable_table.feature_vectors` | wide-column | ScyllaDB / Apache HBase | `modules/bigtable-feature-store/main.tf:42` |
| 12 | `google_binary_authorization_policy.ai_cluster_binauthz` | policy | Sigstore + Kyverno admission | `modules/binary-authorization-attestor/main.tf:11` |
| 13 | `google_pubsub_topic.budget_alerts` | pubsub | NATS JetStream / Kafka | `modules/budget-alerts/main.tf:11` |
| 14 | `google_privateca_ca_pool.ai_mtls_pool` | pki | step-ca / cfssl / Vault PKI | `modules/certificate-authority-mtls/main.tf:21` |
| 15 | `google_logging_project_sink.secops_chronicle_sink` | observability | Vector / Fluent Bit sink | `modules/chronicle-secops-export/main.tf:11` |
| 16 | `google_compute_security_policy.ai_inference_waf` | security | Cloudflare WAF / ModSecurity | `modules/cloud-armor-waf/main.tf:11` |
| 17 | `google_cloudbuild_trigger.slsa_ai_container_build` | ci-cd | Tekton / GitHub Actions | `modules/cloud-build-slsa-pipeline/main.tf:11` |
| 18 | `google_data_loss_prevention_inspect_template.ai_pii_inspector` | dlp | Presidio (PII detection) | `modules/cloud-dlp-pii-scanner/main.tf:11` |
| 19 | `google_dns_managed_zone.fleet_private_zone` | dns | CoreDNS / external-dns / BIND | `modules/cloud-dns-traffic-director/main.tf:25` |
| 20 | `google_cloud_ids_endpoint.ai_vpc_ids` | security | Suricata / Zeek NIDS | `modules/cloud-ids-network-threat/main.tf:11` |
| 21 | `google_compute_interconnect_attachment.dedicated_ai_fabric` | networking | datacenter cross-connect / VPN | `modules/cloud-interconnect-dedicated/main.tf:11` |
| 22 | `google_network_services_edge_cache_origin.media_origin` | cdn | Varnish / NGINX cache | `modules/cloud-media-cdn-streaming/main.tf:21` |
| 23 | `google_network_services_edge_cache_service.media_cdn` | cdn | Varnish / NGINX cache | `modules/cloud-media-cdn-streaming/main.tf:31` |
| 24 | `google_cloud_run_v2_service.ai_inference` | serverless | Knative Service | `modules/cloud-run-inference/main.tf:25` |
| 25 | `google_cloud_tasks_queue.ai_rate_queue` | task-queue | Temporal / Celery | `modules/cloud-tasks-rate-queue/main.tf:11` |
| 26 | `google_dataproc_cluster.curation_cluster` | batch | Spark on Kubernetes | `modules/dataproc-data-curation/main.tf:25` |
| 27 | `google_filestore_instance.model_cache` | filesystem | CephFS / NFS (Rook) | `modules/filestore-model-cache/main.tf:25` |
| 28 | `google_storage_bucket.model_weights` | object-store | MinIO / Ceph RGW / S3 | `modules/gcs-model-weights-bucket/main.tf:25` |
| 29 | `google_iam_workload_identity_pool.github` | iam | SPIFFE/SPIRE federation | `modules/github-oidc/main.tf:11` |
| 30 | `google_iam_workload_identity_pool_provider.github` | iam | SPIFFE/SPIRE federation | `modules/github-oidc/main.tf:18` |
| 31 | `google_service_account.ci_runner` | iam | SPIFFE/SPIRE / K8s ServiceAccount | `modules/github-oidc/main.tf:35` |
| 32 | `google_cloud_run_v2_service.admission_webhook` | serverless | Knative Service | `modules/gke-admission-webhook/main.tf:25` |
| 33 | `google_container_node_pool.gpu_pool` | orchestration | K8s node group (karpenter/cluster-api) | `modules/gke-gpu-pool/main.tf:25` |
| 34 | `google_healthcare_dataset.clinical_ai_dataset` | healthcare | self-hosted FHIR (HAPI) / MinIO | `modules/healthcare-fhir-dicom-store/main.tf:21` |
| 35 | `google_healthcare_fhir_store.fhir_r4_store` | healthcare | HAPI FHIR server | `modules/healthcare-fhir-dicom-store/main.tf:28` |
| 36 | `google_healthcare_dicom_store.dicom_imaging_store` | healthcare | Orthanc DICOM server | `modules/healthcare-fhir-dicom-store/main.tf:39` |
| 37 | `google_kms_key_ring.ai_keyring` | kms | Vault namespace | `modules/kms-cmek/main.tf:20` |
| 38 | `google_kms_crypto_key.ai_cmek` | kms | Vault Transit / envelope encryption | `modules/kms-cmek/main.tf:26` |
| 39 | `google_cloud_run_v2_service.litellm_gateway` | serverless | Knative Service | `modules/litellm-ai-gateway/main.tf:25` |
| 40 | `google_cloud_run_v2_service.model_armor_proxy` | serverless | Knative Service | `modules/model-armor-guardrails/main.tf:25` |
| 41 | `google_network_connectivity_hub.ai_backbone_hub` | networking | Tailscale/WireGuard mesh / Transit Gateway equivalent | `modules/network-connectivity-hub/main.tf:21` |
| 42 | `google_network_connectivity_spoke.ai_vpc_spoke` | networking | WireGuard peer / VPN attachment | `modules/network-connectivity-hub/main.tf:28` |
| 43 | `google_pubsub_topic.dlq` | pubsub | NATS JetStream / Kafka | `modules/pubsub-event-bus/main.tf:21` |
| 44 | `google_pubsub_topic.event_bus` | pubsub | NATS JetStream / Kafka | `modules/pubsub-event-bus/main.tf:29` |
| 45 | `google_pubsub_subscription.worker_sub` | pubsub | NATS JetStream / Kafka consumer | `modules/pubsub-event-bus/main.tf:37` |
| 46 | `google_container_node_pool.ray_head_pool` | orchestration | K8s node group (karpenter/cluster-api) | `modules/ray-kuberay-cluster/main.tf:25` |
| 47 | `google_container_node_pool.ray_gpu_workers` | orchestration | K8s node group (karpenter/cluster-api) | `modules/ray-kuberay-cluster/main.tf:44` |
| 48 | `google_redis_instance.semantic_cache` | cache | Valkey / Redis / Dragonfly | `modules/redis-semantic-cache/main.tf:20` |
| 49 | `google_secret_manager_secret.tenant_secret` | secrets | HashiCorp Vault / SOPS | `modules/secret-manager/main.tf:11` |
| 50 | `google_monitoring_alert_policy.gpu_idle_zombie_alert` | observability | Prometheus alertmanager | `modules/slo-monitoring/main.tf:20` |
| 51 | `google_monitoring_alert_policy.inference_latency_slo_alert` | observability | Prometheus alertmanager | `modules/slo-monitoring/main.tf:42` |
| 52 | `google_spanner_instance.audit_ledger_instance` | distributed-sql | CockroachDB / YugabyteDB | `modules/spanner-audit-ledger/main.tf:25` |
| 53 | `google_spanner_database.audit_ledger_db` | distributed-sql | CockroachDB / YugabyteDB | `modules/spanner-audit-ledger/main.tf:35` |
| 54 | `google_storage_bucket.tfstate` | object-store | MinIO / Ceph RGW / S3 | `modules/state-backend/main.tf:11` |
| 55 | `google_container_node_pool.tpu_slice_pool` | orchestration | K8s node group (karpenter/cluster-api) | `modules/tpu-multislice-cluster/main.tf:25` |
| 56 | `google_vertex_ai_endpoint.ai_endpoint` | ml-platform | Kubeflow / KServe | `modules/vertex-ai-endpoint/main.tf:25` |
| 57 | `google_vertex_ai_feature_online_store.online_store` | ml-platform | Feast feature store | `modules/vertex-feature-online-store/main.tf:21` |
| 58 | `google_access_context_manager_service_perimeter.ai_sovereign_perimeter` | perimeter | WireGuard/mTLS + network policy | `modules/vpc-service-controls-perimeter/main.tf:11` |
| 59 | `google_gke_hub_membership.ai_fleet_membership` | orchestration | Fleet manager (Karmada/Rancher Fleet) | `modules/workload-identity-fleet-mesh/main.tf:21` |

Top lock-in services:

- `google_pubsub_topic` × 5
- `google_cloud_run_v2_service` × 4
- `google_container_node_pool` × 4
- `google_compute_security_policy` × 2
- `google_pubsub_subscription` × 2
- `google_storage_bucket` × 2
- `google_monitoring_alert_policy` × 2
- `google_alloydb_cluster` × 1
- `google_alloydb_instance` × 1
- `google_artifact_registry_repository` × 1

Unclassified provider resources (13 — not judged either way; review before presenting):

- `google_compute_instance` × 2
- `google_compute_region_health_check` × 1
- `google_compute_region_backend_service` × 1
- `google_compute_instance_template` × 1
- `google_compute_backend_bucket` × 1
- `google_compute_disk` × 1
- `google_compute_address` × 1
- `google_compute_forwarding_rule` × 1
- `google_compute_network` × 1
- `google_compute_subnetwork` × 1
- `google_compute_router` × 1
- `google_compute_router_nat` × 1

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
