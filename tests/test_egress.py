import pytest

from cloudexit import egress


CSV = """period,egress_gb,egress_cost_usd,region
2026-09,1000,90.00,eu-west-1
2026-10,1200,108.00,eu-west-1
2026-11,1400,126.00,eu-west-1
"""


def test_estimate_run_rate(tmp_path):
    f = tmp_path / "billing.csv"
    f.write_text(CSV)
    rows = egress.load_csv(f)
    est = egress.estimate(rows, source_file=str(f))
    assert est.months_observed == 3
    assert est.monthly_gb_mean == pytest.approx(1200.0)
    assert est.monthly_cost_mean_usd == pytest.approx(108.0)
    assert est.annualized_cost_usd == pytest.approx(1296.0)
    assert est.post_act_annual_cost_usd == 0.0
    assert est.projected_annual_savings_usd == pytest.approx(1296.0)


def test_evidence_points_at_source_rows(tmp_path):
    f = tmp_path / "billing.csv"
    f.write_text(CSV)
    est = egress.estimate(egress.load_csv(f), source_file=str(f))
    assert "lines 2-4" in est.evidence
    assert "3 periods" in est.evidence


def test_rows_sorted_by_period(tmp_path):
    f = tmp_path / "billing.csv"
    f.write_text(
        "period,egress_gb,egress_cost_usd\n2026-11,1400,126\n2026-09,1000,90\n"
    )
    est = egress.estimate(egress.load_csv(f), source_file=str(f))
    assert est.rows[0].period == "2026-09"


def test_cur_shaped_csv_loads_and_groups(tmp_path):
    # A minimum CUR slice: line_item/ prefixed headers, ISO timestamps,
    # multiple line items per month — loaded without hand-aggregation.
    f = tmp_path / "cur.csv"
    f.write_text(
        "line_item/UsageStartDate,line_item/UsageType,"
        "line_item/UsageQuantity,line_item/UnblendedCost,product/region\n"
        "2026-10-01T00:00:00Z,EU-DataTransfer-Out-Bytes,700,63.00,eu-west-1\n"
        "2026-10-01T00:00:00Z,EU-DataTransfer-Regional-Bytes,500,45.00,eu-west-1\n"
        "2026-11-01T00:00:00Z,EU-DataTransfer-Out-Bytes,1400,126.00,eu-west-1\n"
    )
    rows = egress.load_csv(f)
    est = egress.estimate(rows, source_file=str(f))
    assert est.months_observed == 2
    assert est.rows[0].period == "2026-10"
    assert est.rows[0].egress_gb == pytest.approx(1200.0)
    assert est.rows[0].egress_cost_usd == pytest.approx(108.0)


def test_period_must_be_a_month(tmp_path):
    f = tmp_path / "bad_period.csv"
    f.write_text("period,egress_gb,egress_cost_usd\nQ4-2026,100,9.0\n")
    with pytest.raises(ValueError, match="non-month"):
        egress.load_csv(f)


def test_missing_columns_raise(tmp_path):
    f = tmp_path / "bad.csv"
    f.write_text("foo,bar\n1,2\n")
    with pytest.raises(ValueError, match="egress_gb"):
        egress.load_csv(f)


def test_bom_prefixed_csv_loads(tmp_path):
    # Excel-generated billing exports commonly carry a UTF-8 BOM.
    f = tmp_path / "bom.csv"
    f.write_text("\ufeffperiod,egress_gb,egress_cost_usd\n2026-09,1000,90.00\n")
    rows = egress.load_csv(f)
    assert len(rows) == 1
    assert rows[0].period == "2026-09"


def test_empty_csv(tmp_path):
    f = tmp_path / "empty.csv"
    f.write_text("period,egress_gb,egress_cost_usd\n")
    est = egress.estimate(egress.load_csv(f), source_file=str(f))
    assert est.months_observed == 0
    assert est.annualized_cost_usd == 0.0


def test_markdown_mentions_data_act(tmp_path):
    f = tmp_path / "billing.csv"
    f.write_text(CSV)
    est = egress.estimate(egress.load_csv(f), source_file=str(f))
    md = egress.to_markdown(est, source_label=str(f))
    assert "2027-01-12" in md
    assert "$1,296.00" in md
    assert "constant run-rate" in md  # assumption is stated, not hidden
