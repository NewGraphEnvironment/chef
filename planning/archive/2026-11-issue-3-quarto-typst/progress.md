# Progress — Test Quarto with Typst as the print path for a long, wide table (#3)

## Session 2026-11-12

- Plan-mode exploration — phases approved by user
- Created branch `3-test-quarto-with-typst-as-the-print-path` off origin/1-pick-the-table-engine-render-one-long-ta (stacked on PR #2, decided at the gate)
- Scaffolded PWF baseline from issue #3 with approved phases
- Next: start Phase 1

## Session 2026-11-13

- Phase 1: `table-engine.qmd` and `run_quarto.R`; smoke runs on kable_md, kable_html, gt
- Phase 2: `check_outputs.R` writes `checks_quarto.csv` with `ids_stacked` and `words_overlap`; checks.csv re-run unchanged (git diff clean)
- Path change: kableExtra refused in Typst (prefer-html markdown-only), `kable_html` added
- Next: full grid (Phase 3)
- Phase 3: grid 05:14–05:45 UTC, 111 Typst + 8 HTML; checks; probe of auto column widths; page images read
- Phase 4: book refused for Typst by Quarto 1.8.25; Quarto 1.9 supports it (blog read); follow-up #4 filed
- Phase 5: Typst section and verdict in research/table-engine.md; issue #3 body ticked with Result; R CMD build ships no research/ (0 matches in tarball)
- Next: /code-check branch (base: origin/1-pick-the-table-engine-render-one-long-ta), archive, PR
- /code-check branch: 3 rounds (8, 4, 4 findings, all fixed) and an enumeration (review-enumeration.md); round 2 found a defect inside round 1's probe fix
- Next: /planning-archive, PR against PR #2's branch
