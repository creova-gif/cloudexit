#!/usr/bin/env python3
"""Emit web/data/console.json — real lock-in + egress numbers for the console.

Runs the OSS analyzer on the bundled example corpus so scan.html renders
measured values instead of representative ones. Every figure in the JSON
carries its source (file, lines, periods) so the UI stays sourceable.

    PYTHONPATH=src python3 web/build_snapshot.py
    # or standalone: python3 web/build_snapshot.py
"""

from __future__ import annotations

import json
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from cloudexit import egress, lockin  # noqa: E402

TF_PATH = ROOT / "examples" / "infra"
BILLING_CSV = ROOT / "examples" / "billing" / "egress.csv"
OUT = ROOT / "web" / "data" / "console.json"


def main() -> None:
    report = lockin.scan_directory(TF_PATH)
    rows = egress.load_csv(BILLING_CSV)
    est = egress.estimate(rows, source_file=str(BILLING_CSV.relative_to(ROOT)))

    # Group proprietary findings by resource type; keep first evidence pointer.
    groups: dict[str, dict] = {}
    for f in report.proprietary:
        g = groups.setdefault(
            f.resource_type,
            {
                "resource_type": f.resource_type,
                "provider": f.provider,
                "count": 0,
                "equivalent": f.equivalent.name if f.equivalent else None,
                "kind": f.equivalent.kind if f.equivalent else None,
                "note": f.equivalent.note if f.equivalent else "",
                "evidence": f"{f.file}:{f.line}",
            },
        )
        g["count"] += 1
    proprietary = sorted(groups.values(), key=lambda g: (-g["count"], g["resource_type"]))

    unclassified = [
        {"resource_type": f.resource_type, "provider": f.provider, "evidence": f"{f.file}:{f.line}"}
        for f in report.unclassified()
    ]
    # "Portable" means known-portable, not merely non-proprietary — exclude
    # blind spots, which stay disclosed as unclassified.
    unclass_ids = {id(f) for f in report.unclassified()}
    portable_types = sorted(
        Counter(
            f.resource_type for f in report.portable if id(f) not in unclass_ids
        ).items(),
        key=lambda kv: -kv[1],
    )
    portable_count = sum(c for _, c in portable_types)
    total = len(report.findings)
    locked = len(report.proprietary)

    snapshot = {
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "scan": {
            "source": str(TF_PATH.relative_to(ROOT)),
            "resources_total": total,
            "proprietary_count": locked,
            "portable_count": portable_count,
            "unclassified_count": len(unclassified),
            "unclassified": unclassified,
            "skipped_files": report.skipped,
            "proprietary_groups": proprietary,
            "portable_types": [{"resource_type": t, "count": c} for t, c in portable_types],
        },
        "egress": {
            "source": str(BILLING_CSV.relative_to(ROOT)),
            "months_observed": est.months_observed,
            "period_range": [est.rows[0].period, est.rows[-1].period] if est.rows else [],
            "monthly_gb_mean": est.monthly_gb_mean,
            "monthly_cost_mean_usd": est.monthly_cost_mean_usd,
            "annualized_cost_usd": est.annualized_cost_usd,
            "post_act_annual_cost_usd": est.post_act_annual_cost_usd,
            "projected_annual_savings_usd": est.projected_annual_savings_usd,
            "evidence": est.evidence,
        },
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(snapshot, indent=2) + "\n")
    print(f"wrote {OUT} — {total} resources, {locked} proprietary, "
          f"${est.annualized_cost_usd:,.0f}/yr annualized")


if __name__ == "__main__":
    main()
