"""Terraform/OpenTofu proprietary-dependency audit.

Scans `.tf` HCL text for `resource` and `data` blocks,
maps provider resource types to open equivalents, and emits findings with
file:line evidence pointers. Pure stdlib — a bounded block scanner, not a
full HCL parser; an hcl2 backend can replace `_iter_blocks` later without
changing the public API.
"""

from __future__ import annotations

import re
from pathlib import Path

from pydantic import BaseModel, ConfigDict, Field


class OpenEquivalent(BaseModel):
    model_config = ConfigDict(frozen=True)
    name: str
    kind: str  # e.g. "queue", "serverless", "object-store"
    note: str = ""


class DependencyFinding(BaseModel):
    model_config = ConfigDict(frozen=True)
    resource_type: str
    name: str
    provider: str  # aws | google | azurerm | kubernetes | other
    file: str
    line: int
    proprietary: bool
    equivalent: OpenEquivalent | None = None


class LockInReport(BaseModel):
    findings: list[DependencyFinding] = Field(default_factory=list)
    skipped: list[str] = Field(default_factory=list)

    @property
    def proprietary(self) -> list[DependencyFinding]:
        return [f for f in self.findings if f.proprietary]

    @property
    def portable(self) -> list[DependencyFinding]:
        return [f for f in self.findings if not f.proprietary]

    def top_services(self, n: int = 10) -> list[tuple[str, int]]:
        counts: dict[str, int] = {}
        for f in self.proprietary:
            counts[f.resource_type] = counts.get(f.resource_type, 0) + 1
        return sorted(counts.items(), key=lambda kv: -kv[1])[:n]

    def unclassified(self) -> list[DependencyFinding]:
        """Provider resources with no mapping verdict — the dossier's blind spots."""
        known_portable = ("kubernetes_", "helm_", "random_", "null_", "local_", "tls_", "time_")
        return [
            f
            for f in self.findings
            if not f.proprietary and not f.resource_type.startswith(known_portable)
        ]


# --- proprietary resource type -> open equivalent ---------------------------

def _eq(name: str, kind: str, note: str = "") -> OpenEquivalent:
    return OpenEquivalent(name=name, kind=kind, note=note)


PROPRIETARY_MAP: dict[str, OpenEquivalent] = {
    # AWS — compute / serverless
    "aws_lambda_function": _eq("Knative / OpenFaaS", "serverless"),
    "aws_lambda_layer_version": _eq("container image layers", "serverless"),
    "aws_ecs_service": _eq("Kubernetes Deployment / Nomad job", "orchestration"),
    "aws_ecs_task_definition": _eq("Kubernetes PodSpec", "orchestration"),
    "aws_eks_cluster": _eq("vanilla Kubernetes (k3s/Talos)", "orchestration"),
    "aws_fargate_profile": _eq("KEDA / cluster autoscaler on K8s", "orchestration"),
    "aws_apprunner_service": _eq("Knative Service", "serverless"),
    "aws_batch_job_definition": _eq("Kubernetes Job / Argo Workflows", "batch"),
    # AWS — messaging / integration
    "aws_sqs_queue": _eq("NATS JetStream / RabbitMQ", "queue"),
    "aws_sns_topic": _eq("NATS / Kafka topic", "pubsub"),
    "aws_sfn_state_machine": _eq("Temporal workflow", "workflow"),
    "aws_mq_broker": _eq("RabbitMQ / EMQX", "queue"),
    "aws_kinesis_stream": _eq("Kafka / Redpanda", "stream"),
    "aws_kinesis_firehose_delivery_stream": _eq("Kafka Connect / Vector", "stream"),
    "aws_api_gateway_rest_api": _eq("Kong / Traefik / NGINX ingress", "api-gateway"),
    "aws_apigatewayv2_api": _eq("Kong / Traefik / NGINX ingress", "api-gateway"),
    "aws_appsync_graphql_api": _eq("GraphQL service (Hasura/Apollo)", "api-gateway"),
    "aws_eventbridge_rule": _eq("NATS JetStream / Argo Events", "eventing"),
    # AWS — data / storage
    "aws_dynamodb_table": _eq("PostgreSQL / ScyllaDB", "kv-document", "wide-column key-value"),
    "aws_s3_bucket": _eq("MinIO / Ceph RGW / GCS", "object-store"),
    "aws_rds_cluster": _eq("PostgreSQL (CloudNativePG on K8s)", "relational-db"),
    "aws_db_instance": _eq("PostgreSQL/MySQL (self-hosted)", "relational-db"),
    "aws_elasticache_cluster": _eq("Valkey / Redis / Dragonfly", "cache"),
    "aws_memorydb_cluster": _eq("Valkey / Dragonfly", "cache"),
    "aws_docdb_cluster": _eq("FerretDB on PostgreSQL", "document-db"),
    "aws_neptune_cluster": _eq("Apache AGE on Postgres / Memgraph", "graph-db"),
    "aws_redshift_cluster": _eq("ClickHouse / DuckDB / Postgres", "warehouse"),
    "aws_elasticsearch_domain": _eq("OpenSearch / Elasticsearch OSS", "search"),
    "aws_opensearch_domain": _eq("OpenSearch / Elasticsearch OSS", "search"),
    "aws_athena_workgroup": _eq("Trino / DuckDB", "query-engine"),
    "aws_glue_job": _eq("Airbyte + dbt / Spark on K8s", "etl"),
    "aws_glue_catalog_database": _eq("Hive metastore / Unity Catalog", "etl"),
    "aws_efs_file_system": _eq("CephFS / NFS (Longhorn, Rook)", "filesystem"),
    # AWS — platform / security / observability
    "aws_secretsmanager_secret": _eq("HashiCorp Vault / SOPS", "secrets"),
    "aws_kms_key": _eq("Vault Transit / built-in envelope", "kms", "often portable config-only"),
    "aws_cloudwatch_log_group": _eq("Loki / Grafana stack", "observability"),
    "aws_cloudwatch_metric_alarm": _eq("Prometheus alertmanager", "observability"),
    "aws_route53_zone": _eq("CoreDNS / external-dns / BIND", "dns"),
    "aws_cloudfront_distribution": _eq("Cloudflare CDN / Varnish+NGINX", "cdn"),
    "aws_cognito_user_pool": _eq("Keycloak / Authentik", "identity"),
    "aws_ecr_repository": _eq("Harbor / Zot registry", "registry"),
    "aws_sagemaker_model": _eq("Kubeflow / MLflow", "ml-platform"),
    "aws_codepipeline": _eq("Argo CD / Tekton", "ci-cd"),
    "aws_codebuild_project": _eq("Tekton / GitHub Actions runner", "ci-cd"),
    "aws_lb": _eq("Traefik / HAProxy / MetalLB", "load-balancer"),
    "aws_alb": _eq("Traefik / HAProxy / MetalLB", "load-balancer"),
    "aws_ssm_parameter": _eq("Vault KV / Consul KV / SOPS", "config-store"),
    "aws_nat_gateway": _eq("Cilium/K8s egress gateway", "networking", "cost-heavy; model data-processing fees"),
    "aws_iam_role": _eq("SPIFFE/SPIRE / K8s RBAC", "iam", "partial — cloud IAM stays at boundary"),
    # GCP
    "google_bigquery_dataset": _eq("ClickHouse / DuckDB", "warehouse"),
    "google_bigquery_table": _eq("ClickHouse / DuckDB", "warehouse"),
    "google_pubsub_topic": _eq("NATS JetStream / Kafka", "pubsub"),
    "google_pubsub_subscription": _eq("NATS JetStream / Kafka consumer", "pubsub"),
    "google_cloudfunctions_function": _eq("Knative / OpenFaaS", "serverless"),
    "google_cloudfunctions2_function": _eq("Knative / OpenFaaS", "serverless"),
    "google_cloud_run_service": _eq("Knative Service", "serverless"),
    "google_container_cluster": _eq("vanilla Kubernetes (k3s/Talos)", "orchestration"),
    "google_storage_bucket": _eq("MinIO / Ceph RGW / S3", "object-store"),
    "google_sql_database_instance": _eq("PostgreSQL (CloudNativePG on K8s)", "relational-db"),
    "google_memorystore_instance": _eq("Valkey / Redis / Dragonfly", "cache"),
    "google_redis_instance": _eq("Valkey / Redis / Dragonfly", "cache"),
    "google_spanner_instance": _eq("CockroachDB / YugabyteDB", "distributed-sql"),
    "google_firestore_database": _eq("FerretDB on PostgreSQL", "document-db"),
    "google_datastore_index": _eq("PostgreSQL indexes", "document-db"),
    "google_secret_manager_secret": _eq("HashiCorp Vault / SOPS", "secrets"),
    "google_cloud_tasks_queue": _eq("Temporal / Celery", "task-queue"),
    "google_composer_environment": _eq("Airflow / Prefect (self-hosted)", "workflow"),
    "google_dataproc_cluster": _eq("Spark on Kubernetes", "batch"),
    "google_vertex_ai_endpoint": _eq("Kubeflow / KServe", "ml-platform"),
    "google_monitoring_alert_policy": _eq("Prometheus alertmanager", "observability"),
    "google_cloud_scheduler_job": _eq("Kubernetes CronJob / Temporal schedule", "scheduler"),
    "google_alloydb_cluster": _eq("PostgreSQL (CloudNativePG on K8s)", "relational-db"),
    "google_alloydb_instance": _eq("PostgreSQL (CloudNativePG on K8s)", "relational-db"),
    "google_bigtable_instance": _eq("ScyllaDB / Apache HBase", "wide-column"),
    "google_bigtable_table": _eq("ScyllaDB / Apache HBase", "wide-column"),
    "google_spanner_database": _eq("CockroachDB / YugabyteDB", "distributed-sql"),
    "google_filestore_instance": _eq("CephFS / NFS (Rook)", "filesystem"),
    "google_artifact_registry_repository": _eq("Harbor / Zot registry", "registry"),
    "google_cloud_run_v2_service": _eq("Knative Service", "serverless"),
    "google_cloudbuild_trigger": _eq("Tekton / GitHub Actions", "ci-cd"),
    "google_dns_managed_zone": _eq("CoreDNS / external-dns / BIND", "dns"),
    "google_healthcare_dataset": _eq("self-hosted FHIR (HAPI) / MinIO", "healthcare", "regulated domain — check residency rules"),
    "google_healthcare_fhir_store": _eq("HAPI FHIR server", "healthcare"),
    "google_healthcare_dicom_store": _eq("Orthanc DICOM server", "healthcare"),
    "google_vertex_ai_feature_online_store": _eq("Feast feature store", "ml-platform"),
    "google_data_loss_prevention_inspect_template": _eq("Presidio (PII detection)", "dlp"),
    "google_privateca_ca_pool": _eq("step-ca / cfssl / Vault PKI", "pki"),
    "google_privateca_certificate_authority": _eq("step-ca / cfssl / Vault PKI", "pki"),
    "google_cloud_ids_endpoint": _eq("Suricata / Zeek NIDS", "security"),
    "google_network_services_edge_cache_origin": _eq("Varnish / NGINX cache", "cdn"),
    "google_network_services_edge_cache_service": _eq("Varnish / NGINX cache", "cdn"),
    "google_logging_project_sink": _eq("Vector / Fluent Bit sink", "observability"),
    "google_binary_authorization_policy": _eq("Sigstore + Kyverno admission", "policy"),
    "google_access_context_manager_service_perimeter": _eq("WireGuard/mTLS + network policy", "perimeter", "partial — replatform, not lift-and-shift"),
    "google_network_connectivity_hub": _eq("Tailscale/WireGuard mesh / Transit Gateway equivalent", "networking", "partial — topology redesign needed"),
    "google_network_connectivity_spoke": _eq("WireGuard peer / VPN attachment", "networking", "partial"),
    "google_gke_hub_membership": _eq("Fleet manager (Karmada/Rancher Fleet)", "orchestration"),
    "google_kms_crypto_key": _eq("Vault Transit / envelope encryption", "kms", "often portable config-only"),
    "google_kms_key_ring": _eq("Vault namespace", "kms", "config-only"),
    "google_service_account": _eq("SPIFFE/SPIRE / K8s ServiceAccount", "iam", "partial — cloud IAM stays at boundary"),
    "google_iam_workload_identity_pool": _eq("SPIFFE/SPIRE federation", "iam", "partial — boundary identity"),
    "google_iam_workload_identity_pool_provider": _eq("SPIFFE/SPIRE federation", "iam", "partial — boundary identity"),
    "google_container_node_pool": _eq("K8s node group (karpenter/cluster-api)", "orchestration"),
    "google_compute_interconnect_attachment": _eq("datacenter cross-connect / VPN", "networking", "partial — physical circuit, cannot be lifted"),
    "google_compute_security_policy": _eq("Cloudflare WAF / ModSecurity", "security"),
    # Azure
    "azurerm_function_app": _eq("Knative / OpenFaaS", "serverless"),
    "azurerm_linux_function_app": _eq("Knative / OpenFaaS", "serverless"),
    "azurerm_servicebus_namespace": _eq("NATS JetStream / RabbitMQ", "queue"),
    "azurerm_servicebus_queue": _eq("NATS JetStream / RabbitMQ", "queue"),
    "azurerm_cosmosdb_account": _eq("FerretDB on PostgreSQL", "document-db"),
    "azurerm_storage_account": _eq("MinIO / Ceph RGW / S3", "object-store"),
    "azurerm_kubernetes_cluster": _eq("vanilla Kubernetes (k3s/Talos)", "orchestration"),
    "azurerm_mssql_server": _eq("SQL Server on K8s / PostgreSQL", "relational-db"),
    "azurerm_postgresql_server": _eq("PostgreSQL (CloudNativePG on K8s)", "relational-db"),
    "azurerm_key_vault": _eq("HashiCorp Vault / SOPS", "secrets"),
    "azurerm_eventhub_namespace": _eq("Kafka / Redpanda", "stream"),
    "azurerm_container_app": _eq("Knative Service", "serverless"),
    "azurerm_logic_app_workflow": _eq("Temporal / n8n", "workflow"),
    "azurerm_application_insights": _eq("OpenTelemetry + Grafana", "observability"),
    "azurerm_container_registry": _eq("Harbor / Zot registry", "registry"),
}

_PROVIDER_PREFIXES = ("aws_", "google_", "azurerm_", "kubernetes_", "helm_", "random_", "null_", "local_")


def _provider_of(resource_type: str) -> str:
    for p in ("aws_", "google_", "azurerm_", "kubernetes_"):
        if resource_type.startswith(p):
            return p.rstrip("_")
    return "other"


_BLOCK_RE = re.compile(
    r'^\s*(resource|data)\s+"([A-Za-z0-9_]+)"\s+"([^"]+)"\s*\{'
)
_LINE_COMMENT_RE = re.compile(r"(#|//)")
_BLOCK_COMMENT_START = re.compile(r"/\*")
_BLOCK_COMMENT_END = re.compile(r"\*/")


def _iter_blocks(lines: list[str]):
    """Yield (kind, resource_type, name, 1-based line_no) for resource/data blocks.

    Handles '#', '//', and /* */ comments and heredocs well enough for a
    dependency inventory; deliberately not a full HCL parser.
    """
    in_block_comment = False
    heredoc_terminator: str | None = None
    for i, raw in enumerate(lines, start=1):
        line = raw
        if heredoc_terminator is not None:
            if line.strip() == heredoc_terminator:
                heredoc_terminator = None
            continue
        out, j = [], 0
        while j < len(line):
            if in_block_comment:
                if _BLOCK_COMMENT_END.match(line, j):
                    in_block_comment = False
                    j += 2
                    continue
                j += 1
                continue
            if _BLOCK_COMMENT_START.match(line, j):
                in_block_comment = True
                j += 2
                continue
            if line.startswith("#", j) or line.startswith("//", j):
                break
            out.append(line[j])
            j += 1
        cleaned = "".join(out)
        m = re.search(r"<<-?\s*([A-Za-z_][A-Za-z0-9_]*)", cleaned)
        if m:
            heredoc_terminator = m.group(1)
        b = _BLOCK_RE.match(cleaned)
        if b:
            yield b.group(1), b.group(2), b.group(3), i


def scan_source(text: str, filename: str = "<inline>") -> LockInReport:
    report = LockInReport()
    for kind, rtype, name, line_no in _iter_blocks(text.splitlines()):
        if kind != "resource":
            continue
        eq = PROPRIETARY_MAP.get(rtype)
        report.findings.append(
            DependencyFinding(
                resource_type=rtype,
                name=name,
                provider=_provider_of(rtype),
                file=filename,
                line=line_no,
                proprietary=eq is not None,
                equivalent=eq,
            )
        )
    return report


def scan_directory(path: str | Path) -> LockInReport:
    root = Path(path)
    if not root.is_dir():
        raise FileNotFoundError(f"not a directory or does not exist: {root}")
    report = LockInReport()
    # Terraform JSON syntax (`.tf.json`) uses a different grammar this
    # scanner does not parse — disclose those files as blind spots rather
    # than silently ignoring them.
    for tf in sorted(root.rglob("*.tf.json")):
        if tf.is_file():
            rel = str(tf.relative_to(root)) if tf.is_relative_to(root) else str(tf)
            report.skipped.append(f"{rel} (terraform JSON syntax — not scanned)")
    for tf in sorted(root.rglob("*.tf")):
        if not tf.is_file():
            continue
        try:
            text = tf.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            # Never understate the audit: unreadable files are disclosed
            # as blind spots in the rendered report.
            rel = str(tf.relative_to(root)) if tf.is_relative_to(root) else str(tf)
            report.skipped.append(rel)
            continue
        rel = str(tf.relative_to(root)) if tf.is_relative_to(root) else str(tf)
        report.findings.extend(scan_source(text, rel).findings)
    return report


def to_markdown(report: LockInReport, source_label: str) -> str:
    """Render the dependency table for the dossier sample."""
    rows = [
        f"# Lock-in audit — {source_label}",
        "",
        f"Resources scanned: {len(report.findings)} | "
        f"Proprietary: {len(report.proprietary)} | "
        f"Portable/other: {len(report.portable)}",
        "",
        "| # | Resource | Type | Open equivalent | Evidence |",
        "|---|----------|------|-----------------|----------|",
    ]
    for i, f in enumerate(report.proprietary, start=1):
        eq = f.equivalent.name if f.equivalent else "—"
        kind = f.equivalent.kind if f.equivalent else ""
        rows.append(
            f"| {i} | `{f.resource_type}.{f.name}` | {kind} | {eq} | `{f.file}:{f.line}` |"
        )
    if not report.proprietary:
        rows.append("| — | — | — | no proprietary dependencies found | — |")
    top = report.top_services()
    if top:
        rows += ["", "Top lock-in services:", ""]
        rows += [f"- `{t}` × {c}" for t, c in top]
    blind = report.unclassified()
    if blind:
        counts: dict[str, int] = {}
        for f in blind:
            counts[f.resource_type] = counts.get(f.resource_type, 0) + 1
        rows += [
            "",
            f"Unclassified provider resources ({sum(counts.values())} — not judged either way; review before presenting):",
            "",
        ]
        rows += [f"- `{t}` × {c}" for t, c in sorted(counts.items(), key=lambda kv: -kv[1])]
    if report.skipped:
        rows += [
            "",
            f"Skipped unreadable files ({len(report.skipped)} — audit may be incomplete):",
            "",
        ]
        rows += [f"- `{s}`" for s in report.skipped]
    return "\n".join(rows) + "\n"
