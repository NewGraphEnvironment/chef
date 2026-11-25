## Outcome

Probed whether `chf_kable()` could fit tables in the paged PDF from the browser's own layout, and
warn from it, instead of estimating in R. A paged.js `beforeParsed` handler
(`research/table-engine/probe_browser_fit.js`, appended to the book's copy of `chf_kable.js`) lays
each table out offscreen before pagination, reads the `@page` content box, and can set classes that
take effect. A warning it throws outside paged.js's own call (a `setTimeout`, or an unhandled
rejection) reaches R through `pagedown::chrome_print()` without a pagedown change, at print time
rather than in the knit. chef's estimate agrees with the browser at its default typography (letter
and A4) and reads low under Georgia or a 1.6 line height; with all three on A4 a row it missed hung
paged.js's layout. A row measured alone is not the row as printed: beside the other rows on its page
a row printed up to about 8 lines taller, so an implementation still needs a margin or a
page-aware measure. The answers are in `research/table-engine.md`, "Fitting from the browser's
layout (#47)"; the implementation is filed as #48, which also says #45 is not needed for the PDF
once #48 lands (commented on #45).

## Measurement

Pagedown 0.25 (paged.js 0.1.43), bookdown 0.48, headless Chrome 158 on macOS; eight tables of 20
rows under five typographies. Offscreen rows matched #13's `results_row_height.csv` to 0 px on all
160; the `@page` box read 589.25 × 829.25 px (letter) and 566.94 × 895.77 (A4), within 0.04 px of
the laid-out page area; measuring took 41–44 ms. Browser minus estimate: default and A4 widths
within 1.3 px; Georgia widths +4.8–6.0 %; `line-height: 1.6` rows about +22 %. Under `all3`, table 7
row 5 needed 905 px of an 896 px block, estimated 679 px, unmarked; table 7 alone hung the layout
(`results_browser_fit_hang.csv`). Warnings: console 0, sync throw hung the print, deferred throws and
rejections 8 of 8 naming the table, PDF unchanged; kePrint's `$ is not defined` once per print. A
wrong turn kept for the record: round 2's write-up claimed the measure matched the printed row to
0 px (it matched #13's offscreen measure), and round 3's fix claimed it was what paged.js meets when
a row starts a page; both were retracted against the probe's `printed_row` column. Code-check took
five rounds, ended by enumeration (`review-verdict.md`).

## Evidence

`research/table-engine/results_browser_fit*.csv`, `research/table-engine/out/browser_fit/*.pdf`

## Owed

- Close #47 by hand after the PR merges into scaffold.

Closed by: PR into scaffold (opened by /gh-pr-push after this commit)
