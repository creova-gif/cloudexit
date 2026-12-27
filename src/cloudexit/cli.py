"""cloudexit CLI — audit, egress, dossier.

Stdlib argparse only; OSS core must run with zero install beyond pydantic.
"""

from __future__ import annotations

import argparse
import json
import sys

from . import dossier, egress, lockin


def _cmd_audit(args: argparse.Namespace) -> int:
    report = lockin.scan_directory(args.path)
    if args.json:
        sys.stdout.write(
            json.dumps(dossier.scan_dict(report, args.path), indent=2) + "\n"
        )
    else:
        sys.stdout.write(lockin.to_markdown(report, source_label=args.path))
    return 0


def _cmd_egress(args: argparse.Namespace) -> int:
    rows = egress.load_csv(args.csv)
    est = egress.estimate(rows, source_file=args.csv)
    if args.json:
        sys.stdout.write(
            json.dumps(dossier.egress_dict(est, args.csv), indent=2) + "\n"
        )
    else:
        sys.stdout.write(egress.to_markdown(est, source_label=args.csv))
    return 0


def _cmd_dossier(args: argparse.Namespace) -> int:
    if args.json:
        out = json.dumps(dossier.build_dict(args.tf_path, args.csv), indent=2) + "\n"
    else:
        out = dossier.build(args.tf_path, args.csv)
    if args.out:
        with open(args.out, "w", encoding="utf-8") as f:
            f.write(out)
    else:
        sys.stdout.write(out)
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="cloudexit")
    sub = parser.add_subparsers(dest="command", required=True)

    p_audit = sub.add_parser("audit", help="scan Terraform/OpenTofu for proprietary dependencies")
    p_audit.add_argument("path", help="directory containing .tf files")
    p_audit.add_argument("--json", action="store_true",
                         help="emit machine-readable scan output")
    p_audit.set_defaults(func=_cmd_audit)

    p_egress = sub.add_parser("egress", help="egress run-rate from a billing-export CSV")
    p_egress.add_argument("csv", help="CSV with period,egress_gb,egress_cost_usd")
    p_egress.add_argument("--json", action="store_true",
                          help="emit machine-readable estimate output")
    p_egress.set_defaults(func=_cmd_egress)

    p_dossier = sub.add_parser("dossier", help="compose the one-page sample dossier")
    p_dossier.add_argument("tf_path", help="directory containing .tf files")
    p_dossier.add_argument("--csv", help="billing-export CSV", default=None)
    p_dossier.add_argument("--json", action="store_true",
                           help="emit the machine-readable dossier snapshot")
    p_dossier.add_argument("--out", help="write markdown to file instead of stdout", default=None)
    p_dossier.set_defaults(func=_cmd_dossier)

    args = parser.parse_args(argv)
    try:
        return args.func(args)
    except (OSError, ValueError) as e:
        sys.stderr.write(f"cloudexit: error: {e}\n")
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
