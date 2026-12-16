# Changelog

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
