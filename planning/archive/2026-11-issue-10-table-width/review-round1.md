# Code review, round 1: #10 branch (origin/scaffold...HEAD)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables skipped); the other 24 H3s not read.
- code-check-r.md, by heading: "A replacement function on an `xml_missing` node is a silent no-op"; "Tests that silently do not run"; "`\<` and `\>` are word boundaries in R's default regex"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A library call that dispatches on a global option is not a pure function"; "One very long table cell hangs paged.js". 7 read, 114 not read.
- code-check-shell.md: none read (the diff has no shell), 71 not read.
- code-check-spatial.md: none read (nothing spatial), 94 not read.

## Method

I ran the probes in a detached worktree of HEAD, since removed. They were:

- Chrome 157 through chromote. I opened a real `pagedown::html_paged` page with the default CSS, rendered through pandoc smart, with page scripts off. Each value sat alone in its own column of a one-row kable with an empty header, inside a zero-width box, as `probe_table_width.R` does. I read each `td`'s content width (clientWidth - 2), set it to 16 px Helvetica, and compared it with `chf_unbreakable()` + `chf_text_px()` at 16 px.
- pandoc 3.9.0.2 (`-f markdown -t html`) on a raw HTML table cell.
- `pdf.options()` set before calling `chf_kable_width()`.

## Findings

- **[severity: bug]** R/chf_kable.R:284-302 (`chf_unbreakable()`): ICU's line breaker does not match where Chrome breaks, and it is wrong in both directions. Measured in the pagedown page (content width in px at 16 px, Chrome vs chef):

  | cell | Chrome | chef |
  |---|---|---|
  | `culvert/bridge` | 96 | 51.8 |
  | `and/or` | 45 | 31.1 |
  | `2019-07-09` | 41 | 89.9 |
  | `0.3-0.5m` | 36 | 67.2 |
  | `Chuchinka-Colbourne` | 81 | 84.9 |

  A bare page gives the same: `BC-123` 27.6 vs 58.3, `1-2` 14.2 vs 27.1, `abc/123` 56.9 vs 30.2.

  Chrome does **not** break after a `/`, which ICU does. So any run with a slash is underestimated by up to about half its width. A header such as `upstream/downstream` or `length/width` can then read as fitting when it does not. That is exactly the case the research says hangs `chrome_print()`, and chef neither warns nor adds `chf-kable-wrap`.

  Chrome **does** break after a hyphen before a digit, which ICU does not. So date and range columns are overestimated by about half their width. A table that fits can then be warned about and have its words broken mid-word for nothing.

  The comment at :287-289 ("not inside a date or range (2019-07-09)"), the test at tests/testthat/test-chf_kable.R:327-328 (which pins `"2019-07-09"` as one run) and research/table-engine.md:348 ("but not inside `2019-07-09`") all state the ICU behaviour as Chrome's. planning/active/findings.md also says `and/or` breaks after the slash, which was predicted, not measured.

  Why the 18-row probe agreed to within 4 px: the bundled table has no `/` at all (`grep -c / inst/testdata/pscis_assessments.csv` is 0). Its only date column is wider in its bold header (`assessment`, 68.7 px at 12 px) than in the date (67.4 px), so the date's break never shows.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** R/chf_kable.R:295: the pandoc abbreviation join demands white space or the start of the string before the abbreviation (`(?<![^ \t\n\r\f])`). pandoc's smart extension also joins after punctuation. On a raw HTML cell `Culverts (e.g. Ford) and "Dr. Who" x/Co. y`, pandoc 3.9.0.2 writes `(e.g.<NBSP>Ford)`, `“Dr.<NBSP>Who”` and `x/Co.<NBSP>y`. chef splits all three: `"(e.g."`, `"Ford)"`, `"\"Dr."`, `"Who\""`, `"Co."`, `"y,"`.

  In the pagedown page `(e.g. Ford)` is one 75 px run at 16 px, against chef's 37.7. At 12 px a one-column table with `(e.g. culverts)` reads 51.5 px wide in the estimate against 78.7 px joined. An abbreviation in brackets or quotes is common in free-text comments, so the estimate runs low and misses the warning (in the body that means a row printing past the margin). Nothing in the fixture reaches this: the test at test-chf_kable.R:326-330 has only abbreviations preceded by a space, and the bundled data has no `(e.g.`.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/chf_kable.R:311: `grDevices::pdf(NULL, pointsize = 12)` takes its font family from the session's `pdf.options()`, so the metrics are Helvetica only when nobody has changed that. On the bundled 13-column table at 9 px, `chf_kable_width()[["table"]]` gives:
  - 580.2 by default
  - 531.4 after `pdf.options(family = "Times")`
  - 691.2 after `pdf.options(family = "Courier")`

  A report that sets `pdf.options(family = )` for its figures therefore moves the warning threshold silently, in either direction. That contradicts the comment at :305-306 ("the metrics of Helvetica ... so the result is the same on every machine") and the roxygen ("The estimate uses Helvetica's widths"). Passing `family = "Helvetica"` (and pinning `encoding`) to `pdf()` removes the dependence.
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

- **[severity: fragile]** research/table-engine.md:366 (and planning/active/findings.md:120): "every table that printed cleanly (12 runs)". results_table_width.csv has **14** rows with `print == "ok"`. Their `est_page_px` runs 515.0–562.5, so the range stated is right and only the count is wrong. This is a record error, not a runtime one.
  - **Rule:** none

## Checked and not flagged

- Class insertion over every `<table` tag (kableExtra re-serializes with double quotes; the two-piece caption makes nested tables, and the first table with thead/tbody is the measured one).
- Restoring the graphics device in `on.exit`.
- `sprintf()` for OutDec.
- Option validation in paged output only.
- Header-only widths: 656 px for the table that hung, 464–519 px for those that printed, as research states.
- The test comment's 570 px for 9 columns at NULL (13.33 px): measured 569.9.
- The 80-entry abbreviation list, identical to `pandoc --print-default-data-file abbreviations`.
- `err_px` 2.8–4.0 across all 18 CSV rows.
- 5–12 words past the margin in results_wide_row.csv.
- Both probe scripts' config lookups against results.csv.
- Every package the tests reach is declared.
- Run time: about 1 s for 1,200 rows and 3 s for 2,400, growing faster than linear but fine at report sizes.
