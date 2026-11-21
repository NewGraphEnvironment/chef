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

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Print test: header words read in order did not spell the labels (`bahocrri...`) | poppler reads a line at a time across the columns; group word boxes by horizontal overlap, then join groups left to right until they spell each label |
