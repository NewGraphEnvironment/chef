# Code-check round 3: #47 browser-fit probe

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", and "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers". 17 read, 20 not read.
- code-check-r.md: "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "`tryCatch(warning = )` DISCARDS the value the expression produced", "`on.exit()` at a script's top level never fires", "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete". 6 read, 120 not read.
- code-check-shell.md: 0 read, 72 not read (the diff has no shell).
- code-check-spatial.md: 0 read, 94 not read (nothing spatial).

## Mechanism behind rounds 1 and 2

There are three layouts here: the handler's offscreen clone (header plus one row), chef's R estimate, and the page paged.js prints. The prose keeps taking agreement between two of them, or between two typographies, as agreement with the one it did not look at.

1. **Two lists that agree because they were built the same way.** The handler's offscreen row heights match `results_row_height.csv` to 0 px on all 160 default rows. That is true, and it holds by construction: both lay out the header with one row in a box the text block's width, and the handler's JS was ported from `probe_row_height.R`. That agreement was then read as agreement with paged.js's layout. Round 2 caught it as "matches the printed row". Round 2's fix moved it to "matches what paged.js meets when a row starts a page", which the probe also never observed (finding 2).
2. **Two configurations merged because one pair of columns agrees.** `default` and `a4` have identical width and header columns ("as default"), so their row-height outliers were summarised as one set. Each summary then took one member's property for both: the count (round 2: "157 of 160" for A4, which is 159) and the sign (round 2: "always read low"; now "the rest read high", finding 1). Round 1's "157 of 160, two outliers explained" was the same thing: a set summarised from the members remembered.

The rule is code-check.md "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": a summary over a measurement set has to be executed against each source, not against itself), together with "A proxy is not the property" for strand 1.

## Findings

- **[severity: bug]** issue48.md, "What the probe found", bullet 4, sub-bullet "default and A4": "157 (default) and 159 (A4) of 160 rows within 1 px. The rest read high, by 12.3 px on a 575 px row and by up to 25.4 px on rows over 1,400 px." The CSV disagrees. Under `default`, table 8 row 5 has `browser_row` 1764.09 against `chef_row` 1733.6, so it is +30.49 px: the estimate read **low**, by about 2 lines at 12 px (15.6 px line). It is also the largest gap of the four outlier rows. The four are default −12.31 (t7 r5), −24.90 (t5 r5), +30.49 (t8 r5), and a4 −25.38 (t5 r5). The write-up's own table cell says "+30.5". The sentence swaps round 2's universal ("always read low") for its opposite. The same framing carries into "Decide at the plan gate" 1: "There the estimate read low in every case … At the default typography it read high by up to 25 px on a few rows." That reads as a sign split by typography, but `default` has a row on each side, and the low one is the largest. This matters because choice (a) is argued from the R side over-marking at default. At default it also under-read a 1,764 px row by 2 lines.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/table-engine.md, round 2's new paragraph ("A row measured alone is not the row as printed"), sentence "The measure answers what paged.js meets when a row starts a page with only the header above it, which is where a row too tall to keep whole hangs". Also issue48.md, "Decide at the plan gate" 2: "The handler's measure (a row alone with its header) is exact for what paged.js meets when a row starts a page". Nothing in the probe measured this. The CSV holds only each row's final printed height. paged.js's own code argues against it: pagedown 0.25's `paged.js` (0.1.43) `Layout.renderTo` checks for overflow only after `length >= this.maxChars` characters have been appended. That is `MAX_CHARS_PER_BREAK = 1500` at first and then the running average of characters per page (lines 1212, 1342 and 2780 of `resources/js/paged.js`). So when the check runs, the rows after a page's first row are normally already in it. The printed data for rows that start a page contradicts the plain reading too. Unsplit rows that are first on their page printed more than 1 px taller than measured as follows: default 7 of 21, georgia 5 of 23, lh16 7 of 26, a4 7 of 20. The largest is +153.5 px, 8 lines (lh16, table 6 row 6, first on page 17). The paragraph's own example, table 7 row 5, is first on its page (page 18 under default, page 19 under georgia, and shares page 16 with row 4 under a4), and it printed one line taller. This is the round 2 assumption (offscreen measure = paged.js's layout) moved from "printed" to "met". In #48 it frames gate 2 as if the hang decision itself were exactly captured and only the final height needs a margin. The data shows only that the measure matches #13's offscreen measure. State it as reasoned, not measured, or drop "exact".
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** research/table-engine.md, "Do the browser and the estimate agree?" table, `all3` row-height cell: "up to +1,057.6 px (101 %)". The two numbers come from different rows. +1,057.6 px is table 8 row 5 (3072.00 against 2014.4, which is 52.5 %). 101 % is table 4 row 11 (+49.14 px on a 48.8 px estimate, 100.7 %). The georgia cell beside it, "+594.5 px (42 %) on the long comment", pairs the px and the % of one row (t5 r5, 41.6 %). So a reader takes the all3 long-comment row to be under-read by half again what it was.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** issue48.md, bullet 1: "28 to 43 of 157 unsplit rows per typography printed more than 1 px taller than measured". This covers four typographies. Under `all3` the layout never finished (`layout` = timeout, every `printed_*` NA), so there is no printed height at all for the configuration whose row hung. The write-up names the four (default, georgia, lh16, a4). #48 does not, and gate 2 tells the implementer to size the margin from `printed_row` against `browser_row`, which has no rows for `all3`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/findings.md, the "In the pages, every table lays out at the text block's width…" bullet, "(1,405 px)". No committed file records this. `printed_table_w` leaves out split-row pages by design, and no column holds the width on those pages. The figure also equals default table 5 row 5's measured height (`browser_row` 1404.50), which may mean a height was written as a width. Either record where it was read or drop it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Round 2's fix itself

The new paragraph's numbers hold against the CSV: unsplit 157 per typography (four typographies), more than 1 px taller 43, 29, 28 and 43, maxima +77.96, +93.56, +153.50 and +62.37, about 8 lines at most (7.99, lh16 at 12 px), minimum −14.39, and table 7 row 5 at 574.69 → 586.38 (+1 line under default, georgia and a4, 0 under lh16). The revision note's "up to 8 lines taller" holds. Its causal sentence does not: finding 2. The patched #48 text adds finding 1 (the A4/default merge flipped sign) and finding 4.

## Claims checked and holding

The write-up:
- The header: runs 22:51–23:12 UTC; typographies 22:51:12–22:53:24; hang 23:08:31–23:10:34; warn 23:10:39–23:12:02. Versions match the CSV `versions` column, paged.js v0.1.43, and HeadlessChrome/158 on Mac.
- 160 default rows match `results_row_height.csv` to 0 px on `row_px` and `head_px` (offscreen against offscreen, and worded that way).
- Cell font is "Georgia, Arial, sans-serif" under georgia; 14.4 px line height at 9 px under lh16.
- `@page` 589.25 × 829.25 and 566.94 × 895.77; page area 589.22 × 829.22 and 566.92 × 895.73; within 0.04 px. 41–44 ms.
- Mark: row 9 on page 3 and row 10 on page 4 (control 3/3); `after_tables` TRUE. The committed mark.pdf agrees.
- Warn table: every row matches `results_browser_fit_warn.csv`. The 60.6 s timeout; 8 of 8 for defer, defer_after and reject; `other_n` = 1 in all seven runs. The committed none.pdf and defer.pdf extract to identical text (23 pages).
- Width: default −0.07 to +1.33; whole table −1.02 to −0.58; georgia +18.43 to +42.74 (4.8–6.0 %) and +17.55 to +40.28; lh16 and a4 identical to default.
- Rows: default 157 within 1 px with −12.31, −24.90 and +30.49; georgia 124 within 1 px, 36 taller, max +594.54 (41.6 %); lh16 0 within 1 px, median +10.76 (22 %), max +436.59; a4 159 within 1 px, −25.38 on a 1,848.62 px row; all3 0 within 1 px, median 22.3 %, max +1,057.6.
- Header heights: default +0.90 to +0.99; georgia up to +16.58; lh16 +6.38 to +58.40; all3 up to +115.96. Captions 20.8/20.8, and 25.59 under 1.6.
- At default and a4 the estimate and the browser agree on which tables are too wide (2 and 6) and which rows are too tall (row 5 of tables 5, 6 and 8, by chef's rule `row + head + caption + 8 > h − 3·1.3·px`). Under georgia and lh16 nothing crossed over. Under georgia, table 5 needs 579 of 589.
- all3, table 7 row 5: 905.22 needed against 895.75; estimate 678.9; threshold 860.65. Table 5: 579.08 against 566.93, estimate 547.01. Table 5's widest row is row 5.
- Hang: set "7" timeout; sets "1–6,8" and "5" ok. The rows chef split were too tall in the browser under every typography and printed split wherever layout finished.
- The revision note and Limits bullet are consistent with the data.

#48: the 0 px match, 589.25/566.94, 0.04 px, about 43 ms, 574.69 → 586.38, mark, warning modes, Georgia 4.8–6.0 % and 42 %, lh 22 %, all3 905/896/679 and 579/567/547 all hold. Exceptions are findings 1, 2 and 4.

The comments:
- comment47: 0 px against #13, 0.04 px, 5–6 %, 22 %, and the all3 hang all hold. It does not carry round 2's caveat, but nothing it says is false.
- comment45: 22 % holds.

R/JS headers: the cases, the modes, what is recorded, and `hang` writing one line per set all match the code. The only real silent-failure route is a handler that never registers. It ends in `stop("measured nothing")` in measure mode, and defer, defer_after and reject returning 8 shows it ran in warn mode.

findings.md: the table 7 isolation and one kePrint warning per print hold. The exception is finding 5.

Noted, not findings:
- The write-up gives "whose page the width read-back skips" as the reason table 5's all3 overflow was not read. In fact no printed width was recorded for all3 at all: the full run timed out, and the hang CSV keeps only layout and pages. The conclusion ("was not read") stands.
- The revision note says "hung the print". The probe saw the layout not finish (chromote, no print). That chrome_print would then time out is inferred from its wait on paged.js.
