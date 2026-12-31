import json
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "benchmarks"))

import run_benchmarks  # noqa: E402


def test_benchmark_gate_passes_and_report_is_tier_tagged():
    report = run_benchmarks.run()
    # tier honestly tags every fixture provenance present in the manifest
    manifest = json.loads((REPO_ROOT / "evals" / "MANIFEST.json").read_text())
    expected = "+".join(
        sorted(
            {
                fx.get("tier", manifest.get("tier", "synthetic"))
                for fx in manifest["fixtures"]
            }
        )
    )
    assert report["tier"] == expected
    assert report["gate_passed"] is True
    assert report["invariant_pass_rate"] >= 0.99
    assert report["invariants_total"] > 0
    # baselines are documented facts, never fabricated measurements
    assert report["baselines"]["generic_llm_wrapper"].startswith("pending")
    latest = REPO_ROOT / "benchmarks" / "results" / "latest.json"
    assert json.loads(latest.read_text())["invariants_total"] == report["invariants_total"]
