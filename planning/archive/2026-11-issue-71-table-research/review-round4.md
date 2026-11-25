# Review round 4 (fresh reader): enumeration of run/artifact provenance in the five table-engine research files

Branch `71-backlog-move-7-consolidate-the-table-eng`, read at `02ed9ee`. All CSV and script work was done by reading `git show <rev>:<path>` into a Python scratch process outside the repo (nothing written to the tree except this file). `planning/active/review-round*.md` was not read.

## Checklist read

Headings read from `/tmp/codecheck.nNeNas/code-check.md`: "A proxy is not the property", "Verification that reads its own output", "One fact derived twice", "A guard's scope, escape hatches, and remedies" (plus the "Written data outlives the fix" and "Serialization loses meaning silently" mechanisms, because the mechanism here is a re-run file read as if it were the first run).

## Mechanism

A figure is taken from artifact A (a CSV before it was re-run, a probe under the previous typography or Quarto, a review note in `planning/archive/`) and shown beside a sentence whose run label, or whose neighbouring figures, belong to artifact B. Round 3 fixed the cases it saw by writing "first run" / "re-run" into the text. The remaining defects are the places where that labelling was extended by one clause too far (a range stated for the re-run that is computed over a different set of typographies than the first-run range beside it), where a claim about the re-run still says "not read" although the re-run file carries the column, and where a number rests on no committed artifact at all so no reader can say which run it is.

## Enumeration

### 1. Every data file cited by name in the five files, versions in git, verdict

Revisions counted with `git log --oneline -- <csv>`. "HEAD" = the file as checked out. Figures were re-derived from HEAD and from each older revision and compared.

| csv | cited in | revs | which version do the prose figures come from | named in prose? | verdict |
|---|---|---|---|---|---|
| checks_quarto.csv | quarto-typst | 6 (2a100ad, 4da2cdb, 720a588, 638d1d7 = 1.8.25; f52d126, 283b186 = 1.10.19) | table, bullets and book numbers: HEAD (283b186, 1.10.19); comparison clauses: 638d1d7 (1.8.25) | yes, both ("Quarto 1.10.19", "compare_quarto.R 638d1d7") | all 12 table rows re-derived, all match. 638d1d7 has no `words_below` column; the "1.8.25 PDFs: 79 and 104 words below" claim rests on the PDFs at 638d1d7 re-read in a scratch copy (archive findings), not on a committed CSV; the text says "the 1.8.25 PDFs", so it is not misattributed |
| results_quarto.csv | quarto-typst | 3 (2a100ad, 4da2cdb = 1.8.25; f52d126 = 1.10.19) | HEAD (1.10.19) for render times and counts; 1.8.25 only for "5 of the 6 hung" | yes | 5 timeouts of the 6 full-comment 7 pt kept-whole runs on 1.8.25 confirmed (gt x2, kable_html x2, kable_md cwoff); 1.10.19 all six print, 30 pages (15 for kable_md default) confirmed. Render-time ranges: Typst 2.5-4.8 s excluding the failed juice run (2.1 s); "3.6-4.3 s to HTML" holds only if the five juice HTML runs (3.8-4.6) are excluded, which the text does not say (not a defect: "grid render" reads as the non-juice grid) |
| results_page_layout.csv | paged-breaks | 5 (101d384, 35eedd8, 626feec, 826472d, 3e4b685) | HEAD (3e4b685). 626feec and earlier differ in h1_chef, h1_chef_noavoid, h1_chef_nocap, late1_400_word (pages 5 vs 6, blank pages 1 vs 2) | the prose cites only late_400/late_600 figures (691.6 of 829.2, 3.9/7.9 lines), identical in all 5 versions | no figure in the prose differs between versions. No defect |
| results_page_layout_464956b.csv | paged-breaks | 1 | the handler before #70: late_*_word "not done" at 465 and 447 pages | yes ("for the handler before #70"); "hundreds of pages" matches | none |
| results_table_width.csv | paged-size | 4 (c9b9b13, 49fe09d, 9cd6056, 417272c) | HEAD: err_px 0.5-1.0 in all 18 rows; the two earlier estimates read 3.7-4.0 px over | not named, but the prose states only the HEAD figure | "0.5-1.0 px over in all 18 rows", 742-752 hung, 547-600 printed, 707-709, 29 px under: all HEAD-correct. No defect |
| results_wide_row.csv | paged-size | 2 (9cd6056, 417272c) | HEAD | no | 598-658 px, 5 to 12 words past margin: HEAD correct |
| results.csv | engine | 3 (3d4020a, 4e21a98, 49fe09d) | HEAD (49fe09d, 109 rows incl. #10's three added runs) | header says "later invocations" | table rows (print status, seconds, pages) re-derived for all 15 rows: match. "eleven controls 2.8-3.5 s" confirmed (11 control rows) |
| checks.csv | engine, paged-breaks | 3 (3d4020a, 4e21a98, 16f01eb) | HEAD = 16f01eb. 3d4020a differs (flextable_flat_c9 split 19, rowavoid flextable ids_missing 119) | no | engine table uses HEAD (flextable 24 split, "ids wrap"). "5 of the 8" split runs re-derived from HEAD: 5 of 8. The flextable "row 197446 missing" has no CSV cell (HEAD says NA / ids_wrapped TRUE); see finding 7 |
| results_dt_outdec.csv | engine | 3 (65478da, d60b7ff, ad0ab9e) | HEAD | no | 3/0/0 unfixed and 3/3/3 pinned confirmed in all three versions' final rows. "scipen alone breaks nothing" follows from the pinned scipen -5 row (3 sliders); "1,5e+05" is an illustration not present in the CSV (the Date bound reads `1,5778368e+12`) |
| results_markdown_cells.csv | paged-size | 3 (e6a1ab1, 67b7ec4, 12e6dd3) | HEAD (12e6dd3, shipped escape, `wrapped` column) | no | 51 raw, 32 list, 2 line-block, 14 controls, 37 span all text: confirmed. `p. 12` stays text confirmed |
| results_caption_low.csv / _cases / _fork | paged-breaks | 3 each | HEAD (7cc64cc) | no | all three revisions identical on every outcome column (0 diffs checked column by column). Caption lost at 3,5,7,13 for none/A1/A2; kept at 0,10; D splits row 1 at 3,5,7 and loses an id at 13; E (break-inside avoid) adds a page at 0 and "short": all confirmed |
| results_row_height.csv | size, browser-fit, paged-breaks | 2 (cb09849 2026-11-17, bf71387 2026-11-21) | size.md: HEAD; browser-fit: names cb09849 for the "0 px" match and HEAD for the re-run | browser-fit yes; size yes ("re-run 2026-11-21"); breaks no (finding 4) | 68 of 320 rows differ (all 12 px / 13 columns, wrapped, header 206-299 -> 112 px). 726 px, 891 px, 1,404 px, 112 px, "206-299" confirmed. The first-run browser rows equal cb09849 for 160 of 160 (max diff 0); against HEAD 34 of 160 differ (max 982 px), exactly as the prose says |
| results_browser_fit.csv | browser-fit | 2 (9d2085a first run, 5 typographies, 800 rows; a1f257c re-run, 7 typographies, 1,120 rows) | the table and the 28-43 / +62 to +154 / 41-44 ms figures: first run; the re-run figures are marked | yes, "first run" / "re-run" throughout | see 2. One range wrong (finding 1), one "every typography" wrong (finding 2), one stale "not read" (finding 3) |
| results_browser_fit_warn.csv, _hang.csv | browser-fit | 2 each (9d2085a, 4f4aaf0) | HEAD (4f4aaf0, runs 23:08-23:12) | header range "22:51-23:12" spans the browser_fit first run (22:51-22:53) and these | warning-mode table (0/0/1 hung/8/8/8) and `all3` 27 pages / case 7 timeout / case 5 9 pages re-derived. No defect |
| results_tall_row.csv, results_tall_row_threshold.csv, results_breaks.csv, results_type_scale*.csv, results_wide_row.csv | one revision each (wide_row 2) | 1 | n/a | n/a | every cited figure re-derived (811 px printed / 835 hung; 1,506 / 3,002 / 8,986 rows; 288 strings; scales today/A/B/C pages) matches |

CSVs under `research/table-engine/` NOT cited by any of the five files: `table.csv` only. Counts: 22 CSV names cited; 14 with two or more revisions; 14 of 14 compared against every older revision.

### 2a. Every number with a unit or count in `table-browser-fit.md`, source artifact and version

Source code: FR = results_browser_fit.csv at 9d2085a (first run, 2026-11-20, pagedown 0.25); RR = results_browser_fit.csv at HEAD (re-run, 2026-11-22, pagedown 0.24); W = results_browser_fit_warn.csv at HEAD; H = _hang.csv at HEAD; A = planning archive only (no committed CSV). "ok" = re-derived and matches; "unnamed" = source run not named in the sentence.

| figure | source | prose names the run? | check |
|---|---|---|---|
| 8 tables, 9 and 12 px, 13 and 9 columns | probe_browser_fit.R | n/a | ok |
| 160 rows matched row-height probe, 0 px | FR vs results_row_height at cb09849 | yes (commit named) | ok: 160 of 160 identical; vs HEAD 34 differ, as stated |
| 589.25 x 829.25 letter, 566.94 x 895.77 A4 | FR and RR | no | ok (identical in both) |
| 589.22 x 829.22 and 566.92 x 895.73 laid out | FR (all3 NA there), RR | no | ok for default/georgia/lh16/a4 in both runs |
| "to 0.04 px" | derived | | ok (0.03, 0.02, 0.04) |
| 41-44 ms | FR before_parsed_ms | yes ("first run ... timings below") | ok; RR reads 62-75 ms (not stated) |
| 55 ms (120-row), 96 ms (bisected) | A (#55 findings 54.6 / 96) | no | unnamed, no committed artifact |
| 28 to 43 of 157 printed >1 px taller | FR (default 43, georgia 29, lh16 28, a4 43) | yes | ok |
| +62 to +154 px, "about 8 lines" | FR (62.4, 78.0, 93.6, 153.5) | yes | ok |
| "re-run reads +47 to +77 px" | RR (46.8, 31.2, 46.8, 46.8, 31.2, 76.8) | yes | WRONG, finding 1 |
| down to -14.4 px | FR (-14.4 lh16; -11.7 others) | yes | ok |
| re-run -31 to -38 px | RR (-31.2 ... -38.4 cellrule) | yes | ok |
| 574.69 -> 586.38 px, table 7 row 5 | FR and RR (identical for default) | no | ok |
| "one line taller under default, georgia and A4" | FR and RR | no | ok (586.38/633.12/644.81 printed vs 574.69/621.44/633.12 measured) |
| 1,500 characters budget | probe_page_layout (pagedjs) | n/a | ok |
| warning table: 0 / 0 / 1 / 8 / 8 / 8, 23 pages, 8 captions, 60 s | W | n/a | ok |
| "0.23 and 0.25" pagedown print_page | source reading | n/a | not re-derived |
| browser minus estimate table, default: -0.1 to +1.3; -1.0 to -0.6; 157 of 160; -12.3 (2.1 %) on 575; -24.9, +30.5 on two rows over 1,400; +0.9 to +1.0 | FR | yes ("from the first run") | ok (RR header +1.0 only) |
| georgia: +18.4 to +42.7 (4.8-6.0 %); +17.5 to +40.3; 124 within 1 px; +594.5 (42 %); +16.6 | FR | yes | ok (RR: 128 within 1 px) |
| lh16: none within 1 px, +22 %, median +10.8, +436.6, +6.4 to +58.4 | FR | yes | ok |
| lh16 re-run within 1 px on 157 of 160 | RR | yes | ok |
| a4: 159 within 1 px; -25.4 on one 1,800 px row | FR | yes | ok (RR 158; -25.4; chef row 1,800+) |
| all3: none within 1 px; +22 %; +1,057.6 (52 %); up to 101 % (+49.1); +116.0 | FR | yes | ok |
| 905 px vs 896 px; 679 px; 861 px; table 7 row 5 | FR (851.05 + 46.17 + 8 = 905.2; text_h 895.75) | yes ("first run paged.js had not finished") | ok |
| 120 s | H / script | yes | ok |
| table 5: 579 px vs 567 px; estimate 547 px | FR and RR identical | no | ok |
| "was not read" (past the margin) | RR has printed_table_w 567.03 | no | stale, finding 3 |
| 579 of 589 px under georgia | FR and RR | no | ok |
| caption 20.8 px browser and estimate; 25.6 px under 1.6 | FR | yes | ok |
| "15.6 px ... in every typography" | RR: 15.6 for six typographies, bs browser 31.6 | yes | WRONG for `bs`, finding 2 |
| 605 and 624 px against 589; 528 and 547 px | RR bs (605.42, 623.72; est 528.38, 547.01) | yes (after #46 re-run) | ok |
| `lh16` prints the same as default row for row | RR | yes | ok (160 of 160 rows identical on browser_row, printed_row, split, head) |
| table 5 under all3 579 vs 567 after #46 | RR | yes | ok |
| the one row within ten lines printed exactly as measured | RR cellrule 707.14 / 707.14 (FR lh16 same) | yes | ok |
| 2.5 em floor; three-line margin | code | n/a | n/a |
| "rows chef split: row 5 of tables 5, 6, 8 under every typography ... printed split" | FR, RR chef_split / printed_split | no | ok |
| header run range 22:51-23:12 UTC | FR min 22:51:12, W max 23:12:02 | yes | ok |
| Chrome 158 / pagedown 0.25 / bookdown 0.48 (first); 0.24 / 0.47 (re-run) | FR versions, RR versions | yes | ok (user-agent 158 vs 157) |

Count: 38 figures or ranges, 36 checked against an artifact, 1 wrong range, 1 wrong "every", 1 stale "not read", 1 unnamed/uncommitted (55/96 ms), 1 not re-derived.

### 2b. Every number with a unit or count in `table-paged-size.md`

Source code: TW = results_table_width.csv HEAD (2026-11-16 00:52); WR = results_wide_row.csv HEAD; BR = results_breaks.csv; MC = results_markdown_cells.csv HEAD; RH = results_row_height.csv HEAD (2026-11-21), RH0 = at cb09849; TS = results_type_scale.csv; TSW = _web.csv; A = archive only.

| figure | source | run named? | check |
|---|---|---|---|
| 5 to 12 words past margin | WR (5, 12; 6, 11 truncated) | no | ok |
| 656 px header alone, 707-709 px | A / TW est_page_px 708.6, 706.9 | no | 707-709 ok; 656 not in a CSV (inherited from the old text) |
| 598-658 px | WR header_widest_row | no | ok |
| 14 runs, 512-560 px | TW est_page_px, over FALSE, print ok | no | ok (14 rows, 512.0-560.0) |
| 589 px, 30 mm | TW text_width_px 589.2 | no | ok |
| 587-600 px as a whole; 4-5 s; every word inside | TW chrome_min_px 587.1, 595.8, 600.2; print seconds in old text only | no | widths ok; seconds not in a CSV |
| 29 px under | 589.2 - 560 | no | ok |
| 11 px: 14 pages; scale B 12 pages at 1.25; 17 pages with floor; 5-10 pt, 17-22 pt; 44 pages, 10 rows; 576 of 589 | A (#54 findings: 14 / 44 / 17) and TS B 12 | yes for scale B | ok against archive; the comparison disclaimer is correct |
| 2.5 em | code | | n/a |
| 17 characters longest word; 300 chars hung | WR / TW truncate 300 timeout | no | ok (TW 300: timeout rows) |
| 742-752 px hung | TW chrome_min_px 741.7, 751.6 | no | ok |
| 547-600 px printed | TW 546.9-600.2 | no | ok |
| 1 px padding, 2 px spacing | TW cell_pad_px 2 (both sides) / border_spacing 2px | no | ok |
| 288 strings; within 0.5 px | BR (288 rows, all agree) | no | ok |
| 0.5-1.0 px over in all 18 rows | TW HEAD err_px (0.5-1.0; earlier revisions 3.7-4.0) | no | ok for HEAD |
| 0.584 em, 0.333 | font metrics | | not re-derived |
| 6.9 px narrow at 12 px; 27 px run | A | no | not re-derived (inherited) |
| ICU 71.1 / Unicode 14; pandoc 3.9.0.2 | MC pandoc column, probe | yes | ok (hedge about newer ICU dropped, see hedges) |
| 40 px, 120 px (three lists) | probe | | not re-derived |
| 51 candidate cells; 32 lists; 14 controls; 37 candidates | MC | no | ok (32+2+2+... = 51 raw; 17 raw text of which 14 controls) |
| pandoc 3.6.3 spot check | A | | not re-derived |
| row-height: 1.3, 2 px | RH | | ok |
| 20.8 px then, 15.6 px now | FR/RR caption | yes (before #46 / re-run) | ok |
| 726 px (9 px, 13 col), 891 px (12 px, 9 col), 1,404 px | RH and RH0 (identical for those rows) | no | ok |
| 112 px vs 206-299 | RH vs RH0 (112.16; 205.72, 252.5, 299.28) | yes ("where it was") | ok |
| within 1 px for most; 12 px short; up to 3.5 % short | RH0 vs #13 estimate in archive (-94 on 2,637 px) | no | not derivable from a committed CSV (estimate column absent); inherited |
| 9 px 6.75 pt; 9.75 px; 545 / 572 / 586 / 600 / 654 / 709 vs 589; 395 to 514 px | chef estimate (A: #46) | no | 545 and 709 match TW est_page_px 545.0 / 708.6; others archive |
| scales today/A/B/C: pages 14/8, 9/8, 12/13, 14/16, row split; 12, 12, 9 pt etc. | TS | no | ok, all 16 cells re-derived |
| 9.997, 12.000, 6.750 pt | TS script | | not re-derived |
| 11 px caption, 16 px body (web) | TSW | no | ok |
| (0,2,3) vs (0,1,3) specificity | CSS | | n/a |
| 5 px padding, two tables too wide | RR bs | no | ok |

Count: 35 figures; 26 re-derived and matching; 6 inherited from the old text with no committed CSV (656, 6.9 px, 27 px, 3.5 %, 4-5 s, 0.584 em); 0 wrong.

### 2c. Samples from the other three files (30 each, not exhaustive)

`table-paged-breaks.md` (30): 10 and 110 rows (checks: fpr_kable 5 pages, 110 missing) ok; 5 of the 8 ok; 1,506 / 3,002 / 8,986 characters and 3 / 4 / 7 pages, 90 s ok; 811 vs 835 vs 829 px ok; 1,495-character comment ok; 1,900-character row (A); 1,050 characters (script); 0-13 paragraphs, six sampled counts ok; caption lost at 3, 5, 7, 13 ok; row 1 split at 3, 5, 7 and id lost at 13 ok; page count unchanged ok; 9 pages / 3 pages (A: #34 review, not named, finding 5); 120-row table printed 0 missing 0 split (tests, not CSV); 9 split rows without the sheet (tests); 3.9 / 7.9 lines ok; 50-letter word ok; 120 s ok; "hundreds of pages in 30 s" ok (465, 447); 691.6 of 829.2 ok (late_600 only; late_400 reads 656.5); 27.26 mm (A); 120 rows on 123 pages and 103 lost (A: #70 round 4, finding 5); 120 pages of one row; three-line margin; row 119; 2026-11-18 and January 2026 dates (A); 8 px; 300 characters ok; 3.2 s ok; 120 s limit ok; 2026-11-17 date of `results_row_height.csv` (finding 4). 26 ok, 4 uncommitted-artifact.

`table-engine.md` (30): 14,453 not cited; 120 rows, 13 columns, 114 comments, 606/732/1,495 chars (make_table.R; not re-derived); 300 characters; 3-6 s ok; eleven controls 2.8-3.5 s ok; 44 of 44 pages ok (checks.csv web rows: 44 html rows, all caption_num TRUE); all 15 table rows (pages, seconds, missing, splits, words past margin) ok; flextable hung ok; gt one table page in six PDFs ok; 99 / 2 pages / 53 ok; 3.2 s ok; about 250 calls, 190 / 56 (grep, A); 3 / 0 / 0 vs 3 / 3 / 3 ok; `rstudio/DT#1184` date (A); eleven invocations listed ok (8 + 3). 27 ok, 3 archive.

`table-quarto-typst.md` (30): 2.5-4.8 s ok; 0.9-1 s ok; 3.7-4.3 s / 112-114 / 1,023-1,994 / 38-124 / 1,018-2,134 ok; 51, 37, 37, 18, 35, 30, 30 pages ok; split 37, 0, 2, 24 ok; 104, 101, 79, 49 ok; 93, 177, 192, 19, 17, 25, 5, 4, 7 ok; 266, 2,820, 10, 24 ok; 36 unbreakable ok; 72 breakable ok (excluding the 2 juice runs; the 74 incl. juice would miss rows); 36 kept-whole ok; 95 ok; 92-246 / 50-266 ok; 152-188 / 666-1,852 ok; 5 of 6 hung ok; 23 vs 19 ok; one word in 20 runs ok; 316-362 vs 38 ok; 1,159 bytes, 65,536, 40,000 (A). 29 ok, 1 archive.

### 3. Re-verification of the last three commits' edits (`git log -4`)

| commit | edit | checked against | result |
|---|---|---|---|
| cfa53dd (round 1) | "5 of 8 / eleven controls / 1.8.25 claim / .css .js pointers" | checks.csv, results.csv, results_quarto at 638d1d7 | ok; the pointer edits point at files that hold the sentence (breaks, size) |
| 57979d5 (round 2) | engine.md: "all eleven (one per invocation)... 2.8-3.5"; imports line; `chf_dt()` stops; scale B disclaimer; "sampled" six counts; 547-600 | results.csv (11 controls), results_page_layout, caption_low, TW | ok. "547-600" ok. Quarto lot sentence ok |
| 02ed9ee (round 3) | "first run, the re-run reads +47 to +77 px" | RR | wrong range (finding 1) |
| 02ed9ee | "the largest gap in each typography on a page that also held part of a split row" | FR, RR | holds: largest gap sits on the page where the split row 5 ends |
| 02ed9ee | "in the first run ... 20.8 px ... the re-run reads 15.6 px ... in every typography" | FR, RR | wrong for `bs` (31.6 px browser); finding 2 |
| 02ed9ee | "(after #46, below, the all3 layout finishes)" | RR all3 layout ok, 27 pages | ok |
| 02ed9ee | "(as that probe's results stood on 2026-11-17, commit cb09849; the shipped ... re-run of 2026-11-21 ... differs on the 12 px, 13-column wrapped rows)" | RH0 vs RH | ok, and the claim is exact (68 rows differ, all 12 px / 13 col) |
| 02ed9ee | "(316-362 words past the margin in the unbreakable runs, against 38)" | checks_quarto | ok |
| 02ed9ee | "header check reads the header words of the columns printed ... at least 60 %" | check_outputs.R | not re-read; accepted |
| 02ed9ee | "(up to 16 and 38 pt)" fifth word | not in a CSV (words' point offsets) | not re-derived |

### 4. Old hedges checked against the new text

Old file = `origin/scaffold:research/table-engine.md`. New sentence in parentheses.

1. "hang is inferred from those runs; no run measured that width directly, and one run does not fit it" (engine Limits: "inferred ... and then measured ([paged-size]); one run does not fit the inference: gt_visible"): survives, and now says "then measured", which the later #10 revision supports. ok
2. "That the threshold is the page's height is inferred: no run measured row height" (superseded in old by the #13 revision; breaks "placed the threshold at the page's height", with the 811/835 measurement): correctly replaced by the measurement. ok
3. "which suggests its autofit columns lay out wider; no run measured column widths" (engine flextable bullet: "which suggests ... (no run measured column widths)"): survives. ok
4. "Quarto 1.11 ... was not tested" (quarto Verified line and "until a Quarto with `lot:` for Typst is tested"): survives. ok
5. "the cause is not pinned down" (juice): survives verbatim. ok
6. "The 7 pt hang was not reduced to a minimal example" (quarto Limits): survives. ok
7. "Why kableExtra with a fixed layout plus break-inside: avoid hangs was not isolated" (engine and breaks Limits): survives in both. ok
8. "so the extremes may owe something to that [overflow columns]" (browser-fit): survives, and round 3 re-added it. ok
9. "Whether it ran past the margin was not read" (all3 table 5): survives as written but is stale against the re-run (finding 3)
10. "No printed rows exist for `all3`, whose layout never finished" (old) -> browser-fit end of Limits "`all3` has no printed rows": placed after "a layout not finished after 120 s is recorded as hung, one run each", so it reads as the first run. The re-run has 160 printed all3 rows; the sentence is not labelled "first run". fragile (finding 3, same cause)
11. "one machine, one Chrome (157, macOS)" for the width and row-height estimates (old line 1041): in size.md there is no such statement; engine Limits has it for the engine runs only. Hedge dropped for the estimate probes (finding 6)
12. "a stringi built with a newer ICU may break differently, which the break-rule tests would show" (old line 1035): new says only "measured with stringi's ICU 71.1 (Unicode 14)". Hedge dropped (finding 6)
13. "the table was set aside before this work too, so it is not new" and "(code-check round 2, measured on this handler)" for the forced-break case: new says "nothing in chef corrects that"; the qualifier "measured" is gone but the claim is only a description. ok
14. "A third measure ... still cut a kept-whole table" / "wrong twice" -> "wrong three times": count consistent with three listed measures. ok
15. "one run each" (browser-fit hang): survives. ok
16. "Whether chef ignores it with a message or obeys it is a decision for the user" -> "(the owner's decision)": settled. ok
17. "inferred ... lower bound" (kableExtra fixed layout "28 or more"): survives ("28 or more", and "that run's split count is a lower bound"). ok
18. "may" statements: "sampled" six counts and "windows depend on the prose and fonts" (breaks): survives and strengthened. ok
19. "The page-layout probe ran on one machine, one Chrome and paged.js 0.1.43; its page numbers count pages as each event fires" (breaks Limits): survives. ok
20. "In each typography the largest gap was on a page that also held part of a split row": restored in round 3. ok

Hedges listed: 20; survived at same strength: 16; dropped: 3 (items 10, 11, 12); stale: 1 (item 9).

## Findings

**[severity: bug]** `research/table-browser-fit.md:11`, "(about 8 lines at most; first run, the re-run reads +47 to +77 px)". The re-run (`results_browser_fit.csv` at HEAD, printed minus measured, rows paged.js did not split) reads +46.8 (default), +31.2 (georgia), +46.8 (lh16), +46.8 (a4), +31.2 (all3), +76.8 (cellrule). Georgia and all3 read +31, so the range stated for the re-run is not the range of the re-run, and the first-run figure beside it (+62 to +154) is over four typographies while the re-run is over six. Sits inside round 3's fix (02ed9ee). **Rule:** "A proxy is not the property" / "One fact derived twice" (a range computed from a different set than the one it is printed against); the range should say +31 to +77 and name the six.

**[severity: bug]** `research/table-browser-fit.md:45` (the "The rows chef split ..." paragraph), "the re-run reads 15.6 px for browser and estimate in every typography". In the re-run `bs` reads a browser caption of 31.6 px against an estimate of 15.6 (kableExtra's Bootstrap table stylesheet); the other six typographies read 15.6 / 15.6. Inside round 3's fix (02ed9ee). **Rule:** "A guard's scope, escape hatches, and remedies" (a quantifier, "every", checked over the population: it fails for one of seven); say "in every typography but `bs`" or "in the six that lay out".

**[severity: fragile]** `research/table-browser-fit.md:37` ("It laid out without hanging, and whether it ran past the margin was not read") and the end of the Limits paragraph ("`all3` has no printed rows"). Both are first-run facts (all3 timed out, `printed_table_w` NA). The file also reports the re-run, where all3 laid out and `printed_table_w` is 567.03 for table 5 against a 566.92 px content box, so the question the sentence leaves open is answered by a column of the file it cites, and "no printed rows" is false of the re-run (160 printed rows). Neither sentence says "first run". Not in a fix of rounds 1-3 (introduced earlier, 66d36e7), so round 3 missed it while labelling its neighbours. **Rule:** "Verification that reads its own output" / "Written data outlives the fix" (the artifact moved on; the prose was not re-read against it).

**[severity: fragile]** `research/table-paged-breaks.md:3`, "`probe_row_height.R` and `probe_tall_row_threshold.R` (2026-11-17, `results_row_height.csv`, ...)". The committed `results_row_height.csv` is the 2026-11-21 re-run (bf71387); the 2026-11-17 run is cb09849. No figure in the breaks file depends on the rows that changed (the 726 px and 811/835 px figures are identical in both), so this is a date label only, but it is the same run-label error round 3 fixed in the other two files. **Rule:** "One fact derived twice".

**[severity: fragile]** Figures with no committed artifact and no run named, so a reader cannot say which handler or run they come from: `research/table-paged-breaks.md` "printed 9 pages with the check and 3 without" (a #34 round-4 review run of the handler as it was then; the current `results_page_layout.csv` has `h1_chef` at 6 pages and `h1_chef_nojs` at 8 for the same shape, row 1 about 680-703 px, so the 9 is not reproducible from the file the sentence's neighbours cite) and "120 rows on 123 pages ... 103 rows lost" (#70 round-4 review note, not in any CSV: `results_page_layout_464956b.csv` and `results_page_layout.csv` hold no `tbody`-kept case); `research/table-browser-fit.md` "55 ms for the 120-row table, and 96 ms" (#55 findings; the CSV's `before_parsed_ms` is 41-44 ms (first run) and 62-75 ms (re-run), for eight 20-row tables, so a reader comparing the two gets three different timings with one named). **Rule:** "Verification that reads its own output"; the remedy is a clause naming the handler or the issue's run, or a CSV row.

**[severity: fragile]** `research/table-paged-size.md` (estimate limits paragraph) and the dropped hedges. The old file said "One machine, one Chrome (157, macOS)" for the width and height estimates and "a stringi built with a newer ICU may break differently, which the break-rule tests would show". size.md now carries no limits statement for its own probes (only the engine file's Limits covers the engine runs, "one Chrome (157, macOS)"), and states only "measured with stringi's ICU 71.1". Both hedges bound a claim ("matched Chrome in all 288 strings", "0.5-1.0 px over in all 18 rows") to one Chrome and one ICU. **Rule:** "A guard's scope, escape hatches, and remedies".

**[severity: fragile]** `research/table-paged-breaks.md:11` "in both flextable runs that used it, row 197446 was missing (page 13 ends at 197445)". `checks.csv` at HEAD (16f01eb) holds `ids_missing` NA and `ids_wrapped` TRUE for both rows, and the earlier revisions read 119 (3d4020a, the checker could not read wrapped ids) and 119 / `id_fragments` 197-203 (4e21a98). The claim rests on a page-order reading that the engine file states ("for flextable's, the loss of row 197446 was read from the page order instead"); the breaks file states it flat. **Rule:** "Verification that reads its own output" (the cited CSV cannot confirm it).

None of the seven sits in rounds 1-2's fixes. Findings 1 and 2 sit inside round 3's fix (02ed9ee); finding 3 is a sentence round 3 left unlabelled next to the ones it labelled.

Candidate set enumerated: 22 cited CSV names, 14 with two or more revisions, every cited figure of the multi-revision files compared across revisions (page_layout, caption_low x3, markdown_cells, dt_outdec, results, checks, results_quarto, checks_quarto, table_width, wide_row, row_height, browser_fit and its two siblings). No figure in the five files matches neither version of its file; every unnamed figure that differs between versions was one of the seven above.
