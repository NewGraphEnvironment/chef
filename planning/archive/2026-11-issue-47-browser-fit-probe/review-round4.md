# Code-check round 4 (enumeration) — #47 branch

## Checklist read

- code-check.md `## Mechanisms`: prose of all fourteen H3s (A guard that fails toward pass; A fixture that
  cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A
  guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness;
  Restore the bug and prove the guard fires; A shared working tree; A wrapper's exit is not the work;
  Zero-length, empty, and unset; The probe is broken before the world is; Written data outlives the fix;
  Serialization loses meaning silently; One fact derived twice). `|` rows skipped.
- code-check-r.md: "One very long table cell hangs paged.js, and it presents as a Chrome timeout";
  "`kable()` with no `format` writes a pipe table..." (the diff's tool and shape: paged.js layout of
  chf_kable tables, chrome_print timeouts).
- Also read: pagedown 0.25's bundled paged.js (v0.1.43) layout loop and `recoredCharLength()`;
  pagedown's `config.js` (`PagedConfig.after`), `chrome_print.js` (`pagedownReady`), and
  `pagedown:::print_page()`; `R/chf_kable.R` `chf_kable_fit()` (split threshold).

Layouts: (1) = handler's offscreen clone (`browser_*`), (2) = chef's R estimate (`chef_*`),
(3) = page paged.js printed (`printed_*`, absent for all3).

"Split-piece page" below = a page after a split row's first page, up to the page of the row after it
(the split row's tail lies there). For the four maxima this is confirmed independently: the split row's
printed height exceeds the text block, or the next row starts a later page.

## Findings

- **[bug]** research/table-engine.md, "A row measured alone is not the row as printed": "Rows that started a page did so too: 5 to 7 of the 20 to 26 such rows per typography printed more than 1 px taller, by up to +153.5 px (lh16)". The counts match exactly "the first row of its table on each page" (unsplit): 21/23/26/20 rows, 7/5/7/7 taller, for default/georgia/lh16/a4. That population includes 8 row 1s per typography: each table's first row, under its caption, and in 5 to 7 tables per typography on a page shared with the previous table. It also includes 3 rows per typography that sit under the tail of a row paged.js split. The +153.5 px row is lh16 table 6 row 6 on page 17. Below the tail of row 5, which was split from page 16 and printed 884.62 px against an 829 px block, so it did not start its page. Rows that do start a page (the first row on a page the table continues onto, with no split piece above it) number 10/12/15/9, and 2/1/3/2 of them printed more than 1 px taller, by at most +15.6/+11.7/+19.2/+15.6 px (about 1.3 lines). #48's plan gate 2 inherits this: "a row, including one that starts the page, came out up to about 8 lines taller". The 8-line row did not start its page.
  - **Rule:** code-check.md, Mechanisms, "A proxy is not the property". "First row of its table on the page" stands in for "starts a page", and the split pieces are a confounder not held fixed.
- **[bug]** research/table-engine.md, same paragraph: "Table 7's row 5 started its page and printed one line taller than measured under default, georgia and A4". Under a4, row 5 is on page 16 with rows 1 to 4 of table 7 (rows 3 and 4 both on page 16), so it is mid-page. It started its page only under default (page 18, row 4 on 17) and georgia (page 19, row 4 on 18). "One line taller" holds for all three (+11.69, +11.68, +11.69 px). #48 gives the figure for letter only (574.69 → 586.38), which holds.
  - **Rule:** code-check.md, Mechanisms, "A guard's scope, escape hatches, and remedies" (compression: "an attribution widened to a second instance").
- **[fragile]** research/table-engine.md "about 8 lines at most" / answer note "beside other rows a row printed up to 8 lines taller" / #48 "by up to about 8 lines" and plan gate 2's margin "sized from the probe's `printed_row` against `browser_row`". The numbers hold, but the maximum taller row in every typography sits on a split-piece page:
  - default: +77.96, table 6 row 8, page 15 (row 5 printed 986.16 px from page 14)
  - georgia: +93.56, table 6 row 8, page 16
  - lh16: +153.5, table 6 row 6, page 17
  - a4: +62.37, table 6 row 8, page 14

  Those are the pages the probe itself distrusts: findings.md and the R code skip them for the printed width because paged.js lays the split row out in overflow columns that widen the table there. On every other page the largest gap is +31.19/+15.59/+38.38/+15.6 px (about 2, 1, 2.7 and 1 lines). The write-up attributes the excess only to "shares its column widths with every other row on that page". Neither it nor #48 names the split-piece condition, and a margin sized from the whole column comes out 8 lines where about 3 covers every page without a split tail. The figures are true of layout 3 as printed, but the condition behind them was dropped.
  - **Rule:** code-check.md, Mechanisms, "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": the condition that made it true was dropped). Also "A proxy is not the property" ("hold the confounder fixed and stratify").
- **[bug]** research/table-engine.md, below the agreement table: "The caption beside the first row was 20.8 px in the browser and in the estimate, except under a 1.6 line height (25.6 px)." Under lh16 and all3, browser_caption is 25.59 and chef_caption stays 20.8. The sentence gives 25.6 to both layouts, but only the browser (layout 1) has it. The estimate (layout 2) under-read the caption by 4.8 px, and that under-read feeds row 1's need.
  - **Rule:** code-check.md, Mechanisms, "One fact derived twice" (one name carrying different populations). Equally the round-3 mechanism: a figure from one layout given for two.
- **[bug]** probe_browser_fit.R header: "with row 5's comment as it is or replaced by the longest comment twice (too tall for a page: chef marks it)". This fails for table 7 (9 px, 9 columns). browser_row is 574.69 px under default, which fits an 829 px page, and chef_split is FALSE for table 7 row 5 in all five typographies. chef marks only tables 5, 6 and 8, as the write-up itself says.
  - **Rule:** code-check.md, Mechanisms, "A guard that fails toward pass" ("A comment stating a property is an unexecuted claim... execute it over the population it quantifies over").
- **[fragile]** probe_browser_fit.js, `measure()` comment: "in a box the text block's width, its height and the header's ... as paged.js lays a row out on a page of its own". This is a claim about layout 3 that was never measured. The CSV has no unsplit row alone on a page. The one candidate, lh16 table 6 row 6 on page 17, shares the page with row 5's tail and printed +153.5 px over the measure. Round 3 replaced the sibling claim in the md ("what paged.js meets when a row starts a page") with the character-budget account, but this comment still asserts it. (The R header's "(the row's height, as on a page of its own)" reads as a description of the model and is not counted.)
  - **Rule:** code-check.md, Mechanisms, "A fix lands in one of two callers that share a harness" (the md fixed, the code comment not), and "A guard that fails toward pass" (a comment stating a property is an unexecuted claim).

## Round 3's fix (fix3.txt) checked

- The all3 cell rewrite holds: +1,057.6 px is 52 % on table 8 row 5 (long comment), and 101 % is +49.14 on table 4 row 11 (short row).
- The table 5 / all3 sentence holds: the hang CSV has only layout and pages, and all3 printed_* are NA.
- findings.md's 1,405 px is labelled as superseded and absent from the CSV, which is true: the max printed_table_w is 589.22.
- "hung the layout" holds.
- New defects in the fix: the "Rows that started a page ... 5 to 7 of the 20 to 26 ... +153.5 (lh16)" sentence (finding 1) and "started its page ... under default, georgia and A4" (finding 2).
- The paged.js budget sentence holds: `MAX_CHARS_PER_BREAK = 1500`, overflow checked only when `length >= this.maxChars`, and `maxChars` reset after each page to the mean characters of the last up to 4 pages. "Running average per page" is a fair gloss of that moving average.

## Enumerated claims

Format: location — claim — layout(s) — verdict — evidence.

### research/table-engine.md, header and answer note

1. Header — Verified 2026-11-20 (fitting from the browser's layout) — meta — HOLDS — run_utc 2026-11-20 in all three CSVs.
2. Header — Issues list adds #47 — meta — HOLDS.
3. Header — runs 2026-11-20 22:51–23:12 UTC — meta — HOLDS — measure 22:51:12–22:53:24, hang 23:08:31–23:10:34, warn 23:10:39–23:12:02.
4. Header — pagedown 0.25, paged.js 0.1.43, bookdown 0.48, rmarkdown 2.32, chromote 0.5.1, headless Chrome 158 on macOS — meta — HOLDS — `versions`, `pagedjs` v0.1.43, user_agent HeadlessChrome/158 Mac.
5. Header — results files and PDFs in out/browser_fit/ — meta — HOLDS (three files committed; PDF subset accepted).
6. Answer note — estimates match the browser's layout at the reports' typography, on letter and A4 — 1 vs 2 — HOLDS — default 157/160 and a4 159/160 rows within 1 px; widths −0.11 to +1.33.
7. Answer note — under another font or a taller line height they read low — 1 vs 2 — HOLDS — georgia/lh16/all3 have 0 rows with browser−chef < −1; widths +17.55 to +42.74.
8. Answer note — a row they missed hung the layout — 2, hang — HOLDS — all3 table 7 row 5 chef_split FALSE; hang CSV "7" timeout.
9. Answer note — measure = a row alone with its header — 1 — HOLDS — code (`partOf(table,[tr])`).
10. Answer note — beside other rows a row printed up to 8 lines taller — 3 vs 1 — HOLDS numerically (lh16 +153.5 / 19.2 = 8.0), condition dropped: see finding 3.
11. Answer note — its warnings reach R through chrome_print() — warn — HOLDS — defer/defer_after/reject 8 of 8.

### research/table-engine.md, "What was rendered"

12. 10 pt body, 30 mm margins, chef from source — meta — HOLDS — code page.css, load_all.
13. Eight tables: rows 1–20, 9/12 px, 13/9 columns, comment as is or longest twice — meta — HOLDS — `expand.grid`, `case_table`; CSV 8 tables × 20 rows.
14. These are cases of probe_row_height.R — meta — HOLDS — row_height has reps 0 and 2 for all four font/ncol cells.
15. Clone laid out three ways (1 px whole; 1 px header+row; text width header+row) — 1 — HOLDS — code.
16. After layout it reads each row back from the pages — 3 — HOLDS — `afterRendered`.
17. Five typographies; a4 with chef's options set to A4's block — meta — HOLDS — chef_text_w 566.93 / h 895.75 for a4 and all3.
18. Seven warning modes each printed with chrome_print() — warn — HOLDS — 7 rows in warn CSV.
19. Run windows 22:51–22:53, 23:08–23:10, 23:10–23:12 — meta — HOLDS (as item 3).

### research/table-engine.md, "Can a beforeParsed handler measure..."

20. Every row of the 160 under default matched probe_row_height.R's heights and header heights to 0 px — 1 vs #13 — HOLDS — merge on font/ncol/reps/row (wrap matched): 160 rows, max |Δrow| 0, max |Δhead| 0.
21. Cells reported `Georgia, Arial, sans-serif` under georgia — 1 — HOLDS — cell_font.
22. Line height 14.4 px at 9 px under lh16 — 1 — HOLDS — cell_line_height.
23. @page box 589.25 × 829.25 (letter), 566.94 × 895.77 (A4) — handler — HOLDS — at_page_w/h.
24. Page area paged.js laid out 589.22 × 829.22 and 566.92 × 895.73, same to 0.04 px — 3 — HOLDS — content_w/h; max diff 0.04.
25. Measuring eight tables of 20 rows took 41–44 ms — 1 — HOLDS — before_parsed_ms 41 (all3) to 44 (lh16).
26. Printed height matched the measured at the median (unsplit rows) — 3 vs 1 — HOLDS — median 0 in all four.
27. 28 to 43 of 157 per typography printed > 1 px taller — 3 vs 1 — HOLDS — 43/29/28/43 of 157.
28. Up to +78.0 (default), +93.6 (georgia), +153.5 (lh16), +62.4 (a4) — 3 vs 1 — HOLDS — 77.96/93.56/153.50/62.37 (all on split-piece pages: finding 3).
29. About 8 lines at most — 3 vs 1 — HOLDS — 153.5/19.2 = 7.99.
30. Others printed shorter, by down to −14.4 px — 3 vs 1 — HOLDS — min −14.39 (lh16).
31. Rows that started a page: 5 to 7 of the 20 to 26 such rows, up to +153.5 (lh16) — 3 vs 1 — **FAILS** — finding 1.
32. Table 7 row 5 started its page under default, georgia and A4 — 3 — **FAILS** for A4 — finding 2.
33. Table 7 row 5 one line taller (574.69 → 586.38 on letter) — 3 vs 1 — HOLDS — default 574.69 → 586.38 (+11.69 = 1 × 11.7).
34. paged.js 0.1.43 checks overflow only after a budget of 1,500 characters, then the running average per page — paged.js — HOLDS — `MAX_CHARS_PER_BREAK = 1500`; `recoredCharLength` mean of the last ≤ 4 pages.
35. No printed rows for all3, whose layout never finished — 3 — HOLDS — all3 printed_* all NA; layout timeout.
36. chf-kable-split added in beforeParsed to row 10 of table 1 moved it: row 9 page 3, row 10 page 4; both page 3 in the control — 3 — HOLDS — warn CSV mark 3/4, none 3/3.
37. The PDF printed everything after it — 3 — HOLDS on what was recorded — mark: after_tables TRUE, 8 captions, 23 pages.

### research/table-engine.md, "Can a warning from the handler reach R?"

38. pagedown 0.25's print_page() turns Runtime.exceptionThrown into a warning and handles no console event — code — HOLDS — `print_page` body.
39. Table: none 0, ok, 23 pages, 8 captions — warn — HOLDS.
40. Table: console.warn 0, as the control — warn — HOLDS — 0, 23, 8, TRUE, 3/3.
41. Table: throw 1, hung, timeout at 60 s, no PDF — warn — HOLDS — naming_table 1, status timeout, print_s 60.6, pages NA.
42. Table: defer 8 of 8, as the control — warn — HOLDS.
43. Table: defer_after 8 of 8, as the control — warn — HOLDS.
44. Table: reject 8 of 8, as the control — warn — HOLDS.
45. A throw inside the hook stops paged.js: PagedConfig.after never runs, chrome_print waits to timeout — code + warn — HOLDS — `PagedConfig.after` is what calls `pagedownListener`; throw row timed out.
46. A deferred throw or unhandled rejection arrives once per table; PDF as the control's — warn — HOLDS on the recorded columns.
47. Warning text pagedown's three parts, then a stack line — warn — HOLDS — first_warning texts.
48. bookdown's number is in the caption by then (`Table 1.1: …`) — warn — HOLDS — first_warning "Table 1.1: Probe table 1".
49. kePrint raises one `$ is not defined` per print in each of the seven runs — warn — HOLDS — other_n = 1 in all 7 rows.
50. The warning is raised in the printing session after knit — code — HOLDS (inference from chrome_print's role; no number).

### research/table-engine.md, "Do the browser and the estimate agree?"

51. Width = header with widest row = what chef warns on — 1/2 — HOLDS — `chf_kable_fit` uses `[["page"]]`.
52. default width −0.1 to +1.3 px — 1 vs 2 — HOLDS — −0.11 to +1.33.
53. default whole table −1.0 to −0.6 — 1 vs 2 — HOLDS — −1.02 to −0.58.
54. default 157 of 160 rows within 1 px — 1 vs 2 — HOLDS.
55. default −12.3 px (2.1 %) on a 575 px row — 1 vs 2 — HOLDS — table 7 row 5, 574.69 vs 587.0, −2.10 %.
56. default −24.9 and +30.5 px on the two rows over 1,400 px (2 %) — 1 vs 2 — HOLDS — table 5 −24.90 (−1.74 %), table 8 +30.49 (+1.76 %).
57. default header +0.9 to +1.0 — 1 vs 2 — HOLDS — 0.90 to 0.99.
58. georgia width +18.4 to +42.7 (4.8–6.0 %) — 1 vs 2 — HOLDS — 18.43 to 42.74, 4.85–6.01 %.
59. georgia whole +17.5 to +40.3 — 1 vs 2 — HOLDS — 17.55 to 40.28 (rounding).
60. georgia 124 within 1 px; other 36 taller, up to +594.5 (42 %) on the long comment — 1 vs 2 — HOLDS — 124/36/0 below; table 5 row 5 +594.54, 41.6 %.
61. georgia header up to +16.6 — 1 vs 2 — HOLDS — 16.58.
62. lh16 width and whole as default — 1 vs 2 — HOLDS — identical ranges.
63. lh16 none within 1 px; +22 % typical (median +10.8), up to +436.6 — 1 vs 2 — HOLDS — 0 within; median 10.76, 22.0 %; max 436.59.
64. lh16 header +6.4 to +58.4 — 1 vs 2 — HOLDS — 6.38 to 58.40.
65. a4 width/whole as default — 1 vs 2 — HOLDS.
66. a4 159 within 1 px; −25.4 on one 1,800 px row — 1 vs 2 — HOLDS — table 5 row 5 −25.38, browser 1848.62.
67. a4 header as default — 1 vs 2 — HOLDS — 0.90 to 0.98.
68. all3 width/whole as georgia — 1 vs 2 — HOLDS — identical ranges.
69. all3 none within 1; +22 % typical; up to +1,057.6 (52 %) on the long comment; up to 101 % on a short row (+49.1) — 1 vs 2 — HOLDS — median 22.3 %; table 8 row 5 +1057.6 52.5 %; table 4 row 11 +49.14 100.7 %.
70. all3 header up to +116.0 — 1 vs 2 — HOLDS — 115.96.
71. Caption 20.8 in browser and estimate, except under 1.6 (25.6 px) — 1 and 2 — **FAILS** — finding 4.
72. At default the estimate holds on letter and A4 — 1 vs 2 — HOLDS (items 52–57, 65–67).
73. In every case it agreed on which tables are too wide and which rows too tall — 1 vs 2 — HOLDS — wrap tables 2, 6 both sides; rows over the block = chef_split rows (3 per typography) for default, georgia, lh16, a4. Layout 3 agrees too: printed_split = chef_split.
74. Estimate under-reads in every case here (non-default), so misses, never false warnings — 1 vs 2 — HOLDS — no row < −1 px and no negative width under georgia, lh16 or all3.
75. all3 table 7 row 5 needs 905 px with its header vs 896 block — 1 — HOLDS — 851.05 + 46.17 + 8 = 905.2; at_page_h 895.77.
76. Estimate read 679, below the 861 at which chef splits; kept whole — 2 — HOLDS — 633.8 + 37.1 + 8 = 678.9; 895.75 − 3×1.3×9 = 860.65; chef_split FALSE.
77. paged.js had not finished after 120 s — 3 — HOLDS — all3 layout timeout; poll limit 120000 ms.
78. Table 7 alone hung; other seven together and table 5 alone laid out — hang — HOLDS — hang CSV.
79. all3 table 5 needs 579 vs 567 block; estimate 547; no word break — 1, 2 — HOLDS — 579.08, 566.94, 547.01, chef_wrap FALSE.
80. No printed width recorded for all3 table 5; isolation run records only layout — 3 — HOLDS — printed_table_w NA; hang CSV columns.
81. Under georgia and lh16 alone no table or row crossed a limit; georgia table 5 needs 579 of 589 — 1 vs 2 — HOLDS — no row within the 3-line margin beyond chef_split; 579.08 of 589.25.
82. Rows chef split (row 5 of tables 5, 6, 8) under every typography were all too tall in the browser too — 1 vs 2 — HOLDS — row + head > block for all 15.
83. Every one printed split wherever the layout finished — 3 — HOLDS — printed_split TRUE for those 12 rows in 4 typographies.

### research/table-engine.md, Limits bullet

84. One machine, Chrome 158, paged.js 0.1.43 / pagedown 0.25, Georgia only, the eight tables only — meta — HOLDS.
85. Offscreen boxes sit straight in the document's body — code — HOLDS — `document.body.appendChild`.
86. Reads the @page box of a right-hand page — code — HOLDS — `pagedjs_page pagedjs_right_page`.
87. Not finished after 120 s recorded as hung; one run each — code — HOLDS.

### research/README.md

88. Row adds "whether chef can fit a table from the browser's own layout and warn from it (#47)" — meta — HOLDS.

### probe_browser_fit.R header

89. Three offscreen layouts, and the row read back as printed — 1, 3 — HOLDS — code.
90. Book: bookdown, html_paged, pkgload, 10 pt, 30 mm, eight tables, 9 columns = first 8 and the comment — meta — HOLDS — the comment is column 13 of 13; `unique(c(seq_len(8), 13))`.
91. Longest comment twice "(too tall for a page: chef marks it)" — 1, 2 — **FAILS** — finding 5.
92. Typography list (default/georgia/lh16/a4/all3) — meta — HOLDS — `typos`.
93. Warn mode list and descriptions (none ... mark row 10 of table 1) — warn — HOLDS — `modes`, JS.
94. Messages name the table by caption "Probe table <k>" — warn — HOLDS.
95. Recorded fields list — warn — HOLDS — `warn_one` data.frame.
96. With no typography all five; no mode all seven; cases= keeps those — code — HOLDS.
97. hang measures all3 three times with sets 1–6,8 / 7 / 5, one line per set — code — HOLDS — `hang_sets`, hang CSV 3 rows.
98. Full run writes the three default files; a subset needs out= — code — HOLDS — `full`, stop().
99. keep= copies <mode>.pdf — code — HOLDS.

### probe_browser_fit.js header and comments

100. Answers measure / mode / mark questions; config keys — code — HOLDS.
101. `done` set once paged.js has laid out every page — code — HOLDS — `afterRendered`.
102. 1 px box gives min-content width; chef's `table` estimate omits caption and wrap rule — 1 — HOLDS — code removes both.
103. "as paged.js lays a row out on a page of its own" — 3 — **UNMEASURED** — finding 6.

### planning/active/findings.md

104. chromote private loop; separate Rscript server — meta — HOLDS (accepted convention).
105. `Paged.version` undefined in 0.1.43; version from the licence line — paged.js — HOLDS — no `version` property in paged.js; line 2 licence "Paged.js v0.1.43".
106. In the pages every table lays out at the text block's width — 3 — HOLDS — printed_table_w = content_w (589.22 / 566.92) for all 32 tables.
107. A split row is laid out in overflow columns, widening the table (1,405 px for table 5, superseded run, not in CSV) — 3 — HOLDS as labelled — CSV max printed_table_w 589.22.
108. Printed width read only from pages with no split piece — code — HOLDS — `!pr$page %in% pr$page[pr$split]`.
109. all3 hang isolated to table 7 — hang — HOLDS.
110. kePrint once per print in each of the seven warn runs — warn — HOLDS — other_n = 1 ×7.
111. Filed #48; commented on #47 and #45 — meta — HOLDS (texts supplied).

### issue48.md

112. Estimate assumes Helvetica, 1.3 line height and the text block in chef's options — 2 — HOLDS — code.
113. The probe hung the layout on a row the estimate missed — 2, hang — HOLDS.
114. Measured on pagedown 0.25 (paged.js 0.1.43), Chrome 158 — meta — HOLDS.
115. Every row height matched #13's offscreen measurements to 0 px — 1 vs #13 — HOLDS (default, the only typography #13 has).
116. In each of the four finished typographies 28 to 43 of 157 unsplit rows printed > 1 px taller, up to about 8 lines — 3 vs 1 — HOLDS (finding 3's condition dropped).
117. Rows that started a page were among them — 3 vs 1 — HOLDS — 2/1/3/2 true page-start rows were > 1 px taller.
118. Table 7 row 5 started its page and printed one line taller (574.69 → 586.38) — 3 vs 1 — HOLDS (default).
119. all3 has no printed rows — 3 — HOLDS.
120. @page box 589.25 × 829.25 / 566.94 × 895.77, within 0.04 px of the page area — handler/3 — HOLDS.
121. Eight tables of 20 rows took about 43 ms — 1 — HOLDS — 41–44, 43 in three of five.
122. chf-kable-split in beforeParsed moved the row; rest of the PDF printed — 3 — HOLDS.
123. A setTimeout throw or unhandled rejection arrives once per table; PDF unchanged — warn — HOLDS.
124. A throw inside the hook reached R, stopped paged.js, print timed out — warn — HOLDS.
125. console.warn() never reaches R — warn/code — HOLDS — 0 warnings; print_page has no console handler.
126. Warning text pagedown's — warn — HOLDS.
127. default and A4: width within 1.3 px — 1 vs 2 — HOLDS — |Δ| ≤ 1.33 (page), ≤ 1.02 (whole).
128. 157 (default) and 159 (A4) of 160 rows within 1 px — 1 vs 2 — HOLDS.
129. Of the rest: estimate high by 12.3 (575 px row), by 24.9 and 25.4 (rows over 1,400), low by 30.5 (1,764 px row) — 1 vs 2 — HOLDS — default −12.31, −24.90, +30.49 (1764.09); a4 −25.38 (1848.62). Signs correct.
130. Georgia widths 4.8–6.0 % wider; rows up to 42 % taller — 1 vs 2 — HOLDS.
131. line-height 1.6: rows about 22 % taller — 1 vs 2 — HOLDS — median 22.0 %.
132. all3: 905 px row of 896 block estimated 679, unmarked; not finished after 120 s; table needing 579 of 567 estimated 547, no word break — 1, 2, 3 — HOLDS.
133. Offscreen in body misses ancestor-scoped rules; reads a right-hand page's margins — code — HOLDS.
134. Gate 1: at the default typography it erred both ways by up to 30 px on four rows — 1 vs 2 — HOLDS — 3 rows on letter + 1 on A4 (the doc's "default typography" spans both pages); max |Δ| 30.49.
135. Gate 1: every row R split was too tall in the browser too — 1 vs 2 — HOLDS.
136. Gate 2: R splits within three lines of the page height; estimate read up to a line short (#13) — 2 — HOLDS — `3 * 1.3 * px` in chf_kable_fit; #13 "worst was 12 px short (one line at 9 px)".
137. Gate 2: printed beside other rows, a row, including one that starts the page, came out up to about 8 lines taller — 3 vs 1 — **FAILS as scoped** — the 8-line row did not start its page; page starters ≤ +19.2 px (finding 1).
138. Gate 2: printed_row vs browser_row available for four typographies, none for the one that hung — 3 — HOLDS.
139. #45 superseded for the paged PDF because the handler reads the document's line height — 1 — HOLDS — cell_line_height 14.4/19.2 px under 1.6.

### comment47.md

140. Measured before chunking, matched #13's row heights to 0 px — 1 — HOLDS.
141. @page box within 0.04 px of the page area — handler/3 — HOLDS.
142. A class it set took effect — 3 — HOLDS.
143. Warns through chrome_print with no pagedown change; once per table, naming it — warn — HOLDS.
144. A throw inside the hook hangs the print; console.warn never arrives — warn — HOLDS.
145. Agree at the default typography (letter and A4) — 1 vs 2 — HOLDS.
146. Georgia makes tables 5–6 % wider — 1 vs 2 — HOLDS — 4.85–6.01 %.
147. 1.6 line height makes rows about 22 % taller — 1 vs 2 — HOLDS.
148. Under both on A4 a row the estimate missed hung the layout — 2, hang — HOLDS.
149. #48 says #45 is no longer needed for the paged PDF — meta — HOLDS (issue48 text).

### comment45.md

150. A handler can read the line height the document sets — 1 — HOLDS — cell_line_height.
151. Under line-height 1.6 rows about 22 % taller than the 1.3 estimate — 1 vs 2 — HOLDS — lh16 median 22.0 %.

Count: 151 claims enumerated. 5 FAIL (31, 32, 71, 91, 137), 1 UNMEASURED (103), and 1 holds with its condition dropped (10/28/116, finding 3). Six findings above.
