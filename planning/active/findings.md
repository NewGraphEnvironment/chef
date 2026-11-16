# Findings — Warn in chf_kable() when a table is too wide for the paged PDF (#10)

## Issue context

## Question

How can `chf_kable()` tell, before printing, that a table is likely too wide for the paged PDF's text block, and what should it do then?

## Why

In #1 the 13-column test table at 9 pt hung `chrome_print()` until it timed out, in kableExtra and flextable; with fewer columns or smaller type it printed. That a table wider than the page triggers the hang is inferred, not measured, and Typst (#3) showed the same table does not fit there either. No measure of "likely too wide" was tested.

## Method

- [ ] Measure each column's narrowest width (its longest unbreakable word at the table's type size) and compare the sum with the text width, over #1's configurations that hung and printed
- [ ] Choose the response: a warning, and whether to fall back to `overflow-wrap: anywhere`, which kept the build from hanging but broke ids, stream names and roads mid-letter

## Done when

`chf_kable()` warns on the configurations that hung and stays quiet on those that printed, and `research/table-engine.md` records the measure.

(No comments on the issue at 2026-11-15.)

## #1's plain-layout kableExtra outcomes (`research/table-engine/results.csv`)

"9 pt" in #1 is 12 px (the engines under test); `fpr_kable` and `font=9` runs are 9 px.

| configuration | full comments | cut 300 |
|---|---|---|
| 13 columns, 12 px | timeout | timeout |
| 9 columns (first 8 + comment), 12 px | ok, 22 pp | ok, 17 pp |
| 13 columns, 9 px | ok, 18 pp | ok, 15 pp |
| 13 columns, 9 px, rows whole | ok, 18 pp | ok, 15 pp |
| `fpr_kable(scroll = FALSE)` (9 px) | ok, 18 pp | ok, 15 pp |

The test page lowercases the column names and turns `_` into spaces, so no header is one long
token. `chf_kable()`'s paged default is 9 px (`chf_font()`), the size that printed.

## Planning estimate (Helvetica AFM via `grDevices::pdf(NULL)`, words split on whitespace)

Sum of each column's widest word, header included, full comments: 13 col / 12 px 735 px;
9 col / 12 px 570 px; 13 col / 9 px 490 px. Text width 589 px. With a guessed 10 px padding per
column the 9 px case reads 620 px, above 589, though it printed, so padding must be measured.
Widest columns at 12 px: road name 119 px (a 19-character road name), assessment comment 103 px.

## Phase 1: Chrome's narrowest width (`probe_table_width.R`, `results_table_width.csv`)

Chrome 157 headless via chromote 0.5.1, page scripts disabled (no paged.js), each table moved into
a zero-width box. Text width 589.2 px (8.5 in − 2 × 30 mm).

| configuration | #1 print | Chrome min-content, full / cut 300 |
|---|---|---|
| 13 col, 12 px | timeout | 751.6 / 741.7 |
| 9 col, 12 px | ok | 556.9 / 546.9 |
| 13 col, 9 px (plain, rows whole, `fpr_kable(scroll = FALSE)`) | ok | 577.3 / 569.8 |

**The inference in #1 holds**: every configuration that hung is over 589 px, every one that
printed is under. The margin on the printed side is thin: 12 px (2%) for 13 columns at 9 px,
`chf_kable()`'s own paged default.

What sets the width, each checked in Chrome:

- **Per column**: its widest unbreakable run + the cell's padding (1 px each side, the browser
  default; no stylesheet sets it), and 2 px `border-spacing` (browser default, `border-collapse:
  separate`) between and outside columns: `sum(col) + 2 * (ncol + 1)` = the table's width exactly.
- **Headers are bold** (`th`): "assessment" bold at 12 px is 68.7 px against 64.0 regular.
- **Chrome breaks after a hyphen followed by a letter** (`Chuchinka-Colbourne`, road name column
  62.7 px, not 119; `boulder-dominated`). Dates and ranges (`2019-07-09`, `0.3-0.5m`) stay whole.
- **pandoc's `smart` extension writes a non-breaking space (U+00A0) after an abbreviation in
  its list** (`Ltd.`, `e.g.`, `Inc.`, … 87 entries, `pandoc --print-default-data-file abbreviations`,
  pandoc 3.9.0.2), even inside the kable's raw HTML, because pandoc parses markdown in HTML
  blocks. So `Ltd. Electrofishing` is one 95 px run in the page while the R data has a plain
  space: the comment column is 97.4 px, not the 88.7 of its widest word. The rendered page has
  7 such spaces (6 × `e.g. Ford`, 1 × `Ltd. Electrofishing`).
- pagedown's CSS sets `hyphens: auto`, but the page has no `lang`, so Chrome hyphenates nothing.
  With `lang="en"` it would (`boulder-dominated` 27 px), making the table narrower than estimated:
  the estimate errs toward warning.
- **Text scales linearly in Chrome** (`assessment` 64.03 px at 12, 48.03 at 9). R's
  `par(ps = )` rounds the point size down to a whole number (6.75 → 6), which made the planning
  estimate at 9 px 11% short; measure at a fixed size and scale with `cex`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `Rscript -e '...'` with `"\\s+"`: R read `'\s'` as an unrecognized escape | `[[:space:]]+` |
| Planning estimate at 9 px 60 px short of Chrome | `par(ps = 6.75)` is 6 pt; scale with `cex` from a whole size |
| Comment column 9 px wider than any word or pair | pandoc's non-breaking space after `Ltd.`, found by bisecting the cell in Chrome |
