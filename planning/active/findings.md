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

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `Rscript -e '...'` with `"\\s+"`: R read `'\s'` as an unrecognized escape | `[[:space:]]+` |
