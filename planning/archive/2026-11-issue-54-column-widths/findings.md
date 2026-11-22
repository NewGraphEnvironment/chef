# Findings — Backlog move 2: column widths, col_width_min on every table and readable columns in a wrapped table (#54)

## Issue context

**If we do it:** `col_width_min` works on every table `chf_kable()` prints, and a table chef marks too wide keeps every column readable on every page. **If we never do:** a table with no rows or a caption of several pieces stops with kableExtra's error when given `col_width_min`, and a wrapped table prints its columns one letter wide on a page of a few long rows.

Backlog move 2 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR into `scaffold`. It waits on PR #52 (#46), which changes `R/chf_kable.R` and `inst/chf_kable/chf_kable.css`.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 2, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` folds it into another move.

## Batch 2: Column widths (#41, #50)

**Why together:** both are about how wide a column may print, and one remedy serves both: a floor under each column. #50's first option is a minimum width on every column of a wrapped table, by CSS or through `col_width_min`; #41 is `col_width_min` failing inside `kableExtra::column_spec()` on two table shapes. One print-test setup (the wrapped 13-column test table, with long rows alone on a page) checks both.

**Touches:** `R/chf_kable.R`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`

**Decide at the gate:**
- #50: a CSS floor on every column of a wrapped table, wrapping only the columns whose words are too wide, or fixed table layout with widths from the estimate.
- #41: skip `column_spec()` where it has nothing to style and apply it to the inner table of a multi-piece caption, or stop with a message naming `col_width_min`. Still reproduces on `scaffold` (2026-11-21): `subscript out of bounds` and `no applicable method for 'nodeset_apply'`.

| issue | title |
|---|---|
| #41 | chf_kable(): col_width_min stops with kableExtra's error on a table with no rows or a caption of several pieces |
| #50 | chf_kable(): in a table marked too wide, a page of a few long rows prints the other columns one letter wide |


## Exploration at the plan gate (2026-11-21)

- kableExtra 1.4.0 is installed and is the latest upstream release; `column_spec(width_min = "1in")` writes `min-width: 1in; ` after the cell's `text-align` in its style attribute, on body cells only (include_thead = FALSE).
- No NewGraphEnvironment fork of kableExtra exists yet.
- At the default paged size (9 px) the 13-column test table needs 545 px and fits; it wraps from about 10 px (600 px) and at 11 px needs 654 px (research/table-engine.md, type scale section).
- `probe_row_height.R` records each column's laid-out width in Chrome, so it can show whether `min-width` on the cells is honoured.
- Two row-height test expectations (tall_tab(1) and tall_tab(3) at 12 px) were measured under the every-cell wrap rule and must be re-measured.

## Phase 1 control run on scaffold code (2026-11-21)

- The full test table at 11 px: 14 pages; the last page holds rows 119 and 120 alone (premise holds on scaffold), and pages 10 to 14 hold no whole id, since ids break mid-number.
- Header extents on that page, in pt: stream crossing id 10, stream name 7, road name 8, assessment date 9, crossing type desc 10, diameter or span 9, length or width 9, outlet drop 5, culvert slope 7, final score 7, barrier result description 10, habitat value desc 9, assessment comment 86. The 15 pt threshold fails every collapsed column.
- The #41 shapes fail inside column_spec() (`subscript out of bounds` first); the identity guard passes on scaffold, as a regression guard should.
- The Plan review (`review-54.md`) was folded into the plan; one finding was disproved by probe (the two-body fixture counts 3 columns).

## #50: the decided pick measured, and the revision (2026-11-21)

- Greedy pick at 11 px: assessment date and assessment comment, page need 576 of 589 px. At 12 px: stream name, assessment date, barrier result description and assessment comment.
- Estimated row heights for the 13-column table (`chf_kable_height()`; rows too tall / row 119 px / sum of rows px):

  | design | 11 px | 12 px |
  |---|---|---|
  | scaffold, every cell breaks | 0 / 302 / 7,090 | 0 / 345 / 8,680 |
  | decided pick | 10 / 2,033 / 24,135 | 12 / 2,358 / 26,542 |
  | floor 2.5 em on every column | 0 / 588 / 10,464 | 1 / 876 / 13,718 |
  | pick to 80% of the text block | 1 / 803 / 12,552 | 1 / 1,000 / 14,842 |

- Printed at 11 px: scaffold 14 pages; decided pick 44 pages; floor on every column 17 pages.
- Why the pick starves the long column: Chrome's automatic layout gives each column at least its minimum width, then shares out what is left over. With the unpicked columns' words whole, the minimums took nearly the whole width.
- The owner chose a floor on every column. In the print, the long-comment pages show every column 4 to 5 characters wide.
- Done-when print test, header extents on the last table page: fix 17 to 22 pt (comment 85); scaffold 5 to 10 pt (comment 86). The threshold is 15 pt.
- The premise moved with the fix, as the review warned. Rows 119 and 120 each sit on a page of their own, so the premise now accepts a last page holding 119, 120 or both, and no other row.
- A manual pick of columns 3 and 11 (the rest whole) hung `chrome_print()`: a header and widest row too wide still hang.

## kableExtra upstream (2026-11-21)

- GitHub `main` (1.4.1.1, 2026-10-25) still stops on no rows, a row with no cells and a second body (`subscript out of bounds`). On a caption of several pieces it no longer errors, but it writes no min-width at all: a silent no-op.
- Related upstream: `#699` (open, `nodeset_apply` on tables with no `thead`) and `#790` (merged, guards a NULL part).
- Draft in our fork's issue `NewGraphEnvironment/kableExtra#1` (label `upstream-draft`). Homework in soul's `research/upstream-projects.md` (73b38536). Nothing posted upstream.
- `NewGraphEnvironment` is a user account, so `gh repo fork --org` fails (HTTP 422); a plain `gh repo fork` makes the fork there.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `strsplit(NULL)` in the height estimate when no cell breaks | Wrapped in `as.character()`; gone once the per-cell flag returned to one `wrap` |
| Print test premise failed on the fix (row 120 alone on the last page) | Premise accepts rows 119 and/or 120 only; band ends at the page's first comment |
| Print test: header words read in order did not spell the labels (`bahocrri...`) | poppler reads a line at a time across the columns; group word boxes by horizontal overlap, then join groups left to right until they spell each label |
