# Findings — chf_kable(): a very tall row hangs chrome_print() under the rule that keeps rows whole (#13)

## Issue context

## What

`chf_kable()` keeps each row on one page with `.chf-kable tr { break-inside: avoid; }` (#7). A row that splits across a page loses cells, its id among them, so the rule is needed. But a row too tall to fit hangs `pagedown::chrome_print()` until it times out, where the same table prints in about 3 s without the rule.

`research/table-engine/probe_tall_row.R` (run 2026-11-13, `results_tall_row.csv`) prints 20 rows of the test table the way `chf_kable()` does (HTML kable, 9 px, letter page, 30 mm margins). Row 5's comment is replaced by the table's longest comment (1,495 characters), repeated:

| comment in row 5 | without the rule | with the rule |
|---|---|---|
| 10 characters (control) | ok, 2 pages | ok, 2 pages |
| 1,506 characters | ok, 3 pages, **row 5's id missing** | ok, 3 pages, row 5's id printed |
| 3,002 characters | ok, 4 pages | **timeout** at 90 s |
| 8,986 characters | ok, 7 pages | **timeout** at 90 s |

The hang is inferred to start once a row is taller than the page's text block. No run measured row height. `chf_kable()`'s render test for this case is skipped, pointing here.

## Options

- Keep the rule and warn when a row is likely too tall: an estimate from the longest cell's characters, the column count and the type size, like the width warning in #10. Calibrating it needs a few more runs between 1,506 and 3,002 characters.
- Leave rows likely to be too tall out of the rule (a class on those rows, `break-inside: auto`), so they split and may lose cells but the PDF builds.
- Cut long cells for print and point to the full text elsewhere.

## Done when

- [ ] The test in `tests/testthat/test-chf_kable.R` ("a row taller than a page still prints") runs unskipped and passes, or is replaced by a test of whatever chef does instead.



## Order

Starts once #26 merges: both change `R/chf_kable.R`, and #26 changes the width model that a row-height estimate here would build on. Run the timed probes only while nothing else on the machine prints through Chrome or Quarto (#4's renders, a full `devtools::test()`): contention for the CPU reads as a false timeout at the 90 s cutoff. #12 follows it in the same file.


## Issue comment (2026-11-16)

A data point from #10's probes (`research/table-engine/probe_wide_row.R`, `results_wide_row.csv`, 2026-11-16).

The 120-row test table with 9 columns at 12 px and rows kept whole (`tr { break-inside: avoid; }`) hung `chrome_print()` at its 120 s limit three times out of three, with full comments, even with no change to the data. With comments cut to 300 characters, the same configuration printed in about 4 s. Without the rows-whole rule, the full comments printed too.

So at 12 px with 9 columns, the 1,495-character comment in the narrow comment column already makes a row too tall to keep whole. #1 printed 13 columns at 9 px with rows whole, so the threshold moves with the type size and the column's width, not with the comment's length alone.


## Phase 1: row heights on a page of their own (2026-11-17)

`research/table-engine/probe_row_height.R` → `results_row_height.csv`: the test table's first 20
rows as chf_kable() writes them in the paged PDF, at 9 and 12 px, 13 and 9 columns, row 5's
comment at 0 to 3 copies of the 1,495-character comment; each body row laid out alone with the
header in a 589 px box (the fresh page paged.js tries), page scripts off.

- Line height 1.3 × the type size (pagedown's `html { line-height: 1.3 }`), cell padding 1 px top
  and bottom, border spacing 2 px; the table fills the 589 px text width (kableExtra
  `full_width = TRUE`). A row is lines × line height + 2 px (5 lines at 9 px: 60.5 px; 60.44
  measured).
- Row 5 at one copy (1,495 chars): 726 px at 9 px / 13 columns, which printed whole in #7's
  probe; 891 px at 12 px / 9 columns, which hung in #10's probe. Two copies at 9 px / 13 columns:
  1,404 px, which hung in #7's. The text block is 829 px tall.
- At 12 px with 13 columns chef marks the table too wide (`chf-kable-wrap`, any word may
  break), and the same comment's row is shorter (361 px): words breaking lets the comment
  column take more width.

## Phase 1: the hang threshold, and what a split row prints (2026-11-17)

First run of `probe_tall_row_threshold.R` (9 px, 13 columns, row 5's comment cut to a length;
row height measured alone with the header in Chrome; printed with a 90 s limit), with the split
class as first planned, `break-inside: auto` only:

| chars | row + head px | rows whole | split class (auto only) |
|---|---|---|---|
| 1500 | 764.7 | ok, id printed | ok, **id missing** |
| 1600 | 811.4 | ok, id printed | ok, **id missing** |
| 1650 | 834.8 | **timeout** | ok, **id missing** |
| 1700-2100 | 858-1022 | **timeout** | ok, **id missing** |

- The hang starts between 811 and 835 px of row + header, against a text block of 829.2 px:
  a row hangs once row + header (+ the table's border spacing) is taller than the text block.
  The row heights are Chrome's own, so the threshold is measured apart from chef's text model
  (plan review G1).
- **A row split partway down a page loses its first fragment.** At 1,900 characters the split
  printed page 2 opening with the header and the middle of row 5's comment: the id, the short
  cells and the comment's start never printed. The same happened with no rule at all. With
  `break-before: page` added to the split row it started a fresh page, split across two, and
  printed whole: every id, its own included, and the end marker (three prints by hand, about
  3 s each). So the split class is `break-inside: auto; break-before: page`: a partly empty page
  before a tall row instead of a row that loses its start.

The probe now uses that CSS and adds the tall row as row 1 (with the caption); its re-run
writes `results_tall_row_threshold.csv`.
