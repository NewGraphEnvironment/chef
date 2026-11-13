# Task: chf_kable(): the print table on kableExtra, replacing fpr_kable() (#7)

`chf_kable()` is the print table: kableExtra, for the paged PDF and the web book. It replaces `fpr::fpr_kable()`, and fpr keeps a forwarder that warns once and calls it.

## Context

Reports print tables through `fpr::fpr_kable()`. It adds a scroll box by default, and in the paged PDF that box clips a table to its first 10 rows and drops the other rows without a warning (110 of 120 in `research/table-engine.md`). It also reads a global `font_set` (fpr#129). `chf_kable()` takes `fpr_kable()`'s arguments, by name and in order, and makes the choices those calls now make by hand into defaults:

- no scroll box in print;
- rows kept whole across pages;
- a type size for each output, through `chf_font()`.

It builds on `chf_output()` (#6, already on `scaffold`).

## Decided at the gate

- **An explicit `scroll = TRUE` in paged output is ignored, with a message** that names the caption. The owner chose this on 2026-11-13, from two options.
- **The branch is cut from `origin/scaffold` and the PR goes into `scaffold`, not `main`.** `main` holds only the initial commit. PRs #2, #5 and #11 all merged into `scaffold`, the integration branch (r-packages.md, "Branching for SRED"). This adapts planning-init step 5, which cuts from the default branch.
- **The CSS rule that keeps rows whole is scoped to chef's tables** (`.chf-kable tr { break-inside: avoid; }`), not to every `tr` on the page. A report's other tables keep today's behaviour. The PDF row-count test guards that the scoped rule still works. (Mechanism, decided by the agent.)
- **The CSS is delivered as a stylesheet**, an `htmltools::htmlDependency` registered with `knitr::knit_meta_add()`. Inline `style` on each row was not used: paged.js reads break rules from stylesheets, and the stylesheet form is the one #1 measured.
- **`chf_font()` falls back to 9 for paged output and 11 for the web when the options are unset.** These are the reports' current `font_set` values, so a report can move to chef before it sets the options. Shiny takes the web size.
- **`chf_kable()` writes HTML with knitr's chunk label** (corrected 2026-11-13 from the gate's `label = NA`, by the Plan review's B1 and render_book probes). `format = "html"` with `label = NA` left the caption unnumbered (`??`). No `format` numbered it, through a pipe table that `kable_styling()` rebuilds with the chunk label, but that rebuild drops `table.attr` and with it the `chf-kable` class. `format = "html"` with the chunk label numbers once and keeps the class. A caller's `format` or `table.attr` in `...` still wins, and the class is kept (`review-plan.md`).
- **`scroll` keeps `fpr_kable()`'s `identical(scroll, TRUE)` reading** for anything that is not `NULL`. Existing calls (`scroll = F`, `scroll = gitbook_on`) behave as they do now.
- **The fpr forwarder issue is not filed in this PR.** fpr is public and chef is private. A public issue cannot point to a private repo, and an fpr forwarder cannot depend on a package its users cannot install. It is owed for when chef goes public (below).

## Phase 1: Test data and failing tests

- [x] Copy `research/table-engine/table.csv` to `inst/testdata/pscis_assessments.csv` (27 kB). Add `data-raw/testdata_pscis.R`, which copies it and names `make_table.R` as its producer, and `inst/testdata/README.md` with the source and the Open Government Licence – British Columbia attribution.
- [x] Move `skip_without_render()` from `test-chf_output.R` into `tests/testthat/helper-render.R`, so both test files share it. Add `skip_if_not_installed("pdftools")`, and a skip when `pagedown::find_chrome()` errors, to a print-specific skip.
- [x] `tests/testthat/test-chf_font.R`:
  - the option for each output (mock `chf_output()`);
  - the fallback to 9 or 11 when unset;
  - Shiny takes the web size.
- [x] `tests/testthat/test-chf_kable.R`, unit tests (mock `chf_output()`):
  - The formals equal `fpr_kable()`'s names, in order.
  - `scroll = NULL`: a scroll box on the web, none in paged output.
  - `scroll = FALSE`: none anywhere.
  - `scroll = TRUE`: a box on the web; in paged output none, plus the message.
  - `scroll = gitbook_on` behaves for both values.
  - The caption text, `footnote_text`, `col_width_min`/`width_min` and `...` reach the output.
  - The table carries the `chf-kable` class.
  - The dependency is registered in `knit_meta`.
  - The font size comes from `chf_font()` when `font` is not given.
- [x] Render tests:
  - The 120-row table through `pagedown::html_paged` and `chrome_print()` (letter page, 30 mm margins, as #1). Read the PDF with `pdftools`. Every one of the 120 ids is present, the caption is numbered, and both cross-references resolve.
  - The same document through `bookdown::gitbook`: the caption is numbered and the cross-references resolve.
- [x] A render test with one row taller than a page (research "Limits"). It must print within `chrome_print()`'s timeout, and that row's id must be in the PDF. This is a measurement. If it hangs or loses the row, the test is marked `skip()` with the reason, the result goes into `research/table-engine.md` "Limits", and a chef issue is filed. *Result:* rows of 3,002 and 8,986 characters hang `chrome_print()` with the rule and print without it; at 1,506 the rule is what keeps the row's id (`research/table-engine/probe_tall_row.R`). Test skipped, pointing to #13.

## Phase 2: Implement

- [x] `R/chf_font.R`: `chf_font()` returns `getOption("chef.font_paged", 9)` when `chf_output() == "paged"`, and `getOption("chef.font_web", 11)` otherwise. It has roxygen and a runnable example.
- [x] `inst/css/chf_kable.css` carries `.chf-kable tr { break-inside: avoid; }`. An internal `chf_kable_dependency()` (htmltools) serves it.
- [x] `R/chf_kable.R`: `chf_kable(dat, caption_text = "", font = chf_font(), footnote_text = NULL, scroll = NULL, scroll_box_height = "500px", col_width_min = NULL, width_min = "1.0in", ...)`. Its body follows `fpr_kable()`'s:
  - `kable(format = "html", caption, booktabs = TRUE, table.attr = 'class="chf-kable"', ...)` with the chunk label (corrected from `label = NA`, see "Decided at the gate"), where a caller's `format` or `table.attr` wins and the class is kept;
  - `kable_styling(c("condensed", "responsive"), full_width = TRUE, font_size = font)`;
  - `footnote(symbol = )`;
  - `column_spec(width_min = )`;
  - the scroll rule above;
  - `knitr::knit_meta_add()` of the dependency.

  The roxygen `@details` names the List of Tables limit (fpr#71). A runnable example reads `head()` of the bundled CSV.
- [x] `DESCRIPTION`: `kableExtra` and `htmltools` in `Imports` (`knitr` is already there), and `pdftools` in `Suggests`. Update `dev/dev.R` step 7 to match.
- [x] `devtools::document()`; all tests pass; `lintr::lint_package()` is clean; `pkgdown::check_pkgdown()`. *(`check_pkgdown()` stops on `url: ~`, which was there before this branch while Pages is off; there is no reference index, so new exports are not an error.)*
- [x] Revert checks (Plan review B2, O3): with the stylesheet dropped, the 120-row test reads 9 split rows and every id present; with `fpr_kable()`'s scroll rule, ids go missing. The file was restored byte for byte (`cmp`) after each. The 120-row test also asserts 0 split rows (`rows_split()`, ported from `check_outputs.R`).

## Phase 3: Record and file

- [x] `NEWS.md`: one line for `chf_kable()` and `chf_font()`.
- [x] `research/table-engine.md`:
  - a dated revision note on what `chf_kable()` ships (the scoped rule, `scroll`);
  - the result of the tall-row measurement, in "Limits".
- [x] File a chef issue (#12): the List of Tables is empty for raw-HTML tables in every engine. fpr#71 moves here as a known limit, `loft.lua` reads only pandoc tables, and the issue says what a fix would take.
- [x] File the tall-row hang (#13), from Phase 1's measurement.

## Owed at the end (reported, done after merge)

- [ ] When chef is public, file fpr's forwarder issue. `fpr_kable()` would warn once and call `chef::chf_kable()`. The issue closes fpr#96 and fpr#129, and moves fpr#71 to chef. It is #7's fourth "Done when" box, which stays open until then.
- [ ] Close #7 by hand after the merge into `scaffold`, because closing keywords act only on the default branch. #6 is still open for the same reason.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`): plan review, then 3 rounds; round 1 one bug, round 2 Clean with a note fixed, round 3 three edges in the B1 helper and the caption message, ended by enumeration (19 places, `review-round3.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **Scroll, font, caption and arguments:** unit tests with `chf_output()` mocked to each value.
- **No rows lost in print:** the render test counts all 120 ids in the PDF that `chrome_print()` writes. The CSS is not taken as proof.
- **Numbering:** the caption number and both cross-references are read from the PDF text and from the gitbook HTML.
- **The guard fires:** before committing, the scroll rule is reverted to `fpr_kable()`'s (a box in paged output), and the id count must go red.
- **R CMD check:** `devtools::check()` before the PR. The render tests skip without Chrome or pdftools, so the CI log's skip count shows whether they ran there.
