# Scratch scripts for #75

Kept because findings.md cites them; they were run from the repo root against pages the harness
saves under `research/table-engine/out/web/` (gitignored, so a re-run renders them first).

- `smoke*.Rmd`, `run*.R`: the Phase 0 smoke test (a small lt table, dynamic and baked, web and paged).
- `hang.R` to `hang5.R`, `flat.css`: the print-hang bisection in findings.md. Each takes the
  directory to write into as its argument. `hang4.R` was edited between runs and keeps only its
  last form (wrapper plus one rule at a time); `hang5.R` reads the `pad=1` page as it was before
  `pad=1` gained the header-border rule.
