# Code-check round 3: branch 75-evaluate-lt-as-a-table-engine-print-firs (base origin/main 6d026fc)

## Checklist read

- index: read in full (R, Shell, Spatial, Conventions).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), with `|` table rows skipped. "A proxy is not the property", "Verification that reads its own output" and "A guard's scope, escape hatches, and remedies" were read closely; the last one's "Compression runs both ways" and "A justification that was never measured" paragraphs name this round's mechanism. Not read in full: the rest of the file ("Rules that stand alone", Security, Spreadsheets and PDFs).
- code-check-r.md: read in full: "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`"; "One very long table cell hangs paged.js, and it presents as a Chrome timeout"; "`on.exit()` at a script's top level never fires"; "`pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`". Not read in full: the rest, about 130 headings. Indexed only: `tempfile()`, Rscript reads a script as it runs, `$` partial matching, duplicate chunk labels, `R CMD build` ships top-level dirs. None applies to this diff, which ships nothing in the package.
- code-check-shell.md: none read in full, because the diff has no shell code. All headings unread (index only).
- code-check-spatial.md: none read in full, because the diff is not spatial. All headings unread (index only).

## Findings

- **[severity: fragile]** research/table-engine.md:91-97 (and the summaries at :14 and :120, and the heading at :71). These lines say: "So the print rules chef carries are paged.js's, not kableExtra's" ... "lt meets each of them. ... It would not remove them." Line 14 says lt prints only "with the same paged.js rules chef carries for kableExtra", and line 120 says "it works only under the same rules as kableExtra".
  - At least one rule chef carries in print is triggered by kableExtra's markup, not by paged.js alone. That is the #38 handler in `chf_kable.js`. research/table-pdf-page-breaks.md:47 records that paged.js sets aside every element with an inline `style` that names no `display`, "which includes the table kableExtra styles". It also says: "A plain `knitr::kable()` table with an inline style did the same ...; without the style it did not."
  - lt's table carries no inline style: the saved `out/web/lt_static_f9_rowavoid_pad1_paged.html` has a bare `<table class="lt-table">`. lt.js:541 writes a `style` only when the table width is set.
  - None of lt's runs exercised #34, #38 or #66. The test page has no heading just above the table, and no table starting low on a page. `chf_kable.js` was never loaded for lt.
  - So "would not remove them" was never measured. It is a justification, and the one recorded cause points the other way for the #38 handler. This sentence carries the print verdict, and the verdict feeds #76's scope and CLAUDE.md's engine line.
  - Fix: scope the claim to the four rules the runs measured (scroll box, width and spacing, a tall row, the caption). Say that #34, #38 and #66 were not run with lt, and that #38's trigger, kableExtra's inline table style, is absent from lt's table.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a justification that was never measured; a compression executed against itself, not against each source)
- **[severity: fragile]** research/table-engine.md:14. "it does what `chf_dt()` does for the web book and Shiny, frozen columns aside". R/chf_dt.R:8-10, :118, :123 and :146 list what `chf_dt()` does, and this claim does not hold for three of those features:
  - Its Excel button: lt has none.
  - Reader-dragged column order (`colReorder = TRUE`, `ColReorder`): lt has none.
  - "a filter box above each column", which includes text columns: `probe_lt_web.R` never measured this. Its table has no plain text column (id, fractional, whole, Date, and an `lt_html()` column), and it counts only `.lti-slider`. `probe_lt_shiny.R` has no text column either.
  - The same file's line 111 says lt has "no Excel button or reader-dragged column order, which the owner dropped as requirements". Line 14 is a compression of 101-118 that drops that condition, and drops the fact that text filters were never measured.
  - Fix: "it does what chef needs from `chf_dt()`, the owner having dropped the Excel button and column reordering", and add that text-column filters were not measured, or measure them.
  - **Rule:** code-check.md, "A proxy is not the property" (numeric and Date sliders measured as the stand-in for "a filter box above each column")
- **[severity: fragile]** planning/active/task_plan.md:111. "No upstream stub: each gap (the wrapper's overflow under paged.js, the padding and header borders, the resize rule outranking a sticky header, the `∞` label) is met by chef's own CSS". The `∞` label is the text of an `<option>` in lt's pager `<select>` (the `pager_menu` column in `results_lt_web.csv`). CSS cannot change an option's text, and no run tried to relabel it. So one of the four gaps has no measured remedy at all. Nothing on the branch shows how chef would show "All", and the decision not to file upstream rests on that remedy. This file goes to the public archive.
  - Fix: drop `∞` from the "met by chef's own CSS" list. Either name it as left as drawn, or as a candidate stub.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a justification that was never measured)
- **[severity: fragile]** research/table-engine/table-engine.Rmd:59-60. The comment says "lt.css gives each a 4 px transparent border on every side but the table's outer edges". lt.css gives header cells only `border-left: var(--bg)` (`:not(:first-child)`) and `border-right: var(--bg)` (`:not(:last-child)`). Their bottom side is `1px solid #888`, and their top side has no 4 px border. So "every side" is contradicted by the bottom side of every last-row header cell, which is not an outer edge of the table. This is the third wording of this sentence (R2 replaced "either side"). The `chef-pad` rule below it zeroes only left and right, so the comment and the code disagree about what is removed. table-engine.md:85 reads "on the sides of the header cells, every side but ...", where "the sides" scopes it to left and right, so it holds.
  - Fix: "a 4 px transparent border on the left and right, except at the table's outer left and right edges".
  - **Rule:** none

## Mechanism and enumeration

**Mechanism.** A sentence names a population (all of chef's print rules, everything `chf_dt()` does, every side of a header cell, each gap, every control, every engine, every clean print). That population is taken from the evidence in hand when the sentence is written. Later, the population changes underneath it, or turns out larger than that evidence: more lt invocations, the `pad=1` page re-rendered, outer header cells, a spanner row, chef's full print-rule list, `chf_dt()`'s full feature list. The prose and the evidence are two lists that agreed on the day of writing. Nobody re-derives the sentence from the population's own source: `results.csv`, `checks.csv`, lt.css, CLAUDE.md's print rules, R/chf_dt.R.

- R1 and R2 found the time-shifted form: the population grew or a file was overwritten.
- This round finds the comparison form: a summary ("same rules as kableExtra", "does what chf_dt() does") is a compression of a measured subset, stated over the full comparison set.

| place (file:line) | claim | evidence | verdict |
|---|---|---|---|
| research/table-engine.md:14 | lt "does what `chf_dt()` does ... frozen columns aside" | R/chf_dt.R:8-10, 118, 123, 146; table-engine.md:111; probe_lt_web.R table has no text column | **contradicted** (finding 2) |
| research/table-engine.md:14, :71, :91-97, :120 | print rules chef carries are paged.js's, not kableExtra's; moving to lt "would not remove them" | table-pdf-page-breaks.md:47 (#38 triggered by kableExtra's inline style); lt's `<table class="lt-table">` has no style; #34/#38/#66 never run with lt | **unmeasured, partly contradicted** (finding 1) |
| research/table-engine.md:26 | clean print of lt's took 2.9-3.4 s | results.csv lt ok paged print_s: 2.9, 3.0, 3.1, 3.3, 3.4 | holds |
| research/table-engine.md:26 | #75's twelve lt invocations each began with a control, all ok in 2.8 s | results.csv control rows 13-24 (2026-12-01), 12 rows, all ok, 2.8; each surviving lt row's run_utc follows one | holds |
| research/table-engine.md:30 | every row is the full comments; 300-char runs hung or printed exactly where these did | results.csv: every lt cut300 row has the status of its full-comment twin (12 pairs of paged rows checked) | holds |
| research/table-engine.md:50 | lt as shipped, 13 cols: 2.9-3.0 s, 7 pages, 106-109 missing, 1 page, 0 split, 1-2 overflow, label raw | checks.csv lt.pdf (109, 2), lt_f9_rowavoid.pdf (106, 1); results.csv 2.9, 3.0; caption_num/xref FALSE | holds |
| research/table-engine.md:51 | visible engines (all three) time out at 9 pt or 6.75 pt rows kept whole, 13 cols | results.csv lt_visible/lt_static/lt_chunkcap at 12/0 and 9/0/avoid, chef_pad FALSE: all timeout | holds |
| research/table-engine.md:52 | visible, 9 pt, 9 cols: 3.3-3.4 s, 31-32 pages, 0-1 missing, 14-21 split, 2-9 overflow, caption beside numbered | checks.csv lt_chunkcap_c9 (31,0,14,2), lt_static_c9 (32,1,21,9), lt_visible_c9 (31,1,18,2); print 3.3/3.4/3.4 | holds (full comments, per :30) |
| research/table-engine.md:53 | chef's spacing, 9 pt, 13 cols: timeout | results.csv 12/0 chef_pad TRUE, all three: timeout | holds |
| research/table-engine.md:54 | chef's spacing, 9 pt, 9 cols: 3.1 s, 18 pages, 1 missing, 6-8 split, 0 overflow | checks.csv *_c9_pad1: (18,1,6,0), (18,1,8,0), (18,1,8,0); print 3.1 x3 | holds |
| research/table-engine.md:55-56 | chef's spacing, 6.75 pt, rows whole: 14 pages, 0/yes/0/0, numbered only with caption beside | checks.csv *_f9_rowavoid_pad1: 14,0,10/10,0,0; chunkcap TRUE/TRUE, others FALSE/FALSE; print 3.1 | holds |
| research/table-engine.md:58 | 44 of 44 web pages for every #1 engine; lt's elsewhere | scoped to #1 (R1 fix) | holds |
| research/table-engine.md:65 | List of Tables empty for every engine | checks.csv lt in_lot all FALSE | holds |
| research/table-engine.md:79 | every lt run has `auto_format = FALSE` | table-engine.Rmd lt switch arms; probes pass it except probe_lt_frozen.R (no ids read there) | holds for the harness |
| research/table-engine.md:82 | as shipped, every run lost 106-110 of 120; all 120 rows in the DOM | checks.csv lt*.pdf 106/109/110; results_lt_paged.csv `lt` rows_before 120 | holds |
| research/table-engine.md:82 | dynamic table built before paged.js starts | results_lt_paged.csv rows_before 120 in `lt`, `lt_visible_*`, `lt_chunkcap_*`; pagedown config.js:5-6, 46 chains an earlier `before` | holds |
| research/table-engine.md:83 | visible lt hangs at 13 cols 9 pt and at 6.75 pt rows whole, where kableExtra printed | results.csv; kableExtra row 6.75 pt rows whole 18 pages | holds |
| research/table-engine.md:84 | 5 px padding alone hangs | findings.md bisection table "wrapper + one rule ... except padding" | holds |
| research/table-engine.md:85 | header borders on the sides, every side but outer edges; 8 px between columns; either alone printed | lt.css `thead th` `:not(:first-child)`/`:not(:last-child)`; findings.md bisection rows (14, timeout, 18, 16 pages) | holds ("sides" = left/right) |
| research/table-engine/table-engine.Rmd:59-60 | 4 px border "on every side but the table's outer edges" | lt.css: left/right only; bottom 1 px #888 | **contradicted** (finding 4) |
| research/table-engine.md:87 | with pad=1, 14 pages, every row, header every page; 9 pt 13 cols still hangs; 5 px padding and sticky computed after pagination | checks.csv; results.csv; results_lt_paged.csv `lt` pad_after 5px, thead_after sticky | holds |
| research/table-engine.md:88 | tall row hangs at 2 and 6 reps with the rule, prints without, same repeats as kableExtra | results_lt_tall_row.csv vs results_tall_row.csv: timeout at (2,TRUE), (6,TRUE) in both | holds |
| research/table-engine.md:89 | own caption not numbered; tidy starts the `<caption` line; caption beside numbered, xref resolves, same page as first row | results_lt_caption.csv; bookdown parse_fig_labels `^\\s*<caption` on line i or i-1, and `lt_export(tidy = TRUE)` puts `<caption>` on its own line, label on the next; results_lt_paged.csv chunkcap 5/5 | holds |
| research/table-engine.md:102-107 | under three settings every result identical; sliders for every numeric and Date column; filter and CSV; HTML cells; All as ∞; 11 px | results_lt_web.csv three rows identical; 4 sliders = id, fractional, whole, day | holds |
| research/table-engine.md:109 | xfun::tojson ignores OutDec from 0.63; lt asks 0.62; bounds snap outward | lt DESCRIPTION `xfun (>= 0.62)`; xfun 0.63.2 `tojson(1.25)` under `,` gives `1.25`; lt-interactive.js:1229-1234 floor/ceil to step | holds (0.63 boundary not checkable locally) |
| research/table-engine.md:110 | Shiny draws, filters, title under both marks | results_lt_shiny.csv | holds |
| research/table-engine.md:114 | four CSS rules and a 16-line script | results_lt_frozen.csv k3_js css_lines 4, js_lines 16 | holds for k = 3 |
| research/table-engine.md:115 | label and body cells held for k = 1, 2, 3, row group too; corner frozen; spanner row needs its own rule | results_lt_frozen.csv head/body shift 0 all cases; top_at_corner frozen; spanner from review-round1 scratch measurement | holds |
| research/table-engine.md:117 | gaps 25-112 px; header over neighbour before scroll; overlap after drag; measured offsets leave none | results_lt_frozen.csv 35.6, 24.6, 35.6/111.9; -44.4/-55.4; k3_js "0 0", 0; pre-scroll overlap from review-round1 scratch | holds |
| research/table-engine.md:128 | lt as shipped ran three settings; visible engines four, each with and without pad=1 | results.csv lt rows: 12/0, 12/9, 9/0/avoid, chef_pad FALSE; visible engines 4 settings x 2 | holds |
| planning/active/findings.md:96 | every visible lt run timed out at 13 cols 12 px and font=9 avoid=1 | results.csv chef_pad FALSE rows | holds |
| planning/active/findings.md:128-138 | 4 sliders, bounds, nothing thrown, 1 row, CSV `197391`, 5 `<b>`, `5 10 ∞`, 11 px | results_lt_web.csv | holds |
| planning/active/findings.md:150-159 | 0 px moves, gaps 35.6/111.9, overlap 44.4/55.4, 4 rules + 16 lines, shift -299 | results_lt_frozen.csv | holds |
| planning/active/findings.md:174-176 | pad=1 caption beside 14 pages 10/10; 120 rows before in every form; tall row hangs at 2 and 6 | checks.csv; results_lt_paged.csv; results_lt_tall_row.csv | holds |
| planning/active/progress.md:24-28 | hangs at 13 cols 9 pt and 6.75 pt rows whole; padding alone; borders beside table rule; meets bar; 4 rules and 16 lines | as above | holds |
| planning/active/task_plan.md:111 | each gap, the `∞` label included, is met by chef's own CSS | pager is an `<option>`; no relabel run | **contradicted** (finding 3) |
| planning/active/task_plan.md:62 | `lt` as shipped ran the first three; visible engines all four, with and without pad=1 | results.csv | holds |
| planning/active/task_plan.md:12 | chf_dt.R 186, chf_kable.R 1,152, chf_kable.js 591 lines | `git show origin/main:<f> \| wc -l` | holds |
| research/table-engine.md:3 | lt 0.5.32, xfun 0.63.2, pagedown 0.25, bookdown 0.48, Chrome 158 | installed versions; CSV `lt`/`chrome` columns | holds |
| research/README.md:10, CLAUDE.md:21, research/table-functions.md:31 | DT maintenance-only; lt measured as successor; the pin stays | consistent with table-engine.md | holds |

The probe code was checked against the chromote rule's callback clause: probe_lt_web.R and probe_lt_shiny.R wait with `Sys.sleep()`. A throw at load is caught by the same pattern in `probe_dt_outdec.R` (results_dt_outdec.csv records noUiSlider's throw), so the empty `exceptions` columns are not vacuous for throws at load.

index, diff and changed files read from file
