## Outcome

Backlog move 2 (#54) fixed two defects in how wide a `chf_kable()` column may print.

- **#41:** for an HTML table, chef now writes `col_width_min`'s `min-width` itself through a cell walker, `chf_style_cells()`. It writes on the same cells, and the same bytes, as `kableExtra::column_spec()`.
  - So a table with no rows, a caption of several pieces, a row with no cells or a second body takes `col_width_min`. `column_spec()` stops on each of these in kableExtra 1.4.0 and on its `main`; on `main`, the caption case styles nothing.
  - A LaTeX table still goes through `column_spec()`.
- **#50:** a table marked too wide gives every cell a `min-width` of 2.5 em, so no column narrows to a letter on a page of a few long rows. A `col_width_min` column keeps the caller's minimum on its body cells. The height estimate now reads the wrap mark and each cell's own `min-width` from the HTML.

The gate first chose to break only the columns that must narrow. It was built and measured, then dropped at the owner's word once the numbers showed what it cost (below). The kableExtra report is drafted in our fork and has not been sent.

What this research settled is in `research/table-engine.md`, under "Type scale (#46)", revised 2026-11-21.

## Measurement

The 13-column test table at 11 px, printed (rows taller than a page are the estimate's count):

| design | pages | rows taller than a page |
|---|---|---|
| `scaffold`: any word may break in every column | 14 | 0 |
| break only the columns that must narrow (built, dropped) | 44 | 10 |
| floor of 2.5 em on every cell (shipped) | 17 | 0 |

- **Why the pick was so tall:** with the unpicked columns' words kept whole, their minimum widths took 576 of the 589 px. Chrome's automatic layout shares out only what is left over, so the comment column sat near its floor. The estimated total row height was 3.4 times `scaffold`'s, and the floor on every column 1.5 times.
- **Done-when:** the header's printed width per column on the last table page is 17–22 pt with the fix and 5–10 pt on `scaffold`, against a 15 pt threshold. The test still fails on `scaffold`.
- **Chrome holds the floor:** in `probe_row_height.R` at 12 px, the other columns lay out 32–34 px wide (the 30 px floor plus padding), and the header no longer grows with a tall cell (112 px, where it was 206–299). The estimate matches Chrome to about a pixel. The 240 unwrapped rows measure exactly as before.
- **Wrong turns, kept:**
  - A hand-picked two-column break hung `chrome_print()` (120 s timeout): a header with the widest row too wide still hangs.
  - The print test first assumed poppler reads the header cell by cell. It reads a line at a time across the columns, so the words are grouped by horizontal overlap instead.
  - The test's premise (rows 119 and 120 alone on the last page) moved with the fix, as the Plan review warned, and was loosened to "only rows 119 and/or 120".
- **Review:** `/code-check branch` ran five rounds, and rounds 3 and 4 each found a defect inside the previous round's fix:
  - round 1: a style attribute written in capitals or over two lines;
  - round 3: a style with no closing `;`;
  - round 4: the closing check read entity-encoded text.

  It ended on an enumeration of the 26 calls the branch adds over HTML and the 11 agreements on which cells carry a floor (`review-verdict.md`).

## Evidence

- `research/table-engine/results_row_height.csv`, re-run 2026-11-21 15:47 UTC by `research/table-engine/probe_row_height.R`.
- The done-when test: "in a table marked too wide every column stays readable on a page of a few long rows", in `tests/testthat/test-chf_kable.R`.
- Reviews: `review-54.md` (the Plan review) and `review-round*.md`.

## Owed

- Close #41, #50 and #54 by hand after the merge (closing keywords do nothing on `scaffold`).
- The kableExtra report goes upstream only on the owner's word.

Closed by: PR from `54-backlog-move-2-column-widths-col-width-m` into `scaffold` (last reviewed commit ee2e356).
