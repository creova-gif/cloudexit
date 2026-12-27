import json
from pathlib import Path

from cloudexit import cli, dossier

REPO = Path(__file__).resolve().parents[1]


TF = 'resource "aws_sqs_queue" "jobs" {\n  name = "jobs"\n}\n'

CSV = "period,egress_gb,egress_cost_usd\n2026-10,100,9.0\n2026-11,120,10.8\n"


def test_build_with_both_inputs(tmp_path):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    csv = tmp_path / "billing.csv"
    csv.write_text(CSV)

    md = dossier.build(tfdir, csv)
    assert "Lock-in audit" in md
    assert "Egress run-rate" in md
    assert "aws_sqs_queue" in md
    assert "oss-core" in md  # ee absent or unlicensed → graceful fallback
    assert "main.tf:1" in md  # evidence pointer present


def test_build_without_billing(tmp_path):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    md = dossier.build(tfdir, None)
    assert "Lock-in audit" in md
    assert "Egress run-rate" not in md


def test_oss_core_runs_without_ee_package(monkeypatch):
    # dossier must not require ee/; the guarded fallback returns False
    assert dossier.is_enterprise_enabled() is False


def test_cli_dossier_stdout(tmp_path, capsys):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    rc = cli.main(["dossier", str(tfdir)])
    assert rc == 0
    out = capsys.readouterr().out
    assert "CloudExit dossier" in out


def test_cli_dossier_json(tmp_path, capsys):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    csv = tmp_path / "billing.csv"
    csv.write_text(CSV)
    rc = cli.main(["dossier", str(tfdir), "--csv", str(csv), "--json"])
    assert rc == 0
    d = json.loads(capsys.readouterr().out)
    assert d["scan"]["resources_total"] == 1
    assert d["scan"]["proprietary_count"] == 1
    group = d["scan"]["proprietary_groups"][0]
    assert group["resource_type"] == "aws_sqs_queue"
    assert group["evidence"] == "main.tf:1"
    assert d["egress"]["months_observed"] == 2
    assert "lines 2-3" in d["egress"]["evidence"]


def test_build_dict_without_billing(tmp_path):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    d = dossier.build_dict(tfdir, None)
    assert d["egress"] is None
    assert d["scan"]["proprietary_count"] == 1


def test_cli_audit_and_egress(tmp_path, capsys):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    csv = tmp_path / "billing.csv"
    csv.write_text(CSV)
    assert cli.main(["audit", str(tfdir)]) == 0
    assert "aws_sqs_queue" in capsys.readouterr().out
    assert cli.main(["egress", str(csv)]) == 0
    assert "Egress run-rate" in capsys.readouterr().out


def test_cli_audit_and_egress_json(tmp_path, capsys):
    tfdir = tmp_path / "infra"
    tfdir.mkdir()
    (tfdir / "main.tf").write_text(TF)
    csv = tmp_path / "billing.csv"
    csv.write_text(CSV)

    assert cli.main(["audit", str(tfdir), "--json"]) == 0
    scan = json.loads(capsys.readouterr().out)
    assert scan["resources_total"] == 1
    assert scan["proprietary_groups"][0]["evidence"] == "main.tf:1"

    assert cli.main(["egress", str(csv), "--json"]) == 0
    est = json.loads(capsys.readouterr().out)
    assert est["months_observed"] == 2
    assert "lines 2-3" in est["evidence"]

    # audit --json and dossier --json must agree on the scan section
    assert cli.main(["dossier", str(tfdir), "--json"]) == 0
    dossier_scan = json.loads(capsys.readouterr().out)["scan"]
    assert dossier_scan == scan


def test_snapshot_schema_matches_console_contract():
    # Pin every field web/assets/console.js reads, on the real example
    # corpus — the pipeline scan.html hydrates from.
    d = dossier.build_dict(
        REPO / "examples" / "infra", REPO / "examples" / "billing" / "egress.csv"
    )
    scan, eg = d["scan"], d["egress"]
    for key in (
        "resources_total", "proprietary_count", "portable_count",
        "unclassified_count", "skipped_files", "proprietary_groups",
        "portable_types", "unclassified", "source",
    ):
        assert key in scan, key
    for g in scan["proprietary_groups"]:
        for key in ("resource_type", "provider", "count", "equivalent", "kind", "note", "evidence"):
            assert key in g, key
    for key in (
        "source", "months_observed", "period_range", "monthly_gb_mean",
        "monthly_cost_mean_usd", "annualized_cost_usd",
        "post_act_annual_cost_usd", "projected_annual_savings_usd", "evidence",
    ):
        assert key in eg, key
    assert eg["months_observed"] == 5  # example corpus fixture
