# Code-check round 2: #13 branch diff (a14b181..08376e8)

## Checklist read

- **code-check-r.md** (122 H3): read 36 in full. They were: xml_missing replacement; Tests that silently do not run; testthat counts an uncaught error under `error`; `skip_if_not()` scope; `expect_gt()` takes no `info`; duplicate knitr chunk label; `R CMD build` ships every top-level directory; Base name shadowing; Cross-function consistency for label/string normalization; `$` partial-matches; Inserting a helper between a roxygen block and its function; `nzchar(NA)`; `paste()` zero-length; `strsplit()` trailing empty; Under `R CMD check` tests run against the installed package; `sort()`/`order()` collate; A library call that dispatches on a global option; `vapply(USE.NAMES = FALSE)`; One very long table cell hangs paged.js; `deparse()` re-encodes non-ASCII; `tryCatch(warning = )`; `match()` NA; `expect_message(expr, regexp)` first condition; `expect_false(identical())`; `tolerance` is relative; `[[` on a named atomic; `data.frame()` recycles; `\<` `\>`; testthat failure snapshots; `pkg::` in a test; testthat 3e `expect_message()` returns the condition; `c(name = x)`; `function(...)` mock; `expect_message(regexp = "...$")`; `ifelse()` all-NA; `sub()` takes one replacement. **Not read: 86.**
- **code-check.md** (38 H3): read the prose of all 14 H3s under `## Mechanisms`, skipping table rows and evidence blocks. **Not read: 24** (Rules that stand alone, Security, Spreadsheets and PDFs).
- **code-check-shell.md** (72 H3): none read, since the diff has no shell. **Not read: 72.**
- **code-check-spatial.md** (94 H3): none read, since the diff has no spatial code. **Not read: 94.**

## Findings

- **[severity: bug]** R/chf_kable.R:435-437 with R/chf_kable.R:246. **A table with no body rows now stops the knit in the paged PDF.**
  - When `chf_kable_cells()` finds no body cell, `chf_kable_height()` returns early with `list(head = 0, rows = numeric())`. This happens for a zero-row data frame, a zero-column one, or no cells at all. That early return has no `caption` element.
  - `chf_kable_fit()` then evaluates `c(h$caption, rep(0, length(h$rows) - 1))`, which is `rep(0, -1)`, and that raises `invalid 'times' argument`.
  - Reproduced with `knitr::opts_knit$set(is.paged.js = TRUE); chf_kable(data.frame(a = 1:2, b = c("x","y"))[0, ], caption_text = "Empty")`. It errors at HEAD with `invalid 'times' argument`. In a worktree at the merge-base a14b181, the same call returns the header-only table.
  - So this is a regression from #13. A filter that leaves a report table empty ("no crossings of this type") is ordinary report input. The error message names nothing the caller can act on.
  - The test suite covers the zero-row case only for `chf_kable_width()` (test-chf_kable.R:245, :418). It never covers `chf_kable()` in paged output, so the suite stays green.
  - Fix: return before the height check when there are no body rows (`length(h$rows) == 0`), or give the early return `caption = 0` and build `above` without `rep(..., n - 1)`.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/chf_kable.R:397, 434-450. **With a caption of several pieces, rows are measured at the wrong type size, so a tall row can go unmarked and hang the print.**
  - For a vector `caption_text`, kable() writes the table holding the rows as a second `<table>` placed directly inside the first, which carries the first caption piece and kableExtra's `style="font-size: 9px"`.
  - Chrome's HTML parser does not nest a table there: it closes the outer table and makes the inner one its sibling. I checked with headless Chrome `--dump-dom` on chf_kable(d, caption_text = c("Two","pieces")) in paged mode. The outer table had font size 9px and 0 rows. The table holding the rows had the body's font size and 3 rows, with `BODY` as its parent.
  - So the rows print at the report's body size (10 pt, 13.33 px), not at `font`.
  - `chf_kable_height()` measures them at `font` (9 px by default in paged output). That underestimates every row: more words per line and shorter lines. A row near the threshold, or well past it, can then be estimated under it, stay `break-inside: avoid`, and hang `chrome_print()`, which is the failure #13 exists to stop.
  - The width estimate (#10) already has the same gap, so this is not new in kind. It is new for the height check, which is the guard against the hang.
  - It is reachable only with a caption of several pieces. That is a supported input: the "with no caption the warning still names a table" test passes `c("Part one.", "Part two.")`.
  - The inner caption is likewise set at the body size, not 16 px. That direction errs toward splitting and is harmless.
  - **Rule:** code-check.md "A proxy is not the property"

## Checked and found sound

- Caption lookup. `//caption` over the whole document gets both pieces of a caption of several pieces, and summing them is right, since both print above the rows. The bookdown label `(\#tab:label)` and the plain `(#tab:label)` are both rewritten. An NA caption (no element) and an empty caption (`""`, filtered by `nzchar`) give 0. A factor caption does not matter, because the caption is read from the HTML.
- The caption test (test-chf_kable.R:719) can fail on the defect. Row 1's estimate there is 704 + 37.1 + 8 = 749.1 px against a limit of 793.9 px, so the row fits without the caption. With "Crossings." the caption adds 20.8 px (769.9); with the long caption it adds 83.2 px (832.3), past the limit. Without the caption term the long-caption case would not warn.
- The U+2028 change to `chf_pandoc_text()` cannot move the width model. `chf_kable_width()` reads cells with `br = "\n"`, so U+2028 reaches it only from a literal U+2028 in the data. In the height path, both derived texts now refuse to join across a `<br>`, so they agree.
- Removing the column stretch does not change any row height. When `sum(mx) <= avail`, every cell fits on its own longest line at width `mx`, and it would at any wider width too. When the content exceeds the text width, both versions cap at the text width. Only `table_w` for the caption changes: it narrows, which errs toward splitting, as already accepted. Every measured `table_px` in results_row_height.csv is 589.22, the cap, so the probe neither confirms nor contradicts the claim that the table is as wide as its content. pagedown's default.css sets no table width, and kableExtra 1.4.0 attaches bsTable only under `kableExtra.html.bsTable`.
- `chf_mark_rows()` counts the same rows `chf_kable_cells()` numbers, those of the first tbody at its own level. A body row whose cells all span columns would shift the index, but kable() writes no `colspan` before `chf_kable_fit()` runs.

/Users/airvine/Projects/repo/chef-26/planning/active/review-round2.md

## Triage (session)

- Finding 1 (zero body rows stop the knit): reproduced (`invalid 'times' argument`); it was
  **inside round 1's caption fix** (`rep(0, n - 1)`). Fixed: the early return carries
  `caption = 0` and `chf_kable_fit()` returns before the height check when there are no rows.
- Finding 2 (a caption of several pieces): reproduced in Chrome 157, the cells print at 13.33 px
  with a two-piece caption and 9 px with one. Fixed for the width and the height alike:
  `chf_kable_nested()` detects the lifted table and the fit measures at the body's size, as for
  `font = NULL`. Test: the 9-column table's long row fits at 9 px, not at 13.33 px.

## Enumeration, since a defect was found inside a fix

- **Zero-length and edge inputs** (mechanism: code that assumes a row, a header or a cell): 20
  inputs (no rows, no rows one column, one row, one column, one cell, a tall row, no header,
  all NA, empty strings, `<br>` cells incl. an abbreviation before one, a table in a cell, a
  footnote, `col_width_min` out of range, `width_min` in %, captions of two pieces, NA, a factor,
  NULL and a bookdown label, non-Latin-1 text) × 7 type sizes (9, 12, NULL, "9pt", "12px",
  "0.8em", 40) through `chf_kable()` in paged output: 140 calls, 7 errors, all the
  `col_width_min = c(0, 99, NA)` input at every size, raised in `kableExtra::column_spec()` before
  the fit and identical on origin/scaffold (pre-existing; filed as #33). Direct calls on edge HTML (an
  empty table, header only, body only): no error.
- **Type-size sites** (mechanism: code that assumes the cells print at `font`): the width and the
  height measure at `px`, which `chf_kable_nested()` switches to the body's size; the margin is
  three lines of `px`; the caption a fixed 16 px (kableExtra's `font-size: initial`); the header
  inherits the table's size. A report stylesheet changing the table's size is the documented limit
  beside the line height.
