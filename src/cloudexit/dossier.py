"""Compose the sample dossier section: lock-in audit + egress run-rate.

The dossier is the artifact carried into the EDA-prep commitment meeting —
one page, every number backed by a file:line or billing-export evidence
pointer. Per AGENTS.md this module never imports ee/ unconditionally; the
optional enterprise hook is probed with a guarded import.
"""

from __future__ import annotations

from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

from . import egress, lockin

try:  # optional enterprise hook — absent in the OSS-core build
    from ee.license_check import is_enterprise_enabled
except ImportError:

    def is_enterprise_enabled() -> bool:
        return False


def build(tf_path: str | Path, billing_csv: str | Path | None) -> str:
    """Render the one-page dossier section as markdown."""
    lock = lockin.scan_directory(tf_path)
    sections = [
        "# CloudExit dossier — sample section",
        "",
        f"Edition: {'enterprise' if is_enterprise_enabled() else 'oss-core'} | "
        f"Inputs: `{tf_path}`"
        + (f", `{billing_csv}`" if billing_csv else ""),
        "",
        "---",
        "",
        lockin.to_markdown(lock, source_label=str(tf_path)),
    ]
    if billing_csv is not None:
        rows = egress.load_csv(billing_csv)
        est = egress.estimate(rows, source_file=str(billing_csv))
        sections += ["---", "", egress.to_markdown(est, source_label=str(billing_csv))]
    return "\n".join(sections)


def scan_dict(report: lockin.LockInReport, source: str) -> dict:
    """Machine-readable lock-in section with per-finding evidence pointers."""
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
    proprietary_groups = sorted(
        groups.values(), key=lambda g: (-g["count"], g["resource_type"])
    )

    blind = report.unclassified()
    blind_ids = {id(f) for f in blind}
    # "Portable" means known-portable, not merely non-proprietary — blind
    # spots stay disclosed as unclassified.
    portable_types = sorted(
        Counter(
            f.resource_type for f in report.portable if id(f) not in blind_ids
        ).items(),
        key=lambda kv: -kv[1],
    )

    return {
        "source": source,
        "resources_total": len(report.findings),
        "proprietary_count": len(report.proprietary),
        "portable_count": sum(c for _, c in portable_types),
        "unclassified_count": len(blind),
        "skipped_files": list(report.skipped),
        "proprietary_groups": proprietary_groups,
        "portable_types": [
            {"resource_type": t, "count": c} for t, c in portable_types
        ],
        "unclassified": [
            {
                "resource_type": f.resource_type,
                "provider": f.provider,
                "evidence": f"{f.file}:{f.line}",
            }
            for f in blind
        ],
    }


def egress_dict(est: egress.EgressEstimate, source: str) -> dict:
    """Machine-readable egress section with its billing-evidence pointer."""
    return {
        "source": source,
        "months_observed": est.months_observed,
        "period_range": [est.rows[0].period, est.rows[-1].period]
        if est.rows
        else [],
        "monthly_gb_mean": est.monthly_gb_mean,
        "monthly_cost_mean_usd": est.monthly_cost_mean_usd,
        "annualized_cost_usd": est.annualized_cost_usd,
        "post_act_annual_cost_usd": est.post_act_annual_cost_usd,
        "projected_annual_savings_usd": est.projected_annual_savings_usd,
        "evidence": est.evidence,
    }


def build_dict(tf_path: str | Path, billing_csv: str | Path | None) -> dict:
    """Machine-readable dossier — the shape the web console hydrates from.

    Every figure carries a source pointer (file:line or billing lines) so
    downstream renderers stay answerable to "where did this come from".
    `egress` is None when no billing CSV is given.
    """
    report = lockin.scan_directory(tf_path)
    snapshot: dict = {
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "edition": "enterprise" if is_enterprise_enabled() else "oss-core",
        "scan": scan_dict(report, str(tf_path)),
        "egress": None,
    }
    if billing_csv is not None:
        rows = egress.load_csv(billing_csv)
        est = egress.estimate(rows, source_file=str(billing_csv))
        snapshot["egress"] = egress_dict(est, str(billing_csv))
    return snapshot
