# Code-check round 1: #3 Quarto/Typst research (diff 9397033..4d28cf2)

## Checklist read

- **code-check.md**: all 14 H3s under `## Mechanisms`, prose only (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Not read: 24.
- **code-check-r.md**: Read-back shape must match write-back shape; `sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent; One very long table cell hangs paged.js, and it presents as a Chrome timeout; `on.exit()` at a script's top level never fires; `tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete; Rscript reads a script as it runs, so never edit a script while a run of it is in flight. Not read: 115.
- **code-check-shell.md**: none read. The diff has no shell code. Not read: 71.
- **code-check-spatial.md**: none read. The diff has no spatial code. Not read: 94.

## Probes run (all read-only, or run in a throwaway worktree)

- I re-ran `check_outputs.R` in a detached worktree of HEAD, with the gitignored `out/web/` copied in. It took 49 s, and both `checks.csv` and `checks_quarto.csv` came out byte-identical to the committed files (`cmp`). So the `norm()` change did not move any of #1's rows, and the Quarto checks reproduce. I removed the worktree afterwards.
- Every count in the write-up was checked against results_quarto.csv and checks_quarto.csv, and these all hold:
  - 103 Typst PDFs, each with caption, cross-references and List of Tables entry; 9 HTML pages
  - 36 unbreakable runs, all with stacked rows
  - 67 breakable runs that printed, none stacked; 63 with 0 rows missing, 4 with wrapped ids
  - in gt and `kable_html`, the header is on every table page
  - up to 37 split rows, and 0 with rows kept whole
  - 5 of 6 timeouts at 7 pt with rows kept whole, and none in the cut300 runs
  - every row of the summary table at default widths
  - `tbl-colwidths` does not change gt or `kable_html` (the PDFs are byte-identical in size)
  - the comment takes 85.9% of the pipe width
  - Quarto 1.8.25, Typst 0.13.0, Pandoc 3.6.3; runs 05:14–05:50 UTC
- The 4 wrapped-id `kable_md` runs still contain all 120 ids as whole words, so "lost no row" in The answer holds.
- processx returns `timeout = TRUE` without raising when `error_on_status = FALSE`, so `run_book.R` handles a timeout correctly without a `tryCatch`.
- No hosts, private paths or private-repo references appear in the added lines.

## Findings

- **[severity: fragile]** research/table-engine/run_quarto.R:137 (and run_book.R:64): `write_row()` reads results_quarto.csv back with `read.csv(na.strings = "NA")` and rewrites it. While every row so far is `ok`, the `message` column is all empty strings, and `read.csv` turns an all-empty column into a logical `NA` column. The next write then keeps those as `NA`. The committed file shows the result: 18 `ok` rows (written 05:14:02 to 05:15:08 UTC, the control row among them) carry `message = NA`, while the other 85 `ok` rows carry `""`. So the same outcome is stored two ways, and anything that tests `message == ""` or `is.na(message)` to find clean runs counts it wrong. The fix is to read with `colClasses = c(message = "character")`.
  - **Rule:** code-check-r.md "Read-back shape must match write-back shape" ; code-check.md "Serialization loses meaning silently"

- **[severity: bug]** research/table-engine.md:152: "A clean render took 2.2–4.3 s". The sentence covers renders "to Typst and to HTML". The Typst range is 2.2–4.3 s, but two HTML renders took longer: `q_gt_cut300` html at 4.7 s and `q_kable_html_cut300` html at 4.4 s. The range for every clean render is 2.2–4.7 s. Either change the number or say "a clean Typst render".
  - **Rule:** none

- **[severity: bug]** research/table-engine.md:155: "Four switches made the grid. All 111 Typst runs are in `results_quarto.csv`." The grid has 110 Typst rows: 108 combinations plus 2 for kableExtra. The 111th is the book's failed Typst render, and the control is a 112th Typst row. The figure is right only if the book counts as part of the grid, and the sentence ties it to the grid.
  - **Rule:** none

- **[severity: bug]** research/table-engine.md:211: "At 9 columns it fits. 3 or 4 words … run up to 12 pt (gt) or 32 pt (`kable_html`) past the margin." This is true only of the runs with rows kept whole: 4 words with full comments, 3 with comments cut to 300. The breakable 9-column runs that let rows split have 5 such words with full comments, gaining `chris_culvert_id:` at 16 pt (gt) and 38 pt (`kable_html`) past the margin (checks_quarto.csv `overflow_words` = 5; measured with pdftools on `q_gt_c9_brk.pdf` and `q_kable_html_c9_brk.pdf`). The sentence needs a "with rows kept whole" scope, or the larger numbers.
  - **Rule:** none

- **[severity: bug]** research/table-engine.md:196: "In all 36 unbreakable runs … The page image shows rows 197380 to 197387, then a black band." That range is the `kable_md` page. In `q_gt.pdf` and `q_kable_html.pdf` only 197380–197385 print on separate lines (6 distinct y values), and the other 114 ids stack at y = 722. In `q_kable_md.pdf`, 8 print separately and 112 stack. Name the path, or say "the first 6 to 8 rows".
  - **Rule:** none

- **[severity: fragile]** research/table-engine/run_book.R:3,17 with book/results.qmd: the header says the book's table path and Typst rules are "the ones the grid settled on". The script actually renders `kable_md` at its default widths with all 13 columns and no rows-whole rule. In the grid, that is the worst breakable configuration: ids wrap and 2,820 words overprint (`q_kable_md_brk`). The write-up's own list says chef needs rows kept whole and set widths for the pipe table. Today's verdict is unaffected, because Quarto 1.8.25 refuses Typst for books, so only the HTML caption and cross-reference were checked. But table-engine.md says "the book case is worth running again" on Quarto 1.9, and re-running `run_book.R` as committed would test a configuration the grid rejected and report it as the grid's choice.
  - **Rule:** none

- **[severity: fragile]** research/table-engine/check_outputs.R:201-202 (same pattern at 194-195 for #1): `sort(list.files(...))` collates by `LC_COLLATE`, and the committed checks_quarto.csv is in en_US order (`q_gt_brk_cwoff.pdf` before `q_gt.pdf`). Under C collation `.` sorts before `_`, so a re-run from a C-locale session (for example `LC_ALL=C Rscript …`) reorders every row of both CSVs. That breaks the "checks.csv stays byte-identical" property the issue relies on, with no change in the data. `sort(method = "radix")` would make the order independent of locale, at the cost of a one-time reorder.
  - **Rule:** code-check-r.md "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"

- **[severity: fragile]** research/table-engine.md:207: "The same `.typ` compiled with automatic widths and the comment given the remainder put 1,853 words past the margin." No committed script or log produced this number. It exists only in planning/active/findings.md:75, from a hand-edited `.typ` compile. It is not contradicted, but it cannot be re-derived from anything committed, unlike every other number in the section. Commit the edited `.typ`, or the one-liner that measured it, beside the harness.
  - **Rule:** none
