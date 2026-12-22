# Plan review of #107 (research harness result files), 2026-12-21

Blockers raised: 0
Owner forks: 1

The one owner fork is the plan's open decision (the six unchecked PDFs); the review raised no other. A `Plan` agent read the plan, the issues and the code, and ran the unchanged checker in a scratch copy, without printing through Chrome.

## Findings and verdicts

1. Gap, folded: `T` for the member check needs `soul_shared.sh` sourced first.
2. Gap, folded: the scratch proofs must copy the edited folder; `git archive HEAD` would test the old script.
3. Gap, folded: the changed-value comparison must handle NA (web rows and wrapped-id rows are full of it).
4. Assumption, folded: `write_row()` re-sorts after it merges (`run_engines.R`), so only its keep idea applies.
5. Ordering, folded: once the script merges, a bad run is not repaired by another. Scratch proofs go first, and a rerun restores the two result files first.
6. Acceptance, folded: the column-mismatch stop, the repeated-`file` stop and the read-nothing case had no check; `checks.csv` has no `is.null(res)` guard today (read in the script).
7. Gap, folded: `keep=` must exist (read in the probe), and the Chrome check needs a command.
8. Acceptance, folded: what to do if the before-fix run is not TRUE, TRUE. The #105 archive's review records that run unfixed as TRUE, TRUE (read there).

Decision 1: the option text said the six rows could be deleted later. Folded: with the PDFs committed, a merge adds them again. The builder's code for (b) and the six names are now in the plan.

## Checked by the review and not re-checked

Each committed result file reads and writes back with identical lines; no re-read value changes; `file` is unique in both.

## Files the plan names

```
research/table-engine/check_outputs.R
research/table-engine/probe_caption_low.R
research/table-engine/probe_typst_columns.R
research/table-engine/run_engines.R
research/table-engine/checks.csv
research/table-engine/checks_quarto.csv
research/table-engine/table.csv
research/table-engine/out
tests/testthat/helper-render.R
```
