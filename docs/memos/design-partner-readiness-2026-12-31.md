# Design-Partner Readiness Audit — 2026-12-31

Scope: `cloudexit` at commit `6b440a4` (8 commits, v0.1.0). Method: repo
evidence only — source, tests, benchmarks, docs, CI config. No demo
assumptions, no unverified claims.

## Verdict

**2.5 / 5 — not design-partner ready for self-serve adoption.**
Conditionally ready for the *facilitated dossier* motion the strategy
actually prescribes (by-hand dossier carried into an EDA negotiation),
provided the missing partner fixture lands. The console is a design
artifact, not a product surface.

## What actually works (evidence)

| Claim | Evidence |
|---|---|
| Lock-in audit runs end-to-end on `.tf` dirs | `lockin.py`, 35/35 pytest, `audit` subcommand |
| 121 proprietary-resource mappings, AWS+GCP+Azure | `PROPRIETARY_MAP` (`aws_*`, `google_*`, `azurerm_*`) |
| Egress run-rate estimator with strict CSV validation | `egress.py`; non-numeric/missing/non-finite raise with file:line |
| Every figure carries an evidence pointer | `main.tf:line`, `csv lines N-M` throughout markdown + JSON |
| Machine-readable output on all 3 subcommands | `--json` flags, shared `scan_dict`/`egress_dict`, schema test |
| Security invariants verified | `test_security.py` — no network/process calls, no value leakage, read-only |
| Runs offline, zero cloud creds needed | stdlib + pydantic only, AST-verified |
| OSS core independent of `ee/` | 35/35 pass with `ee/` deleted (both states tested) |
| Console Lock-in Scan renders real analyzer output | `console.json` hydrated, `impeccable shot` verified |

## What is incomplete or absent

- **No real-world validation.** Benchmarks: 24/24 invariants, **synthetic
  tier only**. The `generic_llm_wrapper` baseline is unmeasured
  (`benchmarks/results/latest.json`: "pending — requires live API run").
  Zero scans on a customer-shaped repo; the example corpus is 6 resources
  in one `main.tf`.
- **Input surface too narrow for a partner's real estate.** Scans
  `*.tf` via `rglob` only — no `.tf.json` (glob misses it despite the
  docstring), no tfstate, no Pulumi/CFN/Bicep/Terragrunt output.
  Billing input is a hand-formatted 3-column CSV; AWS CUR / Azure /
  FOCUS adapters are frozen per ADR-001 — a partner must translate their
  export by hand, which is friction plus an error-injection point on the
  exact numbers the product exists to defend.
- **Console is 1/6 real.** Scan hydrates from `console.json`; Routes,
  Route Detail, Guards, Spike Watch, Receipts show kit sample figures.
  No backend, auth, persistence, or accounts — nothing a partner logs
  into.
- **CI has never run.** No git remote; the workflow (pytest, ee-absent,
  secrets grep) has only ever executed locally.
- **No partner-facing surface.** No release artifacts/wheels, no signing,
  no issue tracker, no support channel, no onboarding runbook, no
  feedback loop.
- **KILL/CONTINUE gate unresolved.** Per `kill-continue-2027-01-09.md`
  the committed-yes evidence (named event + real repo + billing export)
  is the same artifact this audit is missing.

## Dimension scores (0–5)

| Dimension | Score | Basis |
|---|---|---|
| Core functionality | 3 | Works, tested, narrow input surface |
| Onboarding | 2 | Installable, but hand-format CSV + no partner runbook |
| UX/UI | 2 | Design-fidelity console; 5/6 screens decorative |
| Reliability | 3 | Strict validation + invariants; zero field exposure |
| Documentation | 4 | Honest, unusually complete |
| Integrations | 1 | stdio only; no adapters, API, or exports |
| Security posture | 4 | Local-only, evidence-backed, gated in CI |

## Critical blockers (ranked)

1. **No partner-shaped fixture** — everything downstream (claims,
   benchmarks, the dossier story) rests on synthetic data. Blocker for
   any credible design-partner pitch *and* for the Jan-9 gate.
2. **Billing-input friction** — requiring hand-formatted CSV before the
   first dossier will stall most partners in week one.
3. **Repo never leaves this machine** — no remote, CI unproven, nothing
   a partner can clone or install from a signed artifact.
4. **Console honesty risk** — showing the other five screens to a
   partner implies capability that does not exist; only the scan screen
   may be shown as real.

## Prioritized actions to design-partner ready

1. Land the partner fixture (same artifact as the gate): one real repo +
   one billing export, run the pipeline, record results in the register.
2. Push to a remote so CI actually executes; cut a `v0.1.0` tag + wheel
   (`python -m build`) — partners need something installable.
3. Loosen billing intake: accept a documented minimum slice of CUR
   (service, period, egress GB, cost) — one adapter, not the frozen set.
4. Extend scan glob to `*.tf.json` (docstring already claims it) and
   disclose other formats as skipped, not silent.
5. Write `docs/onboarding-partner.md`: install → scan → CSV format →
   read dossier → where numbers' provenance lives. One page.
6. Gate console sharing: a README box or banner stating which screens
   are live vs prototype until all six hydrate.

Score rationale: the CLI does what it claims, verifiably — that earns
the floor. Nothing yet proves it on partner reality — that caps the
ceiling.

## Update — same day, later

- **Blocker #1 partially closed.** First real-corpus validation:
  `creova-gif/terraform-finops-iac` (public, MIT, same owner) @
  `f796274` — 96 `.tf` files, GCP AI-infra module library. Result: 68
  resources, 56 proprietary, 12 portable/blind-spot, all with file:line
  evidence. The corpus is now vendored as
  `evals/fixtures/lockin-finops-iac` so the benchmark reproduces in CI:
  **137/137 invariants, tier `real-corpus+synthetic`**. Remaining on
  this item: a *partner's* corpus (not our own) and a real billing
  export — the gate still needs both.
- **Blocker #3 tail closed.** Repo public with CI green; v0.2.0 tagged
  with wheel+sdist on the GitHub release; `release.yml` adds tag-push
  publishing (PyPI trusted publishing pending the user adding
  `cloudexit` as a pending publisher — owner `creova-gif`, workflow
  `release.yml`).
- **process_power gate: M2 → M3** (register's own threshold — ≥99%
  invariant pass, zero unlogged mutations — now met reproducibly on a
  real corpus). `generic_llm_wrapper` baseline still pending a live
  run; competitive claim unchanged.
- Score impact: **~3.0/5** for the facilitated-dossier motion. The
  remaining distance to partner-ready is external: partner-shaped
  fixture (theirs, not ours), billing export, and the architect's
  committed yes.
