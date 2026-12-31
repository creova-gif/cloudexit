# CloudExit

Open-core EU Data Act (effective **2027-01-12**) cloud portability & egress
leverage console. It produces **evidence-backed dossiers** for hyperscaler
EDA negotiations and migration reviews — not exits.

Two deterministic analyzers, one page of output, every figure carrying a
file:line or billing-export evidence pointer:

| Command | What it does |
|---------|--------------|
| `cloudexit audit <dir>` | Scans Terraform/OpenTofu `.tf` files, maps ~110 proprietary AWS/GCP/Azure resource types to open equivalents, lists unclassified provider resources as blind spots |
| `cloudexit egress <csv>` | Monthly + annualized egress run-rate and the post-Data-Act delta from a billing-export CSV |
| `cloudexit dossier <dir> --csv <export> [--out file]` | Composes both into the one-page dossier |

Billing CSV columns: `period` (YYYY-MM or ISO date), `egress_gb`, `egress_cost_usd`, optional `region`. Common aliases accepted (`month`, `usage_gb`, `cost`, …) including CUR-style `line_item/` prefixes (`line_item/UsageStartDate`, `line_item/UsageQuantity`, `line_item/UnblendedCost`). Rows sharing a period are summed, so unaggregated line-item exports work directly — filter to egress usage types first.

## Install / run

```bash
pip install -e .                      # or run without install:
PYTHONPATH=src python3 -m cloudexit.cli dossier examples/infra --csv examples/billing/egress.csv
```

## Open-core boundary

- `src/cloudexit/` — Apache-2.0, zero artificial limits, 100% standalone
  (stdlib + pydantic only).
- `ee/` — commercial features gated by `CLOUDEXIT_LICENSE_KEY`. All OSS tests
  must pass with `ee/` deleted; core probes it via a guarded `ImportError`.

## Evaluation & benchmarks

- `evals/` — versioned fixtures (`MANIFEST.json`, tier: `synthetic`,
  hand-authored, no customer data).
- `benchmarks/run_benchmarks.py` — deterministic invariant gate
  (`>=99%` required); writes tier-tagged JSON to `benchmarks/results/`.
  Baselines are documented facts only — unmeasured baselines are marked
  pending, never fabricated.

```bash
python3 benchmarks/run_benchmarks.py
pytest                       # with ee/ present
mv ee /tmp/ee && pytest; mv /tmp/ee ee   # OSS-core proof
```

## Web console (prototype)

`web/` — static reference implementation of the web console designed in the
brand kit (Paper file `01M9S069VQEJ3MKPZPGFTAZVD0`, page `Pa9`): routes,
route detail, lock-in scan, exit guards, spike watch, receipts ledger. No
build step and no backend — figures are the kit's representative data, not
live meter output. Exception: the lock-in scan screen hydrates from real
analyzer output when `web/data/console.json` exists:

```bash
python3 web/build_snapshot.py           # real scan → web/data/console.json
python3 -m http.server 8471 -d web      # then open http://127.0.0.1:8471/
```

`build_snapshot.py` runs `lockin.scan_directory` + `egress.estimate` over
`examples/infra` and `examples/billing/egress.csv`. Without the JSON the page
renders the kit's representative figures and labels them as such in the
page meta line.

## Honest scope

Deferred per `docs/adr/001-dossier-not-exit.md`: SHA-256 verified cutover,
CUR/FOCUS-native adapters, multi-repo coverage, automation. The scanner is a
bounded HCL block extractor, not a full parser — `data` blocks, comments and
heredocs are handled; dynamic/meta-argument edge cases are not. Dossier
figures assume a constant egress run-rate (stated in the output).
## Project hygiene

- `CHANGELOG.md` — release notes (current: 0.1.0)
- `CONTRIBUTING.md` — boundaries, verification, moat-register rules
- `SECURITY.md` — private vulnerability reporting
- `LICENSE` — Apache-2.0 for everything outside `ee/`
