# Decision checklist: CloudExit KILL/CONTINUE — 2027-01-09

Derived from `docs/memos/eda-commitment-test.md` (APPROVED 2026-12-11).
Decides whether the wedge becomes a product or a personal script.
Status: PENDING — fill in on or before **2027-01-09**.

## The test (verbatim from the memo)

> By 2027-01-09, if the Principal Cloud Platform Architect has not committed
> to bringing a dossier into the next EDA prep or migration review, change
> direction — the tool becomes a personal script, not a product, or the
> project waits for a migration event that creates its own demand.

## What counts as a committed yes

All three, or it is not a yes:

- [ ] The architect named a **real event** the dossier will be brought into
      (specific EDA renewal prep or migration review — a date or a named
      program, not "sometime")
- [ ] Access granted to **one more Terraform/OpenTofu repo** beyond
      `terraform-finops-iac`
- [ ] Access granted to **one more billing export** (CUR or equivalent)

Explicit non-signals — none of these advance the gate:

- "Interesting, send me the deck" / polite interest
- A request for more features before they'll look at it
- Commitment contingent on the SHA-256 cutover being built
- No meeting held at all by 2027-01-09 — **that is a no**

## If YES — CONTINUE, in this order

1. Scope the **by-hand** full dossier for the named event. Automation stays
   frozen until the dossier has been carried into one real review.
2. Add the new repo + billing export as a `laboratory`-tier fixture in
   `evals/` (provenance in `MANIFEST.json`; redact per SECURITY.md before
   committing — never customer-identifiable data).
3. Re-run `benchmarks/run_benchmarks.py` on the non-synthetic tier. On pass,
   process_power `M2 → M3` in `docs/strategy/moat_register.yaml`
   (`latest_verified_result` must cite the real corpus, not synthetic).
4. Only then unfreeze, in order: CUR/FOCUS billing adapter → SHA-256
   evidence envelope for the dossier → multi-repo coverage. The deferred
   cutover task in `TASKS.md` stays deferred until a real exit event exists.

## If NO — capture, then choose one

1. Record the architect's verbatim answer to **"what would make this
   presentable?"** here — that answer rewrites the spec:

   > _(fill in)_

2. Pick exactly one exit path and record it:
   - [ ] Personal script — keep the repo, stop product/moat tracking
   - [ ] Hibernate — wait for a migration event to create its own demand
   - [ ] Rewrite the spec around the verbatim answer and re-run this test
         with a new date: `____`

## Honest-gate reminder (per AGENTS.md)

Do not inflate. A warm conversation is not M4. The moat register only moves
on reproducible evidence: named event + granted access = CONTINUE inputs,
nothing more. The dossier's value proposition is that every number survives
"where did this come from?" — this checklist is held to the same standard.
