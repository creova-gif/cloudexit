# ADR 001: Wedge is an EDA-prep dossier, not exit tooling

- **Status:** Accepted
- **Context:** Office-hours memo (`docs/memos/eda-commitment-test.md`, APPROVED
  2026-12-11) found the paying-shaped pain is not cloud exits but credible
  *assessments*: Core Platform Architecture + FinOps spend 40–60 senior hours
  per event hand-building egress estimates and Terraform lock-in audits for
  hyperscaler EDA renewals and managed-service migration reviews. Nobody does
  exits today, so the spec's SHA-256 verified cutover has no demand.
- **Decision:** Build the two steps the company already pays for:
  (1) `lockin.py` — Terraform/OpenTofu proprietary-dependency scan with
  open-equivalent mapping and file:line evidence; (2) `egress.py` — billing-export
  egress run-rate with the pre/post-2027-01-12 Data Act delta. `dossier.py`
  composes both into the one-page artifact the Principal Cloud Platform
  Architect presents. Verified cutover, multi-repo coverage, and automation
  are deferred until the architect's committed yes (KILL/CONTINUE 2027-01-09).
  The `ee/` open-core boundary is retained (internal tool on a
  commercialization-ready skeleton); OSS core must never hard-depend on `ee/`.
- **Consequences:** Smaller spec — `PROJECT_SPEC.md`'s cutover/sync features
  stay unbuilt on purpose. The dossier's credibility contract (every figure
  carries an evidence pointer) constrains all output formats: no number
  without a source. Rollback path: if the kill test fails, the modules still
  work as standalone scripts; nothing here is throwaway.
