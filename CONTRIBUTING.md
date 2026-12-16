# Contributing

## Ground rules

- `src/cloudexit/` (Apache-2.0) must run standalone — never import `ee/`
  unconditionally; optional enterprise hooks go through a guarded `ImportError`.
- `ee/` is commercially licensed; do not copy its contents into `src/`.
- Record major architecture decisions as ADRs in `docs/adr/` (copy
  `docs/adr/000-template.md`).
- Update `docs/strategy/moat_register.yaml` and `TASKS.md` when a capability
  or maturity gate advances — never inflate an `M0–M6` gate without
  reproducible evidence.
- Benchmark results must carry a tier tag (`synthetic`, `laboratory`,
  `pilot`, `production`) per `docs/evaluation/EVALUATION_METHODOLOGY.md`.
  Never present synthetic results as production proof.

## Verify

```bash
pytest                                  # with ee/ present
mv ee /tmp/ee && pytest; mv /tmp/ee ee  # with ee/ absent (must also pass)
python3 benchmarks/run_benchmarks.py    # invariant gate >=99%
```

## Security

Report vulnerabilities privately per `SECURITY.md`; do not open public issues.
