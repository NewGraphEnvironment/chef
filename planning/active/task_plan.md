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

1. **#50: only the columns that must narrow may break, and each of those gets a floor.** Every other column keeps its widest word whole, so ids and short columns stop breaking mid-word.
   - Columns are picked one at a time: each time, the one whose breaking saves the most of the page width needed. Picking stops once the header and the widest row fit the text block.
   - The cells of a picked column, header cells included, get the class `chf-kable-break` (its rule is `overflow-wrap: anywhere`) and an inline `min-width`.
   - The floor is about 2.5 em at the table's type size. If every column is picked and the floors still do not fit the text block, the floor shrinks until they do.
   - The table keeps `chf-kable-wrap` as its marker, and the warning stays.
   - Options declined: a floor on every column, with every word still free to break; and a fixed table layout.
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
- [x] #50 unit: the 13-column test table at 11 px in paged output.
  - It picks a strict subset of the columns, and stream crossing id is not among them.
  - Every cell of a picked column, `th` and `td`, carries the class and `min-width`; unpicked cells carry neither.
  - For a table with very many columns, the floors still fit the text block.
- [x] #50 stylesheet: `.chf-kable-wrap` no longer sets `overflow-wrap` on every cell; the rule applies to `chf-kable-break` cells only.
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

## Phase 3: #50, only the columns that must narrow may break

- [ ] `chf_kable_width()` takes the picked columns and the floor. A picked column counts as the floor, or as its widest single character where that is wider.
- [ ] Before the code: a quick print of the long-comment page with the class and floor added by hand, to show that Chrome holds `min-width` on cells beside `overflow-wrap: anywhere` (moved forward by the Plan review).
- [ ] `chf_kable_fit()` picks the columns one at a time as decided: each time the most `page` saved, ties broken by the most `table` saved. It works out the floor in px with `sprintf()`, capped where needed. The cap does not count each column's widest character, the same limit as today's every-cell wrap.
  - It marks the cells of each picked column through the walker, header and body. In a column with `col_width_min`, the floor goes on the header cell only and its body cells take the class alone.
  - It keeps `chf-kable-wrap` on the table, and the warning is reworded: no longer "any word may break".
- [ ] `chf_kable_height()` reads the picked columns and the floor from the `chf-kable-break` header cells of the HTML it is given, in place of `wrap = TRUE/FALSE`, so the picker, the estimate, the tests and the probe cannot drift apart (Plan review). Only picked cells break between characters, and their narrowest width is the floor. In a picked column with `col_width_min`, the body cells keep the caller's floor.
- [ ] `chf_kable.css`: scope `overflow-wrap: anywhere` to `.chf-kable-wrap .chf-kable-break`, with no `+` or `-of-type` in the selector (paged.js rewrites those).
- [ ] roxygen: rewrite the "A table too wide for the page" paragraph to say that only the columns that must narrow break, at a floor. Then run `devtools::document()`.
- [ ] Comments that describe the old every-cell rule (the Plan review's list: `chf_kable.css:9`, `R/chf_kable.R` near `:228`, `:253`, `:290`, `:481`, `:563`, `:600`, `:615`, `:657`, and the test comment near the 12 px print test), and a NEWS.md entry for #41 and #50.

## Phase 4: Check it against Chrome

- [ ] Re-run `research/table-engine/probe_row_height.R`. It reads each column's laid-out width, which shows whether Chrome honours `min-width` on the cells and whether unpicked columns hold their widest word. Update the row-height test's two wrapped-table expectations at 12 px to the new results.
- [ ] Run the print tests: the new done-when test, "the table that hung at 12 px prints", and the tall-row tests.
- [ ] `research/table-engine.md`: add a dated revision note for #50 and #41 with the rule, the numbers measured, and the probe that produced them.

## Phase 5: Upstream draft (kableExtra)

- [ ] Read soul's `research/upstream-projects.md` for kableExtra, adding the homework if there is none. Search kableExtra's open issues for these two failures.
- [ ] Fork `haozhu233/kableExtra` into NewGraphEnvironment. File a fork issue labelled `upstream-draft`, of about 200 words:
  - thanks;
  - a two-line reprex for each failure;
  - the options as we see them;
  - an offer of a pull request;
  - a sentence saying that Claude Code helped.

  Post nothing upstream.

## Owed at the end (reported, done after merge)

- [ ] Close #41, #50 and #54 by hand after the merge (closing keywords do nothing on `scaffold`).
- [ ] The kableExtra report goes upstream only on the owner's word.

## Known limit (from the Plan review)

The pick stops once the header and widest row fit (`page`), the same measure that decides whether a table is wrapped at all. A page of many rows can need more, up to `table`, exactly as for a table chef never wraps (declined at review; see `review-54.md`).

## Validation

- [ ] Tests pass under `devtools::test()`, including the print tests on this Mac.
- [ ] `lintr::lint_package()` shows no new lint against `origin/scaffold`, and `pkgdown::check_pkgdown()` passes.
- [ ] `/code-check` clean (once over the branch, with `/code-check branch`).
- [ ] PWF checkboxes match the landed work.
- [ ] `/planning-archive` on completion, then `/gh-pr-push` into `scaffold`.

How each change is proved:
- **#41:** a test for each failing shape, and byte-for-byte identity with kableExtra's output on a plain table.
- **#50:** the done-when print test, whose premise is asserted and which fails on the `scaffold` code before the change. The column widths Chrome reports in the row-height probe show whether the floor holds.
