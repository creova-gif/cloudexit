"""Compose the sample dossier section: lock-in audit + egress run-rate.

The dossier is the artifact carried into the EDA-prep commitment meeting —
one page, every number backed by a file:line or billing-export evidence
pointer. Per AGENTS.md this module never imports ee/ unconditionally; the
optional enterprise hook is probed with a guarded import.
"""

from __future__ import annotations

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
