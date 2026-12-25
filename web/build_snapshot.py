#!/usr/bin/env python3
"""Emit web/data/console.json — the real dossier snapshot the console hydrates.

Thin wrapper over `cloudexit dossier --json`: runs the OSS analyzer on the
bundled example corpus so scan.html renders measured values instead of
representative ones.

    python3 web/build_snapshot.py
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from cloudexit import dossier  # noqa: E402

TF_PATH = "examples/infra"
BILLING_CSV = "examples/billing/egress.csv"
OUT = ROOT / "web" / "data" / "console.json"


def main() -> None:
    snapshot = dossier.build_dict(ROOT / TF_PATH, ROOT / BILLING_CSV)
    # Console copy cites repo-relative paths, not absolute ones.
    snapshot["scan"]["source"] = TF_PATH
    if snapshot["egress"]:
        snapshot["egress"]["source"] = BILLING_CSV
        snapshot["egress"]["evidence"] = snapshot["egress"]["evidence"].replace(
            str(ROOT / BILLING_CSV), BILLING_CSV
        )
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(snapshot, indent=2) + "\n")
    scan = snapshot["scan"]
    eg = snapshot["egress"] or {}
    print(
        f"wrote {OUT} — {scan['resources_total']} resources, "
        f"{scan['proprietary_count']} proprietary, "
        f"${eg.get('annualized_cost_usd', 0):,.0f}/yr annualized"
    )


if __name__ == "__main__":
    main()
