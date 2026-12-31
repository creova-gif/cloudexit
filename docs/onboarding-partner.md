# Partner onboarding — first dossier in ~15 minutes

Everything runs locally. No cloud credentials, no network calls, nothing
leaves your machine. The output is a markdown dossier (or JSON) where
every number carries a file:line or billing-export evidence pointer.

## 1. Install

```bash
git clone <repo> && cd cloudexit
pip install -e .          # Python 3.11+, single dependency: pydantic
cloudexit --help
```

## 2. Scan your Terraform

```bash
cloudexit audit path/to/your/infra
```

Point it at a directory of `.tf` files (recurses into modules).
Produces a table of proprietary bindings, each with an open equivalent
and `file:line` evidence.

**Scope limits you should know**
- `.tf` files only. `.tf.json` files are disclosed as skipped (different
  grammar, not parsed). tfstate, Pulumi, CloudFormation, Bicep are not
  scanned.
- Resources the analyzer has no verdict for appear as **blind spots** —
  they are disclosed, never silently counted as portable.

## 3. Add your billing export

The estimator reads a CSV with three columns (case-insensitive,
`region` optional, extra columns ignored, UTF-8 BOM tolerated):

```csv
period,egress_gb,egress_cost_usd,region
2026-10,1200,108.40,eu-west-1
```

From AWS Cost Explorer / CUR you do not need to reformat much:
`line_item/`-prefixed headers, ISO dates, and multiple rows per month
are handled — periods truncate to YYYY-MM and rows sharing a period are
summed. You do need to **filter the export to egress usage types**
(`*DataTransfer*`) first, or the cost column includes non-egress spend.
More periods = better mean; two months is the minimum worth presenting.

```bash
cloudexit egress your-billing.csv
```

## 4. Produce the dossier

```bash
cloudexit dossier path/to/infra --csv your-billing.csv --out dossier.md
cloudexit dossier path/to/infra --csv your-billing.csv --json   # machine-readable
```

The dossier is the negotiation artifact: proprietary bindings with
open equivalents, your egress run-rate, and the pre-/post-EU-Data-Act
(Jan 12, 2027) switching-fee estimate.

## 5. Reading the numbers

- **Every figure is answerable.** Ask "where did this come from" and
  the evidence column points to `file:line` or `csv lines N-M`.
- **Blind spots are failures.** "Skipped files" and "no mapping
  verdict" rows mean the audit may be understated — say so in the
  meeting rather than hiding them.
- The savings figure credits the full egress fee line post-Data-Act;
  that is the statute's design, not an estimate we tuned.

## Known gaps (honest list)

- No cloud-provider billing adapters yet — CSV translation is manual.
- Web console (`web/`) is a design-fidelity prototype; only the
  Lock-in Scan screen renders real output.
- Not yet validated on a partner-scale repo — you would be the first;
  that is precisely what we are asking to learn from.
