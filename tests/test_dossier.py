import json

from cloudexit import cli, dossier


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
