#!/usr/bin/env python3
"""Reproducible benchmark harness for CloudExit (moat register: process_power).

Runs the lockin scanner and egress estimator over the versioned fixtures in
evals/, checks every expected value as a deterministic invariant, and writes a
tier-tagged JSON report to benchmarks/results/.

Honesty rules (per docs/evaluation/EVALUATION_METHODOLOGY.md):
- Results are tagged "synthetic" — never present them as production proof.
- Baselines are reported as documented facts, not fabricated numbers:
  the manual baseline (40-60 senior hours per assessment) comes from the
  decision memo; a generic-LLM baseline requires a live API run and is
  recorded as pending, not measured.

Exit code 0 iff invariant pass rate >= 0.99 (register acceptance threshold).
"""

from __future__ import annotations

import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "src"))

from cloudexit import egress, lockin  # noqa: E402

EVALS_DIR = REPO_ROOT / "evals"
RESULTS_DIR = Path(__file__).resolve().parent / "results"
PASS_THRESHOLD = 0.99  # register: ">=99% deterministic invariant pass rate"
MANUAL_BASELINE_HOURS = "40-60 senior hours per assessment (docs/memos/eda-commitment-test.md)"


def _check(cond: bool, label: str, detail: str, checks: list[dict]) -> None:
    checks.append({"label": label, "detail": detail, "passed": bool(cond)})


def run_lockin_fixture(fdir: Path, checks: list[dict]) -> None:
    expected = json.loads((fdir / "expected.json").read_text())["findings"]
    report = lockin.scan_directory(fdir)
    got = {(f.resource_type, f.name, f.proprietary) for f in report.findings}
    want = {(e["resource_type"], e["name"], e["proprietary"]) for e in expected}
    _check(
        got == want,
        fdir.name,
        f"{len(got)} findings vs {len(want)} expected; "
        f"missing={sorted(want - got)} extra={sorted(got - want)}",
        checks,
    )
    for f in report.proprietary:
        _check(
            f.equivalent is not None and bool(f.equivalent.name),
            fdir.name,
            f"{f.resource_type}.{f.name} has open equivalent",
            checks,
        )
        _check(
            f.line > 0 and f.file.endswith(".tf"),
            fdir.name,
            f"{f.resource_type}.{f.name} carries evidence pointer {f.file}:{f.line}",
            checks,
        )


def run_egress_fixture(fdir: Path, checks: list[dict]) -> None:
    expected = json.loads((fdir / "expected.json").read_text())
    rows = egress.load_csv(fdir / "billing.csv")
    est = egress.estimate(rows, source_file=str(fdir / "billing.csv"))
    fields = {
        "months_observed": est.months_observed,
        "monthly_gb_mean": est.monthly_gb_mean,
        "monthly_cost_mean_usd": est.monthly_cost_mean_usd,
        "annualized_cost_usd": est.annualized_cost_usd,
        "post_act_annual_cost_usd": est.post_act_annual_cost_usd,
        "projected_annual_savings_usd": est.projected_annual_savings_usd,
    }
    for key, want in expected.items():
        got = fields.get(key)
        _check(
            got is not None and abs(got - want) < 0.01,
            fdir.name,
            f"{key}: got {got}, want {want}",
            checks,
        )


def run() -> dict:
    manifest = json.loads((EVALS_DIR / "MANIFEST.json").read_text())
    checks: list[dict] = []
    t0 = time.perf_counter()
    for fx in manifest["fixtures"]:
        fdir = EVALS_DIR / fx["path"]
        if fx["kind"] == "lockin":
            run_lockin_fixture(fdir, checks)
        elif fx["kind"] == "egress":
            run_egress_fixture(fdir, checks)
    elapsed = time.perf_counter() - t0

    total = len(checks)
    passed = sum(1 for c in checks if c["passed"])
    rate = passed / total if total else 0.0
    tiers = sorted(
        {fx.get("tier", manifest.get("tier", "synthetic")) for fx in manifest["fixtures"]}
    )
    report = {
        "tier": "+".join(tiers),
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "evals_manifest_version": manifest["version"],
        "invariants_total": total,
        "invariants_passed": passed,
        "invariant_pass_rate": round(rate, 4),
        "gate_threshold": PASS_THRESHOLD,
        "gate_passed": rate >= PASS_THRESHOLD,
        "runtime_seconds": round(elapsed, 3),
        "baselines": {
            "manual_workflow": MANUAL_BASELINE_HOURS,
            "generic_llm_wrapper": "pending — requires live API run, not measured",
            "previous_cloudexit": "no prior release",
        },
        "checks": checks,
    }
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out = RESULTS_DIR / f"{stamp}.json"
    out.write_text(json.dumps(report, indent=2) + "\n")
    (RESULTS_DIR / "latest.json").write_text(json.dumps(report, indent=2) + "\n")
    return report


def main() -> int:
    report = run()
    for c in report["checks"]:
        mark = "PASS" if c["passed"] else "FAIL"
        print(f"[{mark}] {c['label']}: {c['detail']}")
    print(
        f"\n{report['invariants_passed']}/{report['invariants_total']} invariants "
        f"({report['invariant_pass_rate']:.1%}) | tier={report['tier']} | "
        f"runtime={report['runtime_seconds']}s | "
        f"gate={'PASS' if report['gate_passed'] else 'FAIL'}"
    )
    return 0 if report["gate_passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
