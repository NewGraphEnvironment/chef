# Findings — Backlog move 14: the research harness's result files (#107)

## Issue context

**If we do it:** re-running the harness's PDF checker on any machine keeps the rows it could not re-check, and the low-caption probe's `again` column says whether the closing sentence printed. **If we never do:** a re-run on a machine without the gitignored inputs silently drops committed evidence, and `again` reads TRUE whenever the probe's prose prints, whatever printed after the table.

Section 18 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 14, and places it nowhere in `planning/backlog.md`.

## Batch 18: the research harness's result files

**Why here:** two one-script fixes in `research/table-engine/`, read by no package code, so one plan, PR and review covers both. `check_outputs.R` rewrites `checks.csv` and `checks_quarto.csv` whole from the files on disk; it merges by the `file` column instead (unique in both files), keeping every row whose input it did not read this run, as `run_engines.R`'s `write_row()` keeps the rows it did not write, and keeping the file's row order. `probe_typst_columns.R` loads `check_outputs.R`'s functions by cutting its source at the first line starting `pdfs <- sort`, so that line stays the start of the file loop. `probe_caption_low.R` sets `again` from any "again" in the pages' text, and its own prose holds "against"; it matches the closing sentence instead, as `rows_split()` in `tests/testthat/helper-render.R` finds "After the table:". The full probe is not re-run: `again` is TRUE in all 49 rows of `results_caption_low.csv`, and no page in `research/` reads the column, there or in the two sibling results files that carry it.

**Touches:** `research/table-engine/check_outputs.R`, `research/table-engine/probe_caption_low.R`; `checks.csv` and `checks_quarto.csv` only if a run is committed.

**Done when:** a run of `check_outputs.R` in a fresh worktree, which has no web pages, keeps the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv`, and reports any re-read row whose values changed rather than committing it silently; one subset run of `probe_caption_low.R` to a temporary file, `none before=3 cases=row1_tall_unmarked,row1`, shows `again` FALSE for `row1_tall_unmarked`, where the closing sentence does not print (TRUE before the fix), and TRUE for `row1`, where it does. That run prints through Chrome, so nothing else on the machine prints through it meanwhile.

**Decided at the gate:** whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv`. Under a merge by key a run adds them unless the code leaves them out on purpose, and six rows added can be removed later. Merging by key rather than refusing to write is the plan's to decide: it is how the harness's other writer already works.

| issue | title |
|---|---|
| #78 | check_outputs.R drops rows from committed checks when their inputs are missing |
| #103 | probe_caption_low.R's again column also matches "against" in the prose |


## Exploration, 2026-12-21

- Scratch run of `check_outputs.R` at 8843a39 (a `git archive` copy of `research/table-engine/`, no `out/web/`): `checks.csv` 166 rows to 74 (98 web rows dropped, 6 added), `checks_quarto.csv` 129 to 116 (13 web rows dropped). No value in any re-read row changed, so the machine's PDF reader reproduces the committed rows. About 50 s.
- The six added rows are `kableExtra_c10`, `kableExtra_cut300_c10`, `kableExtra_cut300_f10_c12`, `kableExtra_cut300_f11_c11`, `kableExtra_f10_c12` and `kableExtra_f11_c11` (`.pdf`), the runs of #10 recorded in `results.csv` and cited in `research/table-pdf-sizing.md`. `ids_missing` is 1 for `cut300_f10_c12` and 2 for `f10_c12`, 0 for the other four; `overflow_words` 0, `caption_num` and `xref_ok` TRUE in all six. `split_rows` uses the harness's rule from before #89, like every other row.
- `checks.csv` is not in sorted order (web rows sit between PDF rows, from rows appended by hand in #75), so a merge that re-sorts would rewrite the file. `checks_quarto.csv` is in the run's order.
- `checks.csv` quotes the header and the `file` column only; a merge must keep that, or every line changes.
- `probe_typst_columns.R` evaluates `check_outputs.R` up to the first line starting `pdfs <- sort`.
- `probe_caption_low.R`: `again` is at the `data.frame()` in `print_one()`. The committed `row1_tall_unmarked` rows are in `results_caption_low_cases.csv` and `results_caption_low_fork.csv`, at `before=` 0, 5 and 13 only; `before=3` has prose holding "against", which is why the unchanged script should read TRUE there (not yet run).
- Neither script is read by package code or tests; `research/` is in `.Rbuildignore`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
