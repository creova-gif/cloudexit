# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack

delegated: static HTML/CSS/JS prototype in `web/` with no build step — the repo is a
Python-only CLI (`src/cloudexit/`) and the console is a design-fidelity reference
implementation of the Paper brand kit (file `01M9S069VQEJ3MKPZPGFTAZVD0`, page
`Pa9` "12 — Web Console"), not a wired backend. [inferred from explicit brief —
no interview mechanism available; all product truth below is read from the Paper
kit and repo docs and labeled where inferred]

## Users

- Primary: the cloud platform architect / operator who owns egress spend and
  wants to act on it (design persona chip: `op.alves`). [from Paper kit + repo
  docs: `docs/memos/eda-commitment-test.md` targets a Principal Cloud Platform
  Architect]
- Secondary: FinOps / finance, who reconcile the receipt ledger against the real
  provider invoice at month-end. [from Paper kit journey J4 — Finance Handoff]

## Product Purpose

Cloudexit meters, prices, and routes egress traffic onto cheaper legs and proves
the savings. Success: bytes shift at a quoted blended $/GB, every route lands a
receipt with a rollback handle, and the ledger reconciles against the real
invoice — no screenshots, no claims.

## Positioning

"Act first, explain after — with receipts." (sheet footer, verbatim). The
mechanism a neighbor cannot truthfully copy: priced-or-unroutable routing
(every leg carries a locked quote; a leg that can't be priced can't be routed)
plus one-hop rollback handles on every route, plus a sha-256-signed ledger that
finance ties to the real invoice.

## Operating Context

- Day-to-day: an operator console watching streams, guarding price spikes,
  approving/reversing route exits (journeys J1–J4 in the kit).
- Onboarding: `cloudexit scan ./acme-prod.tfstate` runs locally — the state file
  never leaves the machine (kit badge, verbatim).
- Month-end: ledger exports CSV/JSON to finance for invoice reconciliation.

## Capabilities and Constraints

- Lock-in scan: parses .tfstate/.tf resources, scores bindings/portability/exit
  surface (repo: `src/cloudexit/lockin.py`; kit screen 08f).
- Route pipe: meter → price → route → shift → log (kit screen 08b).
- Exit guards: pricing, safety, compliance rule groups; paused guards still
  meter but stop holding legs (kit screen 08e).
- Spike watch: repricing alerts with armed guards and auto-actions (kit 08d).
- Receipts & ledger: settled + pending receipts, rollback handles, sha-256
  signed exports, EU Data Act portability attestation (kit 08c).
- Repo reality: the shipped code today is the offline CLI that produces
  lock-in/egress dossiers; the console is the designed operating surface
  (prototype — data in the kit is representative). [inferred]

## Brand Commitments

- Name/wordmark: `cloudexit`, lowercase, 2×2 square mark.
- Voice: terse, operational, numbers-first ("saved wtd: $41,203", "no leg bills
  above cap", "Reconcile, don't screenshot.").
- Type: Space Grotesk (display), Inter (UI), JetBrains Mono (data/code/measure).
- Palette: paper `#FFFFFF`, ink `#12151A`, accent `#4778B8`, ok `#1E8E4F`,
  warn `#B96F05`, err `#C0392B`, info `#2F6FED`, dark `#0D0F12`.
- Binding reference: Paper file `01M9S069VQEJ3MKPZPGFTAZVD0`, page `Pa9`.

## Evidence on Hand

- Paper kit screens 08–08f (routes, route detail, receipts ledger, spike watch,
  exit guards, lock-in scan) with tokens.
- `examples/dossier-terraform-finops-iac.md` — real dossier output on a
  72-resource corpus.
- `benchmarks/run_benchmarks.py` — 24/24 invariants; `tests/` — 31 tests.
- No real meter/router backend exists; console figures are illustrative.
  [honest absence]

## Product Principles

1. Priced or unroutable — a leg that can't be priced can't be routed.
2. Reversible by design — every route ships an armed rollback handle.
3. Reconcile, don't screenshot — the ledger ties to the real invoice.
4. Every number survives a where-did-this-come-from question.
5. Local-first proof — the scan runs on the customer's machine.

## Accessibility & Inclusion

WCAG 2.1 AA contrast on all body/UI text; keyboard-operable controls; tabular
numerals for all money and byte figures. [inferred requirement]
