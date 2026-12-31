# cloudexit — Day 1-5 Tasks

- [x] Build Terraform HCL parser mapping 40+ proprietary AWS/GCP/Azure resources to open equivalents
- [x] Implement pre- vs. post-Jan 12, 2027 EU Data Act egress & switching-fee estimator
- [ ] Build SHA-256 verified S3-to-GCS/MinIO dry-run sync planner and CLI report — deferred per ADR-001 (no exit demand; KILL/CONTINUE gate on 2027-01-09)
- [x] Verify 100% OSS pytest pass rate with ee/ deleted
- [x] Automate security invariant tests (`tests/test_security.py`) + secrets-pattern scan in CI — brand_trust milestone
- [x] Strict egress CSV validation: non-numeric, missing, and non-finite values fail with file:line detail (was silent 0.0)
- [x] Input-integrity hardening: missing scan path raises, unreadable .tf files disclosed as blind spots (not dropped), BOM-tolerant CSV, clean CLI errors (exit 2, no tracebacks)
- [x] Web console prototype (`web/`): implements Paper kit page `Pa9` screens 08–08f as static HTML/CSS — tokens, self-hosted fonts, 6 screens, verified via `impeccable shot` at 1440×900
- [x] Real-corpus validation: terraform-finops-iac @ f796274 vendored into evals (137/137 invariants, tier real-corpus+synthetic)
- [x] release.yml: tag-push build + PyPI trusted publishing + GitHub release artifacts (pending-publisher setup on PyPI still needed)
- [ ] KILL/CONTINUE gate 2027-01-09 — run `docs/memos/kill-continue-2027-01-09.md` (architect committed yes required: named event + repo + billing export access)
