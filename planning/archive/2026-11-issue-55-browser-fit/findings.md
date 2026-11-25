# Findings — Backlog move 3: fit tables in the paged PDF from the browser's layout (#55)

## Issue context

**If we do it:** chef marks a table too wide and a row too tall in the paged PDF from the layout the browser prints, under whatever font, line height, padding and page the report sets, and warns where it acts. **If we never do:** the fit stays an estimate that misses under another font, a report rule on the cells, or kableExtra's Bootstrap padding, and a row it misses can hang `chrome_print()` or end the PDF at that table.

Backlog move 3 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR into `scaffold`. It waits on move 2, which edits the same files. This is the largest move: the plan is the hard part.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 3, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` folds it into another move.

## Batch 3: Fit from the browser's layout (#48, #40, #45, #51)

**Why together:** #48's paged.js handler measures each table in the browser before pagination. That one measurement is the remedy the other three name: it reads the line height the document sets (#45), the padding kableExtra's Bootstrap stylesheet adds (#51), and the real height of a first row the R estimate misses (#40's second option). One handler and one set of print tests pay for all four.

**Touches:** `inst/chf_kable/chf_kable.js`, `R/chf_kable.R`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`, `research/table-engine.md`

**Decide at the gate:**
- #48's two decisions: what stays in R (keep the R estimate as a floor, drop it, or keep its warnings only), and the margin or what to measure.
- #45: closed 2026-11-21, superseded by #46 (PR #52 merged: chef sets the cells' line height itself) and #48. If the gate keeps the R estimate's warnings, a report rule on the cells stays a stated limit in `?chf_kable`.
- #51: whether the handler's measurement settles it, or chef's stylesheet also sets the padding it estimates.

**Other work:** the pagedown fork holds a draft upstream report about a table whose first row does not fit below its caption (search: open issues in our pagedown fork). It is #34's, not this move's, but the handler this move extends is the same one.

| issue | title |
|---|---|
| #48 | chf_kable(): fit tables in the paged PDF from the browser's layout, with a paged.js handler that warns through chrome_print() |
| #40 | chf_kable(): a first row the height estimate misses, too tall for any page, ends the PDF at that table |
| #45 | chf_kable(): take the paged PDF's line height from chef.line_height, not a fixed 1.3 |
| #51 | chf_kable(): kableExtra's Bootstrap table stylesheet pads cells and captions beyond chef's row-height estimate in the paged PDF |



## Member issues

#48, #40 and #51 are open; #45 was closed 2026-11-21, superseded by #46 and #48. Their bodies and comments were read at the gate (2026-11-22); what bears on the build is in task_plan.md's Context.

## Phase 1: the probe re-run after #46 (2026-11-22)

`research/table-engine/probe_browser_fit.R`, the full seven typographies, on this Mac (pagedown 0.24,
paged.js 0.1.43, kableExtra 1.4.0, bookdown 0.47, headless Chrome). Two new typographies: `bs`
(`kableExtra.html.bsTable = TRUE`, #51) and `cellrule` (a report rule on the cells above chef's,
`line-height: 1.6`).

First run, 21:34–21:39 UTC:

- `lh16` now matches `default` row for row (worst |browser − chef| 30.49 px in both). That confirms
  #46: a line height on the body no longer reaches the table.
- `all3` (now Georgia on A4 in effect) lays out (`ok`). In #47 it hung. Table 5 is still too wide
  in the browser (579.08 px against 566.94), and the estimate reads 547.01 px and does not wrap it.
  That is the width half of the typography fixture, and it needs Georgia.
- `bs` **hangs** (layout timeout at 120 s). Bootstrap's 5 px padding makes tables 1 and 5 too wide
  in the browser (605.42 and 623.72 px against 589.25), and the estimate reads 528.38 and 547.01,
  so neither is wrapped. A header too wide hangs, as in #10. This is #51 reaching a hang, not only
  a taller row.
- `cellrule` was **not valid** in this run: it showed 5 px padding (see the error table). It is
  re-run.
- No row within 10 lines of the page height printed at all, so the run gives no new check of the
  margin. The first-run file had one such row (lh16 table 7 row 5, 753 of 829 px), and it printed
  with no gap.

Second run, after fixing the option leak, 21:39–21:42 UTC (this is the run
`results_browser_fit.csv` now holds):

- `default` to `all3` came out as in the first run.
- `bs` **hangs** again, on tables 1 and 5, too wide (above). Its table 7 row 5 needs 790.68 px
  against a 794.15 px limit, just under.
- `cellrule` lays out. Its table 7 row 5 needs 753.20 px against a 786.05 px limit, printed at
  707.14 px against 707.14 measured: no gap. The 1.6 line height alone does not push that row
  over, so the test fixture lengthens it. With the longest comment twice plus 600 characters, R
  estimates 704 px (it marks at 748), and 1.6 scales that to about 912 px of the page
  (`test-chf_kable.R`, "a row a report's cell rule makes too tall").
- **Margin:** every row within 10 lines of the page that chef did not split printed exactly as
  measured. That is one row per run (cellrule t7 r5 here, lh16 t7 r5 in #47's file), so the
  evidence is thin but points one way. The gap of up to 4–8 lines is on short rows sharing a page
  with many others. The 3-line margin stands (gate decision 2).
- **Typography fixture:** Georgia on A4, table 5 (wrap; skipped without Georgia), and the cell
  rule (split; needs no particular font).

## Restore the defect: each guard against its mutation (2026-11-22, 21:58–22:01 UTC)

In a detached worktree of `dbbaae0` (session scratchpad `wt-mut`, `mutate.py`), one mutation at a
time, each against the tests that guard it:

| mutation | test | result |
|---|---|---|
| no font load before measuring (B1) | a table in a web font | red, 3 failed |
| no floor on the browser's wrap (#50) | a table too wide the estimate misses | red, 5 failed (the readable-columns check) |
| no `padding: 1px` on the paged cells (#51) | the Bootstrap padding test; the 13-column table under Bootstrap | red, 1 and 2 failed |
| no caption padding rule (#51) | the Bootstrap padding test | **green**: the measure was wrong (below) |
| a throw at the top of each table's measure (A5, the failure path) | the R-marked tall row; the 120-row print; a row too tall the estimate misses | the first two green: the print finishes with R's marks. The third times out, as without the handler: a failure leaves the table as R wrote it. |

The caption mutation stayed green because the test's header word, the first "stream" on the page,
is in the caption itself ("PSCIS stream crossing assessments"), so the distance it read was 0 with
Bootstrap and without. Measured by hand: with chef's rule under Bootstrap, the caption sits 21 pt
below the sentence above (21 pt without Bootstrap) and the header 13 pt below the caption. Without
the rule it sits 27 pt below that sentence, and the header 19 pt below the caption. The test now
reads both, the header's word being the first "stream" below the caption.

## S1: the margin's blind spot (2026-11-22, 22:04–22:14 UTC)

Session scratchpad `s1.R`: the 9-column table's first 20 rows at 9 px, row 5 given the longest
comment twice plus 400 or 600 characters (7.9 or 3.9 lines under the threshold alone), with and
without a 50-character word as row 6's stream name. A 60-character word made the table too wide,
so the estimate wrapped it and the case changed. 50 characters keeps the table at 575 of 589 px.

| row 5 alone | no word | word: alone + 3 lines (shipped) | word: + whole-table max | word: + whole table > page |
|---|---|---|---|---|
| 7.9 lines under | prints | timeout 120 s | prints, row 5 marked | prints, row 5 marked |
| 3.9 lines under | prints | timeout 120 s | prints, row 5 marked | prints, row 5 marked |

Both whole-table variants (prototyped in the worktree, never committed) also mark row 119 of the
plain 120-row table at chef's default settings, and row 1 of the headings-open-the-page fixture.
In the full file, the first variant failed those two and the 13-column table under Bootstrap; the
second failed the first two. The owner kept the margin (gate decision 5); filed as #66.

## Time of the browser's measure (2026-11-22)

The session scratchpad's `timing.R` patches a rendered page to time `beforeParsed` with
`performance.now()`; nothing timing-related ships. The 120-row, 13-column table at 9 px (it fits)
took 54.6 ms. At 11 px with `chef.width_paged = 1e5` (wrap found, floor bisected) it took 96 ms.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The probe's `cellrule` run showed Bootstrap's 5 px padding | `options(kableExtra.html.bsTable = TRUE)`, set in the `bs` book's setup chunk, leaked into the next book: every book knits in one R session (`new_session: no`). The setup chunk now sets the option for every typography. |
| The #51 caption-padding guard did not fire on its mutation | The header word the test read ("stream") is also in the caption; it now takes the first one below the caption, and also checks the caption's offset from the sentence above. |
