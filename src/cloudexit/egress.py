"""Egress run-rate model from a cloud billing export.

Takes a CSV of monthly egress rows (period,egress_gb,egress_cost_usd[,region])
and produces the two numbers an EDA negotiation needs: the annualized
egress fee run-rate today, and what the EU Data Act's ban on switching/
egress charges (in force 2027-01-12) does to it.

The model is deliberately simple and says so: constant run-rate, no growth,
no reserved-capacity effects. Every number in the output carries a pointer
to the rows it came from so it survives a "where did this come from"
question in a steering meeting.
"""

from __future__ import annotations

import csv
import io
import math
import re
from pathlib import Path

from pydantic import BaseModel, ConfigDict, Field

DATA_ACT_EFFECTIVE = "2027-01-12"  # EU Data Act switching-charge ban applies


class EgressRow(BaseModel):
    model_config = ConfigDict(frozen=True)
    period: str  # YYYY-MM
    egress_gb: float
    egress_cost_usd: float
    region: str = ""
    source_row: int = 0  # 1-based line in the input file


class EgressEstimate(BaseModel):
    rows: list[EgressRow] = Field(default_factory=list)
    monthly_cost_mean_usd: float = 0.0
    monthly_gb_mean: float = 0.0
    annualized_cost_usd: float = 0.0
    post_act_annual_cost_usd: float = 0.0
    projected_annual_savings_usd: float = 0.0
    months_observed: int = 0
    source_file: str = "<unknown>"

    @property
    def evidence(self) -> str:
        first = self.rows[0].source_row if self.rows else 0
        last = self.rows[-1].source_row if self.rows else 0
        return f"{self.source_file} lines {first}-{last} ({self.months_observed} periods)"


_PERIOD = re.compile(r"\d{4}-(0[1-9]|1[0-2])")


def _to_period(value: str | None, *, field: str, source: Path, row: int) -> str:
    raw = (value or "").strip()[:7]
    if not _PERIOD.fullmatch(raw):
        raise ValueError(
            f"{source} line {row}: non-month '{field}' value {(value or '').strip()!r}"
        )
    return raw


def _to_float(value: str | None, *, field: str, source: Path, row: int) -> float:
    raw = (value or "").strip()
    if not raw:
        raise ValueError(f"{source} line {row}: missing required value '{field}'")
    try:
        parsed = float(raw.replace(",", "").replace("$", ""))
    except ValueError:
        raise ValueError(
            f"{source} line {row}: non-numeric '{field}' value {raw!r}"
        ) from None
    if not math.isfinite(parsed):
        raise ValueError(
            f"{source} line {row}: non-finite '{field}' value {raw!r}"
        )
    return parsed


def load_csv(path: str | Path) -> list[EgressRow]:
    """Load a billing-export CSV.

    Accepted columns (case-insensitive; CUR-style `line_item/` prefixes are
    stripped): a period column (YYYY-MM or an ISO date truncated to YYYY-MM),
    an egress-GB column, a cost column, region (optional). Extra columns are
    ignored. Rows sharing a period are summed — raw per-service or per-line-item
    exports do not need pre-aggregation. Filter the export to egress usage
    types before loading, or the cost column will include non-egress spend.
    """
    p = Path(path)
    text = p.read_text(encoding="utf-8-sig")  # tolerate BOM from Excel exports
    reader = csv.DictReader(io.StringIO(text))
    if reader.fieldnames is None:
        return []
    # normalize: lowercase, take the last /-segment (CUR: line_item/UnblendedCost)
    lower = {name.lower().rsplit("/", 1)[-1].strip(): name for name in reader.fieldnames}
    col = lambda *names: next((lower[n] for n in names if n in lower), None)
    period_col = col("period", "month", "billing_period", "usagestartdate",
                     "billingperiodstartdate")
    gb_col = col("egress_gb", "gb", "data_transfer_gb", "usage_gb",
                 "usagequantity")
    cost_col = col("egress_cost_usd", "cost", "cost_usd", "egress_usd",
                   "unblendedcost")
    region_col = col("region")
    if not (period_col and gb_col and cost_col):
        raise ValueError(
            f"{p}: need columns period, egress_gb, egress_cost_usd "
            f"(got {reader.fieldnames})"
        )
    by_period: dict[str, EgressRow] = {}
    for i, rec in enumerate(reader, start=2):  # line 1 is the header
        period = _to_period(rec.get(period_col), field=period_col, source=p, row=i)
        gb = _to_float(rec.get(gb_col), field=gb_col, source=p, row=i)
        cost = _to_float(rec.get(cost_col), field=cost_col, source=p, row=i)
        region = (rec.get(region_col) or "").strip() if region_col else ""
        prev = by_period.get(period)
        if prev is None:
            by_period[period] = EgressRow(
                period=period, egress_gb=gb, egress_cost_usd=cost,
                region=region, source_row=i,
            )
        else:
            by_period[period] = EgressRow(
                period=period,
                egress_gb=prev.egress_gb + gb,
                egress_cost_usd=prev.egress_cost_usd + cost,
                region=prev.region or region,
                source_row=prev.source_row,
            )
    return list(by_period.values())


def estimate(rows: list[EgressRow], source_file: str = "<unknown>") -> EgressEstimate:
    if not rows:
        return EgressEstimate(source_file=source_file)
    rows = sorted(rows, key=lambda r: r.period)
    n = len(rows)
    mean_cost = sum(r.egress_cost_usd for r in rows) / n
    mean_gb = sum(r.egress_gb for r in rows) / n
    annual = mean_cost * 12
    # Post-Act: switching/egress charges are prohibited. Savings = the
    # egress fee line itself. Compute cost conservatively unchanged and
    # credit the full egress line as recoverable.
    return EgressEstimate(
        rows=rows,
        monthly_cost_mean_usd=round(mean_cost, 2),
        monthly_gb_mean=round(mean_gb, 2),
        annualized_cost_usd=round(annual, 2),
        post_act_annual_cost_usd=0.0,
        projected_annual_savings_usd=round(annual, 2),
        months_observed=n,
        source_file=source_file,
    )


def to_markdown(est: EgressEstimate, source_label: str) -> str:
    rows = [
        f"# Egress run-rate — {source_label}",
        "",
        f"Periods observed: {est.months_observed} "
        f"({est.rows[0].period}..{est.rows[-1].period})" if est.rows else "No data",
        "",
        "| Metric | Value | Evidence |",
        "|--------|-------|----------|",
        f"| Monthly egress volume (mean) | {est.monthly_gb_mean:,.0f} GB | {est.evidence} |",
        f"| Monthly egress cost (mean) | ${est.monthly_cost_mean_usd:,.2f} | {est.evidence} |",
        f"| Annualized egress fees (today) | ${est.annualized_cost_usd:,.2f} | mean × 12 |",
        f"| Post-Data-Act annual egress cost | ${est.post_act_annual_cost_usd:,.2f} | EU Data Act effective {DATA_ACT_EFFECTIVE} |",
        f"| Projected annual savings (post-Act) | ${est.projected_annual_savings_usd:,.2f} | egress line removed |",
        "",
        "_Assumption: constant run-rate; no growth, reserved capacity, or "
        "commit-discount effects._",
    ]
    return "\n".join(rows) + "\n"
