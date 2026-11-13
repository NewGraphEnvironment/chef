# Plan review — #7 (Plan agent, spawned 2026-11-13T17:42:46Z)

The reviewer's findings, each with how it was verified and what was done. The reviewer read the
plan and the code as it stood mid-Phase 2; it ran short Rscript checks and no renders.

## Blockers

**B1. Without `format`, the `chf-kable` class never reaches the page.** In a knit `kable()`
with no format writes a pipe table. `kable_styling()` rebuilds it through `md_table_parser()`,
which restores the chunk label (that, not `label = NA`, is how `fpr_kable()` gets its number)
and drops `table.attr`.
- Verified: render_book probe. With no format and `label = NA` the caption is numbered and
  `class="chf-kable"` is absent. With `format = "html"` and the chunk label the caption is
  numbered once and the class is present, with `footnote()` and `scroll_box()` too.
- Done: `chf_kable()` writes HTML with knitr's chunk label. An inner helper lets a caller's
  `format` or `table.attr` override and keeps the class. Unit tests cover the label and class
  in a bookdown knit and a caller's `table.attr`.

**B2. An id count cannot see split rows.** #1's runs without the rule had 0 ids missing and 10
split rows.
- Verified against checks.csv (`fpr_kable_noscroll.pdf`, `kableExtra_f9.pdf`).
- Done: `rows_split()` ported from `check_outputs.R` into the test helper. The 120-row test
  asserts 0 split. The pre-commit revert drops the stylesheet and must turn it red.

## Gaps

- **G1, cached chunks lose the stylesheet.** Done: documented in `@details`. No report caches
  (reviewer's grep).
- **G2, `new_session: yes`.** Not done. No local `_bookdown.yml` uses it, and the test would
  need the installed package.
- **G3, `format` or `table.attr` in `...` collide; `$` partial-matches `format.args`.** Done:
  the inner helper takes both as formals, and no `$` is used.
- **G4, leaving the pipe round trip changes `escape = FALSE` and `|` in cells.** Accepted:
  `escape = FALSE` now passes HTML through, as `kable()` documents. Noted in NEWS.
- **G5, the formals test must not call fpr.** Already hard-coded.
- **G6, the render document.** Already written by the test, with data from `system.file()`. A
  book through `render_book`, as the reports do, not #1's single page.
- **G7, the `scroll = TRUE` message lands in the document unless `message = FALSE`.**
  Documented in `@details`.
- **G8, the web render test asked for Chrome.** Done: `skip_without_render()` plus xml2.

## Ordering

- **O1, the tall-row test is a measurement after Phase 2.** Done: measured after the fix
  (`research/table-engine/probe_tall_row.R`).
- **O2, file the List of Tables issue before citing it.** Done: #12, cited in `@details`.
- **O3, the revert checks belong before the commit.** Done in Phase 2.

## Assumptions

- **A1, scoping by class.** Reasoned, not measured. The 120-row render with the class reads 0
  split, which measures it. The scoping departs from the issue's global `tr`; it goes in the
  PR body.
- **A2, Chrome in CI.** This is the first `chrome_print()` in CI. A sandbox failure would
  error, not skip. Watch the PR's run.
- **A3, timeouts are bounded by `chrome_print(timeout = 120)`.** Kept.
- **A4, forcing HTML.** Documented.

## Scope

- **S1, the forwarder (Done-when 4) waits for chef to go public.** Goes in the PR body, and #7
  stays open until the owner accepts the split.
- **S2, the `inst/testdata` copy of `table.csv`.** Identical, with md5 checked by
  `data-raw/testdata_pscis.R`.
- **S3, the font fallback.** Recorded at the gate.
- **S4, comments quoting ids.** None do, so the id count cannot be fooled.
