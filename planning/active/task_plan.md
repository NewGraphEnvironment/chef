# Task: Backlog move 2: column widths, col_width_min on every table and readable columns in a wrapped table (#54)

**If we do it:** `col_width_min` works on every table `chf_kable()` prints, and a table chef marks too wide keeps every column readable on every page. **If we never do:** a table with no rows or a caption of several pieces stops with kableExtra's error when given `col_width_min`, and a wrapped table prints its columns one letter wide on a page of a few long rows.

Batch 2 of `planning/backlog.md`, column widths: #41 and #50. One PR into `scaffold`.

## Context

- **#41**: `col_width_min` stops inside `kableExtra::column_spec()` on a table with no rows (`subscript out of bounds`) and on a caption of several pieces (`nodeset_apply` on NULL). Two `escape = FALSE` shapes fail the same way: a body row with no cells, and a cell that writes `</tbody><tbody>`. These are defects in kableExtra 1.4.0, which is still the latest release (checked 2026-11-21).
- **#50**: when chef marks a table `chf-kable-wrap`, its rule `overflow-wrap: anywhere` covers every cell, so every column can narrow to one character. paged.js lays out each page's rows on their own, so on a page of a few long-comment rows the other columns print one or two letters wide (the 13-column table at 11 px).

The `scaffold` code this touches:
- `chf_kable()` calls `column_spec()` at `R/chf_kable.R:201`.
- `chf_kable_fit()` (`:297`) adds the wrap class through `chf_table_class()`.
- `chf_kable_width()` (`:483`) and `chf_kable_height()` (`:570`, with its `wrap` argument) make the size estimates.
- `chf_mark_rows()` (`:414`) is the regex tag walker; it skips tables nested inside a cell.
- The wrap rule is in `inst/chf_kable/chf_kable.css:11`.

## Decided at the gate

Decided by the owner on 2026-11-21, by AskUserQuestion at `/planning-init 54`.

1. **#50: a floor of 2.5 em on every cell of a table marked too wide** (owner, 2026-11-21, revised mid-run).
   - Every word may still break, as before, and every cell carries an inline `min-width` of 2.5 em at the table's type size, header included. If the floors do not fit the text block, the floor narrows until they do.
   - In a column given `col_width_min`, the floor goes on the header cell only, so the caller's minimum is its body cells' only one.
   - The gate first chose "break only the columns that must narrow, with a floor on those". It was built, and then dropped once measured: with the other columns kept whole, their minimums filled 576 of 589 px at 11 px. The picked comment column was left near its floor, and the 13-column table printed 44 pages, against 14 on `scaffold`, with 10 rows taller than a page.
   - The owner was asked again with the estimates (floor on every column 1.5x, room-for-prose 1.8x, decided pick 3.4x) and chose a floor on every column. That option prints 17 pages.

2. **#41: chef writes `min-width` itself for an HTML table.**
   - It goes into the style of the body cells at the `col_width_min` columns of the table that holds the rows, as the same string kableExtra writes: `min-width: <width_min>; `.
   - Rows with no cells are skipped, and every top-level `<tbody>` is styled. A LaTeX table still goes through `column_spec()`.
   - The kableExtra report is drafted in an issue on a new fork in our org, labelled `upstream-draft`. Nothing is posted upstream without the owner's word.
   - Option declined: stopping with a message.

## Phase 1: Failing tests first

- [x] #41: `chf_kable(..., col_width_min = )` returns without error, with `min-width` on the right cells, for each failing shape:
  - zero rows;
  - `caption_text = c("a", "b")`, where the inner table's cells are styled;
  - an `escape = FALSE` body row with no cells;
  - an `escape = FALSE` cell that writes `</tbody><tbody>`.
- [x] #41: chef's own `min-width` output is identical to the HTML of `kableExtra::column_spec(width_min = )` (the regression guard for existing callers), on a plain table and on a table with a footnote, row names, a list-marker cell and a cell with no style (the last two added by the Plan review).
- [x] #50 unit tests, written for the pick and rewritten when the floor replaced it in Phase 3:
  - every header and body cell of the 13-column table at 11 px carries the 2.5 em floor, and the floors fit;
  - for a table with very many columns, the floor narrows until it fits;
  - a `col_width_min` column keeps the caller's minimum on its body cells.
- [x] #50 stylesheet: the every-cell `overflow-wrap` rule stays (the class-scoped rule went with the pick).
- [x] #50 print test, the issue's done-when. Print the 13-column table at 11 px with two long-comment rows alone on its last page.
  - First assert the premise: of all the rows, only those two have their comment's opening words on the last table page. Ids break mid-number on `scaffold`, so they cannot carry the premise (Plan review).
  - Then take the header's word boxes on that page, from the top margin down to the first comment's opening word. Assign them to the 13 labels in reading order, asserting that their text joins to the labels'. Expect each label's extent to be at least a threshold in pt, set between the widest collapsed group measured on `scaffold` and the floor (15 pt to start).
- [x] Run the new tests against unchanged `scaffold` code and confirm each fails for the reported reason (proof that the guard fires).

## Phase 2: #41, chef styles the min-width cells

- [x] A cell-styling walker, generalised from `chf_mark_rows()`, that adds a style, a class or both to the cells at the given columns. It:
  - works in the table that holds the rows, starting from that table's first `<thead>` or `<tbody>`;
  - skips tables nested inside a cell, and the footer;
  - counts columns by element position, as `column_spec()`, `chf_kable_ncol()` and `chf_kable_cells()` do, and styles whatever element sits there (changed by the Plan review: the plan first counted `colspan`);
  - resets the count at each `<tr>` and `<tbody>`;
  - styles body rows only, or header and body rows, as asked;
  - escapes `width_min` for the attribute, and gives a cell with no style a `style` attribute of its own, as `column_spec()` does.
- [x] `chf_kable()`: an HTML table uses the walker in place of `column_spec()`; a LaTeX table keeps `column_spec()`.
- [x] Update the comments on `chf_check_col_width_min()` and `chf_kable_ncol()` that cite `column_spec()` failing (#41). The check's bounds stay as they are.

## Phase 3: #50, a floor under every column

- [x] Chrome probe before the code. Two hand-picked columns breaking, with the rest whole, hung `chrome_print()` (timeout at 120 s): the header and widest row did not fit. So the pick has to come from the estimate.
- [x] `chf_kable_width()` takes the broken columns and a floor (`chf_kable_min_widths()`, `chf_width_need()`), so the estimate can measure the floor.
- [x] Built the greedy pick (`chf_kable_pick()`) as decided, measured it (44 pages at 11 px), took the revision to the owner, and replaced it with `chf_kable_floor()`: 2.5 em, narrowed only where it does not fit.
- [x] `chf_kable_fit()` writes the floor on every cell (header cells always; body cells except `col_width_min` columns), formatted with `sprintf()`, and keeps `chf-kable-wrap` and its warning.
- [x] `chf_kable_height()` reads the wrap mark and each cell's own `min-width` from the HTML it is given, in place of the `wrap =` argument.
- [x] `chf_kable.css`: the every-cell `overflow-wrap` rule stays, so the footer and spanning cells still break; its comment names the floor.
- [x] roxygen "A table too wide for the page" paragraph, `devtools::document()`, comments, and NEWS.md entries for #41 and #50.

## Phase 4: Check it against Chrome

- [x] Re-run `research/table-engine/probe_row_height.R`. It reads each column's laid-out width, which shows whether Chrome honours `min-width` on the cells and whether unpicked columns hold their widest word. Update the row-height test's two wrapped-table expectations at 12 px to the new results.
- [x] Run the print tests: the new done-when test, "the table that hung at 12 px prints", and the tall-row tests.
- [x] `research/table-engine.md`: add a dated revision note for #50 and #41 with the rule, the numbers measured, and the probe that produced them.

## Phase 5: Upstream draft (kableExtra)

- [x] Read soul's `research/upstream-projects.md` for kableExtra, adding the homework if there is none. Search kableExtra's open issues for these two failures.
- [x] Fork `haozhu233/kableExtra` into NewGraphEnvironment. File a fork issue labelled `upstream-draft`, of about 200 words:
  - thanks;
  - a two-line reprex for each failure;
  - the options as we see them;
  - an offer of a pull request;
  - a sentence saying that Claude Code helped.

  Post nothing upstream.

## Owed at the end (reported, done after merge)

- [ ] Close #41, #50 and #54 by hand after the merge (closing keywords do nothing on `scaffold`).
- [ ] The kableExtra report goes upstream only on the owner's word.

## Validation

- [x] Tests pass under `devtools::test()`, including the print tests on this Mac.
- [x] `lintr::lint_package()` shows no new lint against `origin/scaffold` (none on either). `pkgdown::check_pkgdown()` stops the same way on `scaffold` ("url is missing" in `_pkgdown.yml`, Pages off while private), and this branch adds no export.
- [x] `/code-check branch`: 5 rounds, ended on an enumeration (`review-verdict.md`); rounds 3 and 4 each found a defect inside the previous fix.
- [x] PWF checkboxes match the landed work.
- [ ] `/planning-archive` on completion, then `/gh-pr-push` into `scaffold`.

How each change is proved:
- **#41:** a test for each failing shape, and byte-for-byte identity with kableExtra's output on a plain table.
- **#50:** the done-when print test, whose premise is asserted and which fails on the `scaffold` code before the change. The column widths Chrome reports in the row-height probe show whether the floor holds.
