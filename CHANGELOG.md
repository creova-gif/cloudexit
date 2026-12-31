# Changelog

## 0.2.0 — 2026-12-31

Machine-readable output, broader billing intake, first public console.

- `--json` on `audit`, `egress`, and `dossier` — shared
  `scan_dict`/`egress_dict` shapes with evidence pointers.
- `egress` intake accepts CUR-shaped exports: `line_item/`-prefixed
  headers, ISO dates truncated to YYYY-MM (non-month rejected),
  per-period row grouping — no more hand-aggregated CSVs.
- `.tf.json` files disclosed as skipped (different grammar), matching
  the no-silent-omission rule for unreadable files.
- `web/` console prototype (brand-kit `Pa9` screens); Lock-in Scan
  hydrates from `web/data/console.json` via `web/build_snapshot.py`.
  Other screens carry a "Prototype — sample figures" chip.
- Security invariant suite (`tests/test_security.py`) + CI secrets
  scan; strict CSV validation and BOM tolerance; input-integrity
  hardening (bad paths fail, unreadable files disclosed).
- Docs: partner onboarding, design-partner readiness audit,
  KILL/CONTINUE 2027-01-09 checklist.

## 0.1.0 — 2026-12-13

First working wedge: the EDA-prep dossier (per ADR-001), not exit tooling.

- `cloudexit audit` — Terraform/OpenTofu proprietary-dependency scan,
  ~110 AWS/GCP/Azure resource types mapped to open equivalents,
  file:line evidence pointers, unclassified-resource blind-spot disclosure.
- `cloudexit egress` — billing-export CSV → monthly/annualized egress
  run-rate and post-2027-01-12 EU Data Act delta.
- `cloudexit dossier` — one-page composed dossier with evidence pointers.
- `evals/` v1.0.1 synthetic fixtures + `benchmarks/` deterministic
  invariant gate (>=99%, tier-tagged results).
- Validated on a real 72-resource GCP Terraform corpus
  (59 proprietary / 13 unclassified portable plumbing).
- Deferred: SHA-256 verified cutover, CUR/FOCUS adapters, automation —
  gated on sponsor commitment (see `docs/memos/eda-commitment-test.md`).
