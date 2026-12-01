# Code-check round 5: branch 75-evaluate-lt-as-a-table-engine-print-firs (base origin/main 6d026fc, HEAD 52e92bf)

## Checklist read

- index: read (R, Shell, Spatial, Conventions headings and first sentences).
- code-check.md, `## Mechanisms`: the section intro and "A guard's scope, escape hatches, and remedies" read in full, `|` rows skipped. That includes "Compression runs both ways", "A justification that was never measured" and "A reviewer's prescribed wording is an unexecuted claim too", which are this round's mechanism. The other 13 Mechanisms H3s were not read in full this round: index only. "Rules that stand alone", Security, and Spreadsheets and PDFs: index only.
- code-check-r.md: none read in full, index only (about 140 headings). Round 5's subject is round 4's fix commit, which changes prose, one R comment and planning text. No R code changed.
- code-check-shell.md: none read, index only. There is no shell in the diff.
- code-check-spatial.md: none read, index only. The diff is not spatial.
- Populations derived from source for this round:
  - chef's print rules and handlers: CLAUDE.md's engine paragraph, inst/chf_kable/chf_kable.css (all 7 rules), the issue refs and hooks in inst/chf_kable/chf_kable.js (#34, #38, #40, #47, #48, #50, #66; `beforeParsed`, `afterParsed`, `onOverflow`), and the issue refs in R/chf_kable.R (#10, #12, #13, #26, #33, #34, #38, #39, #41, #46, #48, #50, #51, #60, #66).
  - chf_dt()'s features: R/chf_dt.R:8-13 and :31-33, plus `opts` at :113-127.
  - lt: the installed source at lt/www/lt.js (spanner markup :626-633, wrapper :817-819) and DESCRIPTION.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** research/table-engine.md:14 and the heading at :71. Round 4's fix dropped the measured scope from both sentences, so each now says more than was measured.
  - :14 now reads "only under the paged.js rules chef carries for kableExtra, plus a caption written by chef, so moving print to it would not shrink chef's print rules". At 853a56f it read "only under four of the paged.js rules ... so moving print to it would save chef little that was measured". The :71 heading went from "only under four of chef's print rules" to "only under kableExtra's print rules and a caption from chef".
  - Both are now claims about every rule chef carries. The runs show lt needs four rules (:91-95), and it printed cleanly (:55) with none of the others. :99 says that #48, #13's split, #10/#50, #34, #38 and #66 never ran, and the clean print still happened. So the measurement does not support "only under" all of chef's rules.
  - "Would not shrink chef's print rules" is a conclusion nothing measured, and the file itself contradicts it:
    - :99 says #38's rule "may not apply" to lt.
    - chef carries rules aimed at kableExtra's own markup that lt would not need. R/chf_kable.R:444-458 strips kableExtra's inline `font-size: initial !important` caption size (#46). :231-232, :266-268 and :534-535 work around kableExtra's `column_spec()` (#33, #41). :420-429 is #60's caption-side rule, written for Bootstrap 5.
    - The verdict at :122 is scoped correctly ("what was measured saves only in having one engine ... chef's handlers were not run"), so :14 and :122 now disagree.
  - Fix: put "the four measured" back on :14 and :71, for example "only under the four paged.js rules measured (no scroll box, width and spacing, rows kept whole, a tall row), plus a caption written by chef, so what was measured would not shrink chef's print code". Or match :122's wording.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": a sentence that gained a quantifier during a rewrite; "A reviewer's prescribed wording is an unexecuted claim too").

- **[severity: fragile]** research/table-engine.md:91. "So the print rules chef carries for kableExtra are paged.js's". Round 4's fix rewrote this from "four of the print rules chef carries are paged.js's" into a claim about all of them, and some members of the set contradict it:
  - #38: :99 says its cause is "paged.js setting aside a table with an inline `style`, which kableExtra writes and lt's table does not". table-pdf-page-breaks.md:47 adds that a plain kable "without the style ... did not" do it. So the rule depends on kableExtra's markup. That is why :99 says it may not apply.
  - #46: R/chf_kable.R:444-458 removes the inline caption size that kableExtra writes.
  - #33 and #41: R/chf_kable.R:231-232, :266-268 and :534-535 work around kableExtra 1.4.0's `column_spec()`.
  - #51: inst/chf_kable/chf_kable.css's padding rules are written at (0,2,3) "above kableExtra's Bootstrap table rules". Their need, a narrow cell, is paged.js's width hang. The selector exists only because of kableExtra.
  - Fix: "the four measured print rules are paged.js's, not kableExtra's, and lt needs each". That was the pre-fix form, with the fourth member corrected.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a quantifier over a population restated from the evidence in hand, not derived from its source: CLAUDE.md, chf_kable.css, R/chf_kable.R).

- **[severity: low]** research/table-engine.md:94. "rows kept whole (without it, lt split 6–8 rows at 9 columns and lost one)".
  - That is true at 9 pt: in checks.csv the `*_c9_pad1` runs split 6, 8 and 8 rows and each lost 1 id.
  - At 9 columns and 6.75 pt, with chef's spacing and no row rule, it does not hold. `lt_chunkcap_f9_c9_pad1` split 0 rows and lost none, and `lt_visible_f9_c9_pad1` and `lt_static_f9_c9_pad1` split 3 each and lost none.
  - The `font=9 ncol=9` runs are not in the results table at :50-56, so a reader cannot check the scope there.
  - The rule's necessity still stands, since 3 rows split. Fix: "at 9 pt and 9 columns".
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a quantifier one member contradicts).

- **[severity: low]** research/table-engine.md:122. "lt can carry the web book and Shiny now, with frozen columns and the caption written by chef" is the verdict, and it drops the conditions that :14 and :114 now carry.
  - Text-column filters were not measured. `chf_dt()` gives every column one (R/chf_dt.R:8, `filter = "top"`).
  - CSV export in Shiny was not measured (R/chf_dt.R:31-33). probe_lt_shiny.R records draw, filter and title only.
  - One more member of chf_dt()'s features is unmeasured and is not listed anywhere: `col_align`, which by default centres every column (R/chf_dt.R:47-48 and :115, `className = "dt-center"`). lt has `lt_align()`, but no probe set or read alignment. So the exception list on :14 is still not the full set of differences.
  - Fix: carry ":14's two caveats, and alignment" into the verdict, or narrow it to "for what was measured". Add alignment to the caveats on :14 and :114.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": round 4's fix landed on :14 but not on the verdict that compresses the same section).

- **[severity: low]** research/table-engine.md:119, "a frozen header cell sat over its neighbour before any scroll", and :117, "in the *k* = 2 spanner case the cell over column 3 stuck as if frozen, over the frozen spanner".
  - Neither observation is in results_lt_frozen.csv or planning/active/findings.md (:145-160). The producer the section names, probe_lt_frozen.R, cannot make them. `edges()` reads only the last header row and the body gaps after the scroll (:120-135), and the probe does not read where the header sits before the scroll.
  - Both come from round 1's reviewer, who ran a scratch probe (planning/active/review-round1.md:26). cec79c4 wrote them into the prose without recording the measurement.
  - :117 can be derived from lt's source. lt.js:626-633 writes the spanner row as one `colspan` cell and then one `.lt-spanner-empty` per column, so `freeze_css()`'s `th:nth-child(2)` picks the empty cell over column 3.
  - :119 cannot be derived from any allowed source. Round 4's table marked :114-118 "holds" against findings.md:150-159, which does not hold this clause.
  - Fix: record round 1's scratch numbers in findings.md (column 2's header at 136-216 px over column 3's at 180-265 px before the scroll; the spanner-row empty cell sticky at 136-221 px over the spanner at 24-180 px), or drop the :119 clause.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" ("A justification that was never measured", in the committed record: a claim with no recorded producer).

- **[severity: low]** planning/active/task_plan.md:111. "No upstream stub: each gap is met by chef's own code ... or is cosmetic ..., and none blocks; none would help lt's other users enough to report". The gap list leaves out members that are neither met nor cosmetic:
  - **lt's xfun floor.** lt's DESCRIPTION has `Imports: xfun (>= 0.62)`. findings.md:131-133 and review-plan.md G8 say `tojson()` honours `OutDec` only from xfun 0.63, and that a comma `OutDec` can corrupt the JSON spec silently (`[1,25, 10,5]` is valid JSON). That is the class of defect chef reported to DT. It reaches lt's other users, not only chef, so "none would help lt's other users" does not hold for it. It is met in chef only by pinning `xfun >= 0.63` (table-engine.md:111). This could not be re-derived here: the installed xfun's NEWS.Rd is a 9-line stub, and 0.62 is not installed.
  - **The Excel button and the column reorder** (table-engine.md:114) were dropped as requirements. They are neither met by chef's code nor cosmetic.
  - Fix: name both. For the xfun floor, either file the `upstream-draft` stub (a floor bump) or say why not.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a quantifier over a set whose members were taken from a parenthetical, not from the source list at table-engine.md:103-120 and review-plan.md's gaps).

## Round-4 fixes, checked against their populations

| round-4 fix | population's source | verdict |
|---|---|---|
| :91-95 four measured rules lt needs (scroll box, width/spacing, rows whole, tall row) | CLAUDE.md engine paragraph; chf_kable.css rules 1, 3-4 and 6-7; results/checks.csv; results_lt_tall_row.csv | each member holds. The lead-in "are paged.js's" over-generalises (finding 2) |
| :97 caption: a rule lt needs and kableExtra does not | R/chf_kable.R:204 (kable writes the caption, bookdown numbers it); results_lt_caption.csv | holds |
| :99 none of chef's handlers ran with lt (#48, #13, #10/#50, #34, #38, #66) | table-engine.Rmd and probe_lt_*.R load no chef code (grep); chf_kable.js hooks; chf_kable.css split/wrap classes | holds. The list is illustrative ("not ..."), and #40 and #47 fall under #48's script. #46's type rule and the R estimate are not handlers ("chef's estimate" is named separately) |
| :14 caveats: text-column filters, Shiny CSV not measured | R/chf_dt.R:8-13, :31-33 | holds on :14. Missing from the verdict at :122, and alignment is missing from both (finding 4) |
| :14, :71 restated print claim | as above | **over-generalised by the fix** (finding 1) |
| :122 verdict | as above | print half holds. Web half lacks the caveats (finding 4) |
| run_engines.R:52-53 bare run | :54 code; main's `engines_all` (8 engines) | holds |
| progress.md:21-24, review-plan.md:11 B2 "in part" | run_engines.R:54 | holds |
| task_plan.md:111 gaps | table-engine.md:103-120; review-plan.md G8 | frozen columns, caption and bounds added (round 4 holds). xfun floor and dropped features still missing (finding 6) |

## Enumeration

Population: every sentence the branch wrote or changed in research/*.md and CLAUDE.md, the comments in research/table-engine/*.R and table-engine.Rmd, and the planning rows from earlier rounds. It is round 4's table re-checked against the current files, plus the sentences 52e92bf wrote. Line numbers are as of 52e92bf.

| place (file:line) | claim | evidence | verdict |
|---|---|---|---|
| research/table-engine.md:3 | lt 0.5.32, xfun 0.63.2, pagedown 0.25, bookdown 0.48, Chrome 158; four lt engines and `pad=1`; six probes | CSV `lt`/`chrome` columns; run_engines.R:36-37; results_lt_shiny shiny 1.14.0 | holds |
| research/table-engine.md:14 (web half) | does what `chf_dt()` does except frozen columns, Excel, reorder; text filters and Shiny CSV not measured | R/chf_dt.R:8-13, :31-33, :47-48 (`col_align`); probes set no alignment | **incomplete**: alignment unmeasured and unlisted (finding 4) |
| research/table-engine.md:14 (print half) | prints only under the paged.js rules chef carries, plus chef's caption; would not shrink chef's print rules | :91-99; :55; R/chf_kable.R:231-232, :266-268, :420-429, :444-458 | **contradicted** (finding 1; round-4 fix regressed the scope) |
| research/table-engine.md:14 | frozen columns take "a few lines of chef's own" | results_lt_frozen.csv css_lines 4, js_lines 16 | holds |
| research/table-engine.md:26 | a clean print of lt's took 2.9–3.4 s | results.csv lt paged ok print_s min 2.9, max 3.4 | holds |
| research/table-engine.md:26 | twelve lt invocations each began with a control, all ok in 2.8 s | results.csv control rows of 2026-12-01 (round 4 re-derived 12) | holds |
| research/table-engine.md:30 | 300-char runs hung or printed where the full ones did | results.csv: every lt timeout has a timeout twin at truncate 300 | holds |
| research/table-engine.md:50 | lt as shipped, 13 columns: 2.9–3.0 s, 7 pages, 106–109 missing, 1–2 overflow, label raw | checks.csv lt.pdf (7, 109, 2), lt_f9_rowavoid.pdf (7, 106, 1); results.csv 2.9, 3.0 | holds |
| research/table-engine.md:51 | visible engines time out at 9 pt or at 6.75 pt with rows whole (13 cols, no pad) | results.csv 12/0 and 9/0/avoid, chef_pad FALSE: 12 timeouts | holds |
| research/table-engine.md:52 | visible, 9 pt, 9 cols: 3.3–3.4 s, 31–32 pages, 0–1 missing, 14–21 split, 2–9 overflow | checks.csv lt_{visible,static,chunkcap}_c9; results.csv 3.4/3.4/3.3 | holds |
| research/table-engine.md:53 | chef's spacing, 9 pt, 13 cols: timeout | results.csv 12/0 chef_pad TRUE: timeout x3 (x2 truncations) | holds |
| research/table-engine.md:54 | chef's spacing, 9 pt, 9 cols: 3.1 s, 18 pages, 1 missing, 6–8 split, 0 overflow | checks.csv `*_c9_pad1` (18/1/8, 18/1/8, 18/1/6); results.csv 3.1 x3 | holds |
| research/table-engine.md:55-56 | chef's spacing, 6.75 pt, rows whole: 14 pages, 0, 10/10, 0, 0; numbered only with the caption beside | checks.csv `*_f9_rowavoid_pad1`; caption_num/xref TRUE only for chunkcap | holds |
| research/table-engine.md:58 | 44 of 44 web pages for every #1 engine; lt's elsewhere | scoped to #1 | holds |
| research/table-engine.md:65 | List of Tables empty for every engine | checks.csv lt `in_lot` all FALSE | holds |
| research/table-engine.md:69 | swapping only the web engine saves little; almost all of chef's code is print | R/chf_dt.R 186 lines; R/chf_kable.R 1,152; chf_kable.js 591 (wc -l) | holds |
| research/table-engine.md:71 | heading: "only under kableExtra's print rules and a caption from chef" | as :14 print half | **contradicted** (finding 1) |
| research/table-engine.md:73-77 | four engines, what each does | run_engines.R:36-37; Rmd :35-54, :90-124 | holds |
| research/table-engine.md:79 | every lt run has `auto_format = FALSE` | Rmd :118, :124. In the Print section, "lt run" means the harness (probe_lt_frozen.R:96 does not set it) | holds in context |
| research/table-engine.md:82 | as shipped, lost 106–110; all 120 in the DOM; dynamic table built before paged.js | checks.csv 106/109/110 (lt_c9 110); results_lt_paged.csv rows_before 120 | holds |
| research/table-engine.md:83 | visible lt hangs at 13 cols 9 pt and at 6.75 pt rows whole, where kableExtra printed; no `fixed=1`/`wrap=1` | results.csv; :43 | holds |
| research/table-engine.md:84 | 5 px padding alone hangs; it is Bootstrap's 5 px that hung kableExtra | findings.md:105-121; chf_kable.css #51 comment | holds |
| research/table-engine.md:85 | 4 px header side borders, not the outer edges; with 1 px padding, borders + table rule hang, either alone prints, no borders 14 pages | findings.md:70-79 (wrapper+2+9+10 timeout; +9+10 18; +2 16; all but padding and 9-10: 14) | holds |
| research/table-engine.md:87 | `pad=1`: 14 pages, every row, header every page, no split, nothing past margin; kableExtra's best row; 9 pt 13 cols hangs; 5 px and sticky survive paged.js | checks.csv; results.csv; results_lt_paged.csv `lt` pad_after 5px, thead sticky | holds |
| research/table-engine.md:88 | tall row hangs at 2 and 6 reps with the rule, prints without it, same as kableExtra | results_lt_tall_row.csv vs results_tall_row.csv (re-read) | holds |
| research/table-engine.md:89 | own caption not numbered; tidy = TRUE gave a code block; caption beside numbered, resolves, same page as first row | results_lt_caption.csv; results_lt_paged.csv chunkcap 5/5; findings.md:99-101 | holds |
| research/table-engine.md:91 | "the print rules chef carries for kableExtra are paged.js's" | :99 (#38 depends on kableExtra's inline style); R/chf_kable.R #33/#41/#46; chf_kable.css #51 selector | **contradicted** (finding 2) |
| research/table-engine.md:91-93, :95 | lt needs no scroll box, width + spacing, a tall row | :82, :84-87, :88 | holds |
| research/table-engine.md:94 | without rows kept whole lt split 6–8 rows at 9 columns and lost one | checks.csv `*_c9_pad1` vs `*_f9_c9_pad1` (0/3/3 split, 0 lost) | **holds at 9 pt only** (finding 3) |
| research/table-engine.md:97 | lt also needs its caption written by chef; bookdown numbers a kable's caption itself | R/chf_kable.R:204; :43; :89 | holds |
| research/table-engine.md:99 | measured = which rules lt needs, set with plain CSS; none of chef's handlers ran (#48, #13, #10/#50, #34, #38, #66) | Rmd and probes load no chef code; probe_lt_tall_row.R toggles only `break-inside` | holds |
| research/table-engine.md:99 | moving print swaps kableExtra's overrides for lt's (wrapper overflow, padding, header borders); estimate and handlers re-aimed | Rmd :51-64; lt.css | holds |
| research/table-engine.md:99 | #38's cause is an inline `style`, written by kableExtra and not by lt's table | table-pdf-page-breaks.md:47; saved `lt_static_f9_rowavoid_pad1_paged.html`: bare `<div class="lt-wrap">` and `<table class="lt-table">`; lt.js:819 | holds (hedged "may not apply") |
| research/table-engine.md:104-110 | three settings identical; sliders for every numeric and Date column; filter + CSV; HTML; `∞`; 11 px | results_lt_web.csv (re-read): 4 sliders, csv_ids 197391, 5 `<b>`, `5 10 ∞`, 11px x3 | holds |
| research/table-engine.md:111 | tojson ignores OutDec from xfun 0.63; lt asks 0.62; bounds snap outward | lt DESCRIPTION `xfun (>= 0.62)`; findings.md:131-133; slider_bounds `1.2..10.5` | holds per findings.md (xfun 0.62 not installed; NEWS.Rd a stub) |
| research/table-engine.md:112 | Shiny draws, filters, title under both marks | results_lt_shiny.csv | holds |
| research/table-engine.md:113 | numbered caption beside the table, as in print | results_lt_caption.csv chunkcap | holds |
| research/table-engine.md:114 | no Excel or reorder (dropped), no frozen columns; text filter not measured | probe tables: numbers, dates, an HTML column | holds; alignment also unmeasured (finding 4) |
| research/table-engine.md:116 | 4 CSS rules + 16-line script; 700 px box, 300 px scroll | results_lt_frozen.csv css_lines max 4, js_lines 16; probe :103, :146 | holds |
| research/table-engine.md:117 | sticky + left + background hold body and label-row header for k = 1, 2, 3 and a group; frozen cell on top at the corner | results_lt_frozen.csv head/body shift 0, top_at_corner frozen | holds |
| research/table-engine.md:117 | k = 2 spanner: the cell over column 3 stuck as if frozen, over the spanner | lt.js:626-633 + probe :71-76 (derivable); measured only in review-round1.md:26 | holds by derivation; no recorded producer (finding 5) |
| research/table-engine.md:118 | `!important` because lt-interactive.css sets `position: relative` on resize-handle headers | probe :67-69; findings.md:147-149 | holds |
| research/table-engine.md:119 | gaps 25–112 px between frozen body cells after the scroll; overlap after a drag; measured offsets leave none | results_lt_frozen.csv frozen_gap_px 24.6/35.6/111.9, gap_after_resize -44.4/-55.4, k3_js 0 0 / 0 | holds |
| research/table-engine.md:119 | a frozen header cell sat over its neighbour before any scroll | not in CSV, findings.md or the probe's measures; review-round1.md:26 only | **unsupported by the record** (finding 5) |
| research/table-engine.md:120 | a row group's label row scrolls with the table | group_cell_shift_px -299 | holds |
| research/table-engine.md:122 | web: lt can carry web and Shiny now | :14, :114 caveats; R/chf_dt.R:47-48 | **drops the caveats** (finding 4) |
| research/table-engine.md:122 | print: needs the measured rules plus chef's caption; saves only in one engine; handlers not run; two specs | :91-99 | holds |
| research/table-engine.md:130 | lt as shipped ran three settings; visible engines four, with and without `pad=1`; frozen script not run with a spanner | results.csv; results_lt_frozen.csv (k3_js cases, no spanner) | holds |
| research/README.md:10 | table-engine.md now also covers lt replacing DT and kableExtra (#75) | table-engine.md:67-122 | holds |
| CLAUDE.md:21 | DT maintenance-only; lt measured as its successor in #75, same file | table-engine.md:14, :122 | holds |
| research/table-functions.md:31 | DT maintenance-only, fix may never land, pin stays | table-engine.md:14 | holds |
| research/table-engine/run_engines.R:14 | bare run: #1's engines (not lt) | :54 | holds |
| research/table-engine/run_engines.R:16-17 | lt runs named on every invocation | :54 | holds |
| research/table-engine/run_engines.R:25-27 | `pad=1`: chef's 1 px cell padding, no caption padding, no header side borders | Rmd :57-64; chf_kable.css | holds |
| research/table-engine/run_engines.R:52-53 | bare run = #1's eight engines as before #75; still re-renders #1 under installed packages | :54; main's `engines_all` (8); render_one() unlink; write_row() key | holds (round-4 fix verified) |
| research/table-engine/table-engine.Rmd:35-40 | lt runs three ways, plus `lt_chunkcap` on top; tidy = TRUE dropped | run_engines.R:36-37; findings.md:99-101 | holds |
| research/table-engine/table-engine.Rmd:41 | with "auto", lt bakes through Node when Node is on PATH | `lt_export()` (round 4) | holds |
| research/table-engine/table-engine.Rmd:47 | type size and full width every engine under test gets | table-engine.md:26 | holds |
| research/table-engine/table-engine.Rmd:52-53 | lt's div has `overflow-x: auto`; the chunk overrides that one rule | lt.css:1 | holds |
| research/table-engine/table-engine.Rmd:58-61 | chef's cell and caption padding (#51); lt.css 4 px left/right header borders, none at the outer edges; kableExtra none; both widen | lt.css; chf_kable.css; findings.md:70-79 | holds |
| research/table-engine/table-engine.Rmd:121-123 | label inside the title as a kable caption; plain; auto_format comment | code | holds |
| research/table-engine/probe_lt_caption.R:1-14 | reads the drawn page; no stems = the four lt engines at defaults | :18 | holds |
| research/table-engine/probe_lt_paged.R:1-21 | hook ahead of config.js; fields; no stems = every lt*_paged.html | code; results_lt_paged.csv | holds |
| research/table-engine/probe_lt_tall_row.R:1-8 | 20 rows, 9 px, full width, visible, chef spacing; with and without the rule; 90 s | code; results_lt_tall_row.csv 90.6 s timeouts | holds |
| research/table-engine/probe_lt_web.R:1-19, :36, :84 | table columns, measures, CSV promise as chf_dt()'s | code; R/chf_dt.R:9 | holds |
| research/table-engine/probe_lt_shiny.R:1-11 | app, filter leaves the largest id, process killed | code; results_lt_shiny.csv | holds |
| research/table-engine/probe_lt_frozen.R:1-29, :38-39, :64-76, :118-119 | fields, `:nth-child` spanner limit, `!important` reason, edges read the last header row | code; lt.js:626-633 | holds |
| planning/active/findings.md:96-98 | every visible lt run timed out at 13 cols 12 px and `font=9 avoid=1` | results.csv chef_pad FALSE | holds |
| planning/active/findings.md:126-138 | 4 sliders, bounds, nothing thrown, 1 row, CSV `197391`, 5 `<b>`, `5 10 ∞`, 11 px | results_lt_web.csv | holds |
| planning/active/findings.md:148-159 | 0 px, gaps 35.6/111.9, overlap 44.4/55.4, 4 rules + 16 lines, shift -299 | results_lt_frozen.csv | holds |
| planning/active/findings.md:172-176 | pad=1 caption beside 14 pages 10/10; 120 rows before; tall row hangs at 2 and 6 | checks.csv; results_lt_paged.csv; results_lt_tall_row.csv | holds |
| planning/active/progress.md:21-24 | B1 fixed; B2 narrowed only, a bare run still re-renders #1 | run_engines.R:52-54 | holds (round-4 fix verified) |
| planning/active/progress.md:25-30 | hangs; padding alone; borders beside the table rule; meets bar; 4 rules + 16 lines | as above | holds |
| planning/active/review-plan.md:11 | B2 folded in part | run_engines.R:54 | holds |
| planning/active/task_plan.md:111 | each gap met by chef's code or cosmetic; none would help lt's other users | table-engine.md:111, :114; review-plan.md G8; lt DESCRIPTION | **incomplete** (finding 6) |
| planning/active/task_plan.md:62 | `lt` as shipped ran three settings; visible engines four, with and without pad=1 | results.csv | holds |
| planning/active/task_plan.md:12 | chf_dt.R 186, chf_kable.R 1,152, chf_kable.js 591 lines | wc -l (re-measured) | holds |

## The author's check of the fixes to round 5 (2026-12-01)

Each sentence round 5 flagged was either cut back to what was measured (the three that had been reworded once already) or fixed, then checked against its source:

| place | now says | evidence | verdict |
|---|---|---|---|
| research/table-engine.md:14 | a pointer to the lt section, with no claim | none needed | holds |
| research/table-engine.md, "### Print" | a bare heading | none needed | holds |
| research/table-engine.md, first line of the rule list | "lt needed each of these four rules to print cleanly" | as shipped, 106-110 ids missing (checks.csv `lt*.pdf`); visible runs without `pad=1` time out (results.csv); `*_c9_pad1` split 6-8 rows; `probe_lt_tall_row.R` hangs with rows kept whole | holds |
| rows kept whole | "split 6-8 rows at 9 pt and 9 columns and lost one" | checks.csv `lt_{chunkcap,static,visible}_c9_pad1.pdf`: split 6/8/8, ids missing 1/1/1 | holds |
| frozen-column spanner sentence | a spanner row would need its own rule; the probe measures the column-label row only | `probe_lt_frozen.R` `edges()` reads `hr[hr.length - 1]`; lt writes a spanner cell spanning its columns | holds |
| fixed-offset sentence | gaps of 25-112 px after the scroll, overlap after a resize drag | results_lt_frozen.csv: 24.6, 35.6, 111.9; -44.4 / -55.4 (the header-overlap clause, recorded only in round 1's scratch probe, was cut) | holds |
| verdict | "on what was measured", naming text-column filters, the Shiny CSV and column alignment as unmeasured | probe_lt_web.R has no text column; probe_lt_shiny.R sets no download; no probe sets alignment | holds |
| task_plan.md upstream decision | nothing blocks; dropped, met or cosmetic per gap; lt's xfun floor left to the owner | lt DESCRIPTION `xfun (>= 0.62)`; xfun NEWS 0.63 "`tojson()` is now immune to `options(OutDec)`" | holds |

With these, every row of round 5's two tables (86 rows: round 4's fixes, and every sentence the branch wrote or changed in research/*.md, CLAUDE.md and the comments of the harness and probes) holds against its source.
