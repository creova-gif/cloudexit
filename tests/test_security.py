"""Security invariant tests — automated gates for docs/THREAT_MODEL.md and
SECURITY.md.

Pins the properties the dossier's credibility contract depends on: read-only
analysis, no network egress of scanned data, no secret leakage into output,
and strict validation of external payloads. Secret strings below are built by
concatenation so the repo secrets-scan does not flag this file itself.
"""

import ast
import re
from pathlib import Path

import pytest

from cloudexit import dossier, egress, lockin

REPO_ROOT = Path(__file__).resolve().parents[1]
SRC_DIR = REPO_ROOT / "src" / "cloudexit"

CSV = """period,egress_gb,egress_cost_usd,region
2026-09,1000,90.00,eu-west-1
2026-10,1200,108.00,eu-west-1
"""

# Modules that would let the OSS core move data off the machine or spawn
# processes. The scanner/estimator must stay local-read-only.
BANNED_MODULES = {
    "socket", "urllib", "http", "requests", "httpx", "aiohttp",
    "subprocess", "ftplib", "smtplib", "telnetlib", "paramiko",
}

SECRET_PATTERNS = [
    re.compile(r"AKIA[0-9A-Z]{16}"),                    # AWS access key id
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),  # PEM private keys
    re.compile(r"ghp_[A-Za-z0-9]{36}"),                 # GitHub PAT
    re.compile(r"xox[baprs]-[A-Za-z0-9-]{10,}"),        # Slack token
]

SCANNED_SUFFIXES = {".py", ".md", ".tf", ".csv", ".yml", ".yaml", ".json", ".toml", ".txt"}
SKIP_DIRS = {".git", ".pytest_cache", "__pycache__", ".venv", "results"}


def test_oss_core_makes_no_network_or_process_calls():
    offenders = []
    for py in SRC_DIR.glob("*.py"):
        for node in ast.walk(ast.parse(py.read_text(encoding="utf-8"))):
            if isinstance(node, ast.Import):
                offenders += [
                    f"{py.name}: import {a.name}"
                    for a in node.names
                    if a.name.split(".")[0] in BANNED_MODULES
                ]
            elif isinstance(node, ast.ImportFrom):
                mod = (node.module or "").split(".")[0]
                if mod in BANNED_MODULES:
                    offenders.append(f"{py.name}: from {node.module} import ...")
    assert offenders == []


def test_scanner_never_echoes_attribute_values():
    # Only resource type, label name, and file:line may leave the tool —
    # attribute values (passwords, keys, endpoints) must not.
    secret_pw = "hunter2" + "-s3cr3t"
    secret_key = "AKIA" + "IOSFODNN7EXAMPLE"  # 16 chars after AKIA
    secret_dsn = "postgres://u:" + "p4ssw0rd" + "@host/db"
    tf = f'''resource "aws_db_instance" "main" {{
  password          = "{secret_pw}"
  secret_key        = "{secret_key}"
  connection_string = "{secret_dsn}"
}}
'''
    report = lockin.scan_source(tf, "main.tf")
    md = lockin.to_markdown(report, source_label="x")
    for secret in (secret_pw, secret_key, secret_dsn):
        assert secret not in md
        assert all(secret not in f.name and secret not in f.file for f in report.findings)


def test_analysis_is_read_only(tmp_path):
    (tmp_path / "main.tf").write_text('resource "aws_sqs_queue" "q" {}\n')
    (tmp_path / "billing.csv").write_text(CSV)
    before = {p: p.stat().st_mtime_ns for p in tmp_path.rglob("*")}
    dossier.build(tmp_path, tmp_path / "billing.csv")
    after = {p: p.stat().st_mtime_ns for p in tmp_path.rglob("*")}
    assert before == after


def test_license_key_value_never_leaks(tmp_path, monkeypatch):
    sentinel = "ce-lic-" + "S3NT1NEL-9f8e7d"
    monkeypatch.setenv("CLOUDEXIT_LICENSE_KEY", sentinel)
    (tmp_path / "main.tf").write_text('resource "aws_sqs_queue" "q" {}\n')
    md = dossier.build(tmp_path, None)
    assert sentinel not in md


def test_egress_rejects_non_numeric_value(tmp_path):
    f = tmp_path / "bad.csv"
    f.write_text("period,egress_gb,egress_cost_usd\n2026-09,1000,not-a-number\n")
    with pytest.raises(ValueError, match="non-numeric.*line 2|line 2.*non-numeric"):
        egress.load_csv(f)


def test_egress_rejects_missing_numeric_value(tmp_path):
    f = tmp_path / "bad.csv"
    f.write_text("period,egress_gb,egress_cost_usd\n2026-09,,90.00\n")
    with pytest.raises(ValueError, match="missing required.*line 2|line 2.*missing"):
        egress.load_csv(f)


def test_egress_rejects_non_finite_value(tmp_path):
    f = tmp_path / "bad.csv"
    f.write_text("period,egress_gb,egress_cost_usd\n2026-09,1000,NaN\n")
    with pytest.raises(ValueError, match="non-finite"):
        egress.load_csv(f)


def test_scan_missing_path_raises_clean_error(tmp_path):
    # A typo'd path must fail loudly, never produce a "0 resources, no
    # lock-in" dossier.
    with pytest.raises(FileNotFoundError):
        lockin.scan_directory(tmp_path / "does-not-exist")
    (tmp_path / "file.tf").write_text('resource "aws_sqs_queue" "q" {}\n')
    with pytest.raises(FileNotFoundError):
        lockin.scan_directory(tmp_path / "file.tf")  # a file, not a dir


def test_unreadable_tf_files_are_disclosed_not_dropped(tmp_path):
    (tmp_path / "main.tf").write_text('resource "aws_sqs_queue" "q" {}\n')
    (tmp_path / "garbage.tf").write_bytes(b"\xff\xfe\x00\x01binary")
    report = lockin.scan_directory(tmp_path)
    assert report.skipped == ["garbage.tf"]
    md = lockin.to_markdown(report, source_label=str(tmp_path))
    assert "garbage.tf" in md
    assert "audit may be incomplete" in md


def test_cli_errors_are_clean_not_tracebacks(tmp_path, capsys):
    from cloudexit.cli import main
    assert main(["audit", str(tmp_path / "nope")]) == 2
    assert "cloudexit: error:" in capsys.readouterr().err
    assert main(["egress", str(tmp_path / "nope.csv")]) == 2
    assert "cloudexit: error:" in capsys.readouterr().err


def test_scanner_survives_degenerate_input():
    # Unclosed heredoc, unclosed block comment, binary garbage: report what
    # is scannable, never raise on attacker-controlled file contents.
    nasty = (
        'resource "aws_sqs_queue" "q" {\n  text = <<-EOF\nnever closed\n'
        "\x00\xff binary /* unclosed\n"
    )
    report = lockin.scan_source(nasty, "bad.tf")
    assert isinstance(report, lockin.LockInReport)
    assert any(f.name == "q" for f in report.findings)
    assert lockin.scan_source("", "empty.tf").findings == []


def test_no_secret_patterns_in_tracked_source():
    # Repo-level secrets scan mirroring the CI gate — text files only.
    hits = []
    for p in sorted(REPO_ROOT.rglob("*")):
        if any(part in SKIP_DIRS for part in p.parts):
            continue
        if not p.is_file() or p.suffix not in SCANNED_SUFFIXES:
            continue
        try:
            text = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        for pat in SECRET_PATTERNS:
            for m in pat.finditer(text):
                hits.append(f"{p.relative_to(REPO_ROOT)}: {pat.pattern!r} -> {m.group(0)[:12]}...")
    assert hits == []
