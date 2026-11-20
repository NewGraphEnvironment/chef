# Code check, round 2 (#47)

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped. Rules that stand alone, Security, Spreadsheets and PDFs: 0 read (no heading names a tool or shape this diff uses); 20 not read.
- code-check-r.md: read "One very long table cell hangs paged.js, and it presents as a Chrome timeout"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`tryCatch(warning = )` DISCARDS the value the expression produced"; "`on.exit()` at a script's top level never fires"; "A library call that dispatches on a global option is not a pure function". 120 not read.
- code-check-shell.md: 0 read (no shell in the diff); 72 not read.
- code-check-spatial.md: 0 read (no spatial code); 94 not read.

## Round 1's fixes

- `other_n`: correct. `other` now keeps repeats (`caught[!grepl(...)]`), `caught` gets one entry per
  `warning()` call through `withCallingHandlers` + `muffleWarning`, and pagedown's `print_page()`
  raises one `warning()` per `Runtime.exceptionThrown` event, so `other_n = 1` in all seven rows
  supports "once per print" in the write-up and findings.md.
- `hang` mode: correct. The loop runs at top level, so `in_book <- ...` rebinds the global that
  `render_book()` and `measure_one()` (`i <- in_book[t$table]`) read at call time; nothing after the
  loop reads `in_book`; the top-level `stopifnot` still sees all eight tables; with no words and no
  `cases=`, `full` is TRUE and the output is `results_browser_fit_hang.csv`. The CSV (7 timeout, 1-6+8
  ok 27 pages, 5 ok 9 pages; 7's stamp 120 s after the first) matches the write-up.
- Default row of the agreement table: −12.3 px (2.1 %) on the 574.69 px row (table 7), −24.9 and
  +30.5 px on the two rows over 1,400 px: all match the CSV. The georgia cell (124 within 1 px, the
  other 36 taller, min difference −0.06 px) matches.

## Findings

- **[severity: bug]** GitHub #48, "Decide at the plan gate" item 2 (and the write-up's framing at research/table-engine.md:432–437, "the row's height, as on a page of its own" / "A paged.js handler can measure the real layout", line 89) — #48 says "A measured row matched the printed one to 0 px, so the handler may need a smaller margin, or none." The committed `results_browser_fit.csv` says the opposite. What matched to 0 px was the offscreen measure against `probe_row_height.R`'s, which was also offscreen (research/table-engine.md:437). The probe's own printed read-back (`printed_row`, on rows paged.js did not split) differs from `browser_row` by up to 78.0 px under default, 93.6 under georgia, 153.5 under lh16 and 62.4 under a4, in both directions (−14.4 to +153.5). The cause: on a printed page a table at the text block's width shares its columns with the other rows on that page, but the measure lays out the header with one row alone. The row the hang depends on shows it. Table 7's row 5 printed exactly one line taller than measured under every typography that printed it (default 574.69 → 586.38, georgia 621.44 → 633.12, a4 633.12 → 644.81). A handler built with "a smaller margin, or none" on that premise would keep whole a row it measured just under the text block that prints over it, which is the hang #48 exists to remove. The write-up never compares the measured row with the printed one, though the probe header (probe_browser_fit.R:28–29, 194–195) says it records the row as printed for that comparison. So the one number the probe collected on this question went unreported, and the issue states the reverse.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Verification that reads its own output"

- **[severity: fragile]** GitHub #48, "What the probe found" and gate item 1 — two claims go wider than the CSV and the write-up's scoped wording. (1) "default and A4: … 157 of 160 rows within 1 px": A4 has 159 (research/table-engine.md:490). (2) "The probe found the estimate always read low, so (a) only adds marks": under default and A4 the estimate read *high*, on rows by 24.9 px (table 5), 12.3 px (table 7) and 25.4 px (A4, table 5), and on whole-table width by 0.6–1.0 px. The write-up confines "under-reads in every case here" to the other font and line height (line 499). The gate choice rests on that claim. Under (a) the R classes are a floor the handler cannot lift, so where the estimate reads high, R can split a row the browser would keep. That did not happen here, because every R split (row 5 of tables 5, 6, 8) was also too tall in the browser. But "always read low" is not what was measured.
  - **Rule:** code-check.md "The probe is broken before the world is"

## Checked and holding

Every other number in the new section against the CSVs: widths (−0.11 to +1.33; +18.43 to +42.74,
4.8–6.0 %), whole table (−1.02 to −0.58; +17.55 to +40.28), lh16 median +10.76 px / 22 %, max +436.59,
header +6.38 to +58.4, all3 max +1,057.6 (100.7 %) and header +115.96, captions 20.8 / 25.59, `@page`
589.25 × 829.25 and 566.94 × 895.77 vs content 589.22 × 829.22 and 566.92 × 895.73, 41–44 ms,
default rows = results_row_height.csv to 0 px on all 160 (merged on font, ncol, reps, row), table 7
row 5 under all3 905 px (851.05 + 46.17 + 8) vs 679 (633.8 + 37.1 + 8) vs the 861 px threshold
(895.75 − 3·1.3·9), table 5 579.08 vs 547.01 vs 566.94, the warn table, mark rows 9/10 on pages 3/4.
Table numbering (`in_book[t$table]`) and the row tags (`data-chef-row` set on the same `rowsOf()` the
measure walks) line up. One small imprecision, not a finding: the write-up gives the `hang` runs as
23:08–23:11, but the last stamp in results_browser_fit_hang.csv is 23:10:34. The warn runs start
after it, so the runs did not overlap.
