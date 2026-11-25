# Code check, round 1: branch 47-probe-can-chf-kable-fit-tables-from-the vs origin/scaffold (f755751)

## Checklist read

- **code-check.md**: the prose of all 14 H3s under `## Mechanisms`, without their table rows: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Not read: 24 (Rules that stand alone, Security, Spreadsheets and PDFs).
- **code-check-r.md**: `on.exit()` at a script's top level never fires; Reproducibility; `paste()` with a zero-length argument returns length ONE, not zero; One very long table cell hangs paged.js, and it presents as a Chrome timeout; `kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`; `tryCatch(warning = )` DISCARDS the value the expression produced; `tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete; `Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one; `tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one; `sub()` takes one replacement, not one per element. Not read: 116.
- **code-check-shell.md**: none read. The diff has no shell. Not read: 72.
- **code-check-spatial.md**: none read. The diff has no spatial code. Not read: 94.

## What was verified (no finding)

I recomputed these from the committed CSVs and PDFs in R, and they match:
- Every width and whole-table range in the agreement table, per typography: default −0.11 to +1.33 and −1.02 to −0.58; georgia +18.43 to +42.74 (4.85–6.0 %) and +17.55 to +40.28. lh16 and a4 equal default, and all3 equals georgia.
- The lh16 and all3 row medians (+10.76 px, +22.05 % / +22.28 %), their maxima (+436.59 px; +1,057.60 px, 100.7 %), the georgia maximum (+594.54 px, 41.6 %), the a4 single outlier (−25.38 px on 1,848.6 px), and every header range.
- The 0 px match against `results_row_height.csv`, across all 160 default rows (row and header).
- The @page and content-box numbers, the 41–44 ms, the cell font and line-height readbacks, and the caption heights (20.8 px, and 25.59 px under 1.6).
- Every all3 table-7 and table-5 number: 905 = 851.05 + 46.17 + 8; 679; the 861 threshold; 579 vs 567; 547. Also: no other row or table crosses a limit the estimate placed on the other side, and every chef-split row printed split wherever the layout finished.
- The whole warn table, against `results_browser_fit_warn.csv`. Page counts, captions and the rowmark pages (3/3, 3/3, 3/4) were also re-read from the three committed PDFs.

Harness mapping is correct: the table index goes through `in_book[t$table]`, rows through `e$rows[r]` / `e$head[r]`, and printed rows through `tapply` by row name.

## Findings

- **[severity: bug]** research/table-engine.md:370 (the `default` row of the agreement table). The cell reads "157 of 160 rows within 1 px; −24.9 to +30.5 px on the two rows over 1,400 px (2 %)". That leaves three rows outside 1 px, but the cell explains only two. In `results_browser_fit.csv` the third is table 7, row 5 (9 px, 9 columns, comment ×2): browser 574.69 px against an estimate of 587.0, so −12.31 px (−2.1 %) on a row of about 575 px, not one over 1,400. So the default estimate is off by more than 1 px on an ordinary-height row too, and the cell says it is not. The range still covers the value, but the population it is attributed to is wrong.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/table-engine.md:468–470 ("kableExtra's `kePrint.js` raises a warning through the same channel on every page"); planning/active/findings.md:45 repeats it ("Every page of a chef table already raises kePrint's `$ is not defined`"). No committed data supports "on every page". The harness throws the count away: `other <- setdiff(caught, ours)` (probe_browser_fit.R:312) dedups, and the CSV writes `unique(...)` of that (line 325), so `results_browser_fit_warn.csv` holds one kePrint message per run whether R got one or 23. The message's location, `kePrint.js:1:1`, is the script's top-level evaluation, which runs once per document load. The tests' helper says "fpr_kable() pages raise it too", where "pages" means documents. So the claim most likely adds a quantifier nobody measured. It matters for #48: how much noise a report sees beside chef's warnings is one line or one per page.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:263–266 ("Produced by: `probe_browser_fit.R` … `results_browser_fit_hang.csv`"). No code path in probe_browser_fit.R writes `results_browser_fit_hang.csv`. Its columns are `typography, cases, layout, pages, run_utc`, while a `cases=` run writes the full measure layout to `out=` (lines 75–78, 347). So the hang file is a hand summary of three subset runs whose own outputs are not committed. Re-running the named script cannot regenerate it, and the claims "table 7 alone hung; the other seven together, and table 5 alone, laid out" rest on hand-transcribed values only.
  - **Rule:** none
