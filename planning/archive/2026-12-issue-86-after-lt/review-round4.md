## Checklist read

- index: in full (rule headings and first sentences of all four checklists).
- code-check.md: every H3 under `## Mechanisms` (14, table rows skipped) and "Documentation Staleness"; the other 24 H3s not read in full.
- code-check-r.md: "A `data-raw/` script must load the source tree, ...", "Tests that silently do not run", "testthat counts an uncaught error ...", "A `skip_if_not()` skips only its own `test_that()` block", "`R CMD build` ships every top-level directory ...", "Under `R CMD check`, tests run ...", "chromote waits on a private event loop, ...", "`tempfile()` lives in the session tempdir, ...", "Rscript reads a script as it runs, ...", "`system2(stdout = TRUE)` warns ...", "`Rscript -e` supplies `--args` ...", "`load_all()` refuses ..." (the longer ones cut at 2,500 characters); the other headings not read in full.
- code-check-shell.md: none in full (the diff adds no shell that runs).
- code-check-spatial.md: none in full (the diff touches no spatial code).
- index and diff read from file; changed files read from the worktree at 544c5e1 (research file also against `origin/main` at 9b00b56), not from the bundled `changed` file.

## Findings

- **[severity: fragile]** research/table-engine.md:82 (Print, "lt's own caption is not numbered") - "Written beside the table, ... the caption is numbered, resolves and prints on the first row's page." The original said "the caption is numbered, the cross-reference resolves, and the caption prints ...". Folding the three clauses into one list dropped the second subject, so "resolves" now belongs to the caption. A caption does not resolve, and the measured claim that the cross-reference resolves to a caption written beside the table (`results_lt_caption.csv`) is no longer stated. Fix: "the caption is numbered, the cross-reference resolves, and the caption prints on the first row's page".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:26 (What was rendered) - "(`font = 9`, which kableExtra reads as 9 px; `font_px` in `results.csv` is the size set for the engines under test, which it ignores)". The original ended "and `fpr_kable` ignores it". Moved inside the parenthesis, "it" now follows "which kableExtra reads as 9 px", so it reads as kableExtra ignoring `font_px`. That is false: the harness passes `font_size = font_px` to kableExtra (`table-engine.Rmd:97`). Fix: "which `fpr_kable` ignores".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:105 (Limits, lt's runs) - the original read "lt's runs: one machine, Chrome 158, the same page"; "one machine" is gone. The first Limits bullet says "One machine, one Chrome (157, macOS) ... for the engine runs", which names Chrome 157 and so does not reach lt's runs at 158. No line now limits lt's measurements to one machine. Fix: restore "one machine".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Round 3 fix

Holds. "with the caption from chef, and frozen columns from chef's script measured in a knit and in Shiny" (line 97): the measured clause covers the frozen columns only, as on `origin/main`.

## Merged places in research/table-engine.md

Line numbers are the branch's. "OK" means every qualifier covers what it covered before.

| # | place | verdict |
|---|---|---|
| 1 | L3 Verified line: date note, run dates, no re-run | OK; 2026-11-12, 11-16 and 12-01 match `results.csv` |
| 2 | L3 Produced by: the `(#75)` and "for #79" probe lists and the Shiny CSV addition folded into one lt list | OK; issue tags dropped, none moved; "#79" still tags the findings in the web section |
| 3 | L7 The answer: full-table sentence and the `tr { break-inside: avoid; }` sentence | OK; "it split no rows" has its own subject, so "the only engine" does not reach it |
| 4 | L14 DT paragraph, with "lt as the engine"'s DT sentence | OK |
| 5 | L20 test table sentences | OK |
| 6 | L22, L26 first sentences of What was rendered | OK |
| 7 | L26 `fpr_kable` and `font_px` folded into one parenthesis | finding 2 |
| 8 | L26 two print-time clauses | OK; "#1's" and "lt's" each keep their range |
| 9 | L26 control prints: #1's eleven and #75's twelve into "every control printed (2.8-3.5 s)" | OK; `results.csv` has 23 controls, all ok, 2.8 to 3.5 s, #10's three among them |
| 10 | L58 page images; fixed layout; `overflow-wrap`; web book 44 of 44 | OK |
| 11 | L62-64 gt and kableExtra bullets | OK |
| 12 | L69 lt intro: DT, #75's question and "almost all of chef's code" | not raised: the stated reason for measuring lt changed from "DT is maintenance-only" to lt's one spec, and "swapping only the web engine would save chef little" is gone; the DT reason stands in The answer |
| 13 | L73 four-item engine list into one sentence | OK; `lt_chunkcap` no longer says it has no `lt_header()` (detail dropped, nothing moved) |
| 14 | L75 "as shipped", DOM rows, the dynamic form's build time | OK; "as shipped" is the dynamic form, and `results_lt_paged.csv` stem `lt` has `rows_before` 120 |
| 15 | L77-80 width rules and print spacing | OK |
| 16 | L82 caption written beside the table | finding 1 |
| 17 | L84 four-rule list and the caption rule into one paragraph | OK |
| 18 | L84 harness CSS, handlers not run, moving print, #38 | OK |
| 19 | L88 web intro: `probe_lt_gaps.R` added to "what `chf_dt()` gave" | OK |
| 20 | L89 `OutDec` sub-bullets into one | OK |
| 21 | L91 Shiny bullet and CSV-download bullet | OK; "under both decimal marks" now sits only in the first clause and "(#79)" at the end of both, but `results_lt_shiny.csv` (the #79 run) has both marks for title, filter and download |
| 22 | L92 no Excel or column order, caption beside | OK |
| 23 | L93 text-filter sub-bullets into one paragraph | OK; "(#79; first 40 rows, both `OutDec`)" still heads only #79's results, and the #81 change is tagged on its own |
| 24 | L95 frozen-column sub-bullets into one paragraph | OK; "(the probe measured the column-label row only)" still sits in the spanner clause |
| 25 | L97 Verdict | OK (round 3 fix above); "so the only saving measured is one engine" keeps "measured" |
| 26 | L102-103 Limits, fixed layout and the run that does not fit | OK |
| 27 | L104 invocation lists replaced by `results.csv`'s columns | OK; the columns named exist |
| 28 | L105 lt's runs | finding 3 |
