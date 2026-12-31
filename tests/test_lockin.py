import textwrap

from cloudexit import lockin


SAMPLE_TF = textwrap.dedent(
    """\
    # comment line should not break the block regex
    resource "aws_sqs_queue" "jobs" {
      name = "jobs" # trailing comment
    }

    /* block comment
       resource "aws_dynamodb_table" "fake" { } */
    resource "aws_dynamodb_table" "sessions" {
      hash_key = "id"
    }

    resource "google_bigquery_dataset" "analytics" {
      dataset_id = "analytics"
    }

    resource "aws_instance" "web" {
      ami           = "ami-123"
      instance_type = "t3.micro"
      user_data     = <<-EOF
        echo "resource \\"aws_lambda_function\\" \\"fake\\" {}"
      EOF
    }

    resource "kubernetes_deployment" "api" {
      metadata { name = "api" }
    }

    data "aws_region" "current" {}
    """
)


def test_scan_source_finds_proprietary_resources():
    report = lockin.scan_source(SAMPLE_TF, "main.tf")
    types = {(f.resource_type, f.name) for f in report.findings}
    assert ("aws_sqs_queue", "jobs") in types
    assert ("aws_dynamodb_table", "sessions") in types
    assert ("google_bigquery_dataset", "analytics") in types
    assert ("aws_instance", "web") in types
    assert ("kubernetes_deployment", "api") in types
    # commented-out and data-block resources are not scanned
    assert not any(f.name == "fake" for f in report.findings)
    assert not any(f.resource_type == "aws_region" for f in report.findings)


def test_proprietary_flag_and_equivalents():
    report = lockin.scan_source(SAMPLE_TF, "main.tf")
    prop = {f.name: f for f in report.proprietary}
    assert set(prop) == {"jobs", "sessions", "analytics"}
    assert prop["jobs"].equivalent is not None
    assert "NATS" in prop["jobs"].equivalent.name or "RabbitMQ" in prop["jobs"].equivalent.name
    assert prop["analytics"].provider == "google"
    assert all(not f.proprietary for f in report.findings if f.name in {"web", "api"})


def test_evidence_line_numbers():
    report = lockin.scan_source(SAMPLE_TF, "main.tf")
    by_name = {f.name: f for f in report.findings}
    assert by_name["jobs"].line == 2
    assert by_name["jobs"].file == "main.tf"
    assert by_name["sessions"].line > by_name["jobs"].line


def test_scan_directory_and_markdown(tmp_path):
    (tmp_path / "main.tf").write_text(SAMPLE_TF)
    nested = tmp_path / "modules" / "vpc"
    nested.mkdir(parents=True)
    (nested / "net.tf").write_text(
        'resource "aws_nat_gateway" "nat" {\n  subnet_id = "x"\n}\n'
        'resource "aws_eks_cluster" "main" {\n  name = "prod"\n}\n'
    )
    report = lockin.scan_directory(tmp_path)
    assert len(report.findings) == 7
    assert len(report.proprietary) == 5
    md = lockin.to_markdown(report, source_label=str(tmp_path))
    assert "`modules/vpc/net.tf" in md or "net.tf" in md
    assert "aws_eks_cluster" in md
    assert "Proprietary: 5" in md
    # every proprietary finding appears in the table with evidence
    for f in report.proprietary:
        assert f"{f.file}:{f.line}" in md


def test_tf_json_files_disclosed_not_scanned(tmp_path):
    (tmp_path / "main.tf").write_text(SAMPLE_TF)
    # Terraform JSON syntax is a different grammar — disclosed, not silently
    # ignored and not wrongly parsed by the HCL regex.
    (tmp_path / "mod.tf.json").write_text(
        '{"resource": {"aws_sqs_queue": {"q": {}}}}'
    )
    report = lockin.scan_directory(tmp_path)
    assert len(report.findings) == 5  # only the .tf findings
    assert len(report.skipped) == 1
    assert "mod.tf.json" in report.skipped[0]
    assert "not scanned" in report.skipped[0]


def test_mapping_table_size():
    # TASKS.md asks for 40+ proprietary service mappings
    assert len(lockin.PROPRIETARY_MAP) >= 40
