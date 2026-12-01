# Code-check round 4: branch 75-evaluate-lt-as-a-table-engine-print-firs (base origin/main 6d026fc)

## Checklist read

- index: read in full (R, Shell, Spatial, Conventions).
- code-check.md, `## Mechanisms`: three H3s read in full, `|` rows skipped: "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies". The last one's "Compression runs both ways", "A justification that was never measured" and "A reviewer's prescribed wording is an unexecuted claim too" passages name this round's mechanism. The other 11 Mechanisms H3s were read only to their first paragraph: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". The rest of the file was not read in full ("Rules that stand alone", Security, Spreadsheets and PDFs), index only.
- code-check-r.md: none read in full this round, index only (about 140 headings). The diff ships nothing in the package. Its R code is research harness and chromote probes, and round 3 read the chromote, paged.js-hang, `on.exit()` and `chrome_print()`-TMPDIR rules against the same files. This round's change to those files is comments only.
- code-check-shell.md: none read, index only. The diff has no shell.
- code-check-spatial.md: none read, index only. The diff is not spatial.

## Findings

- **[severity: medium]** research/table-engine/run_engines.R:52-53, and planning/active/progress.md:20-21.
  - The run_engines.R comment says: "With no names, #1's engines only: the lt engines (chef#75) run when named, so a bare run never re-renders #1's evidence under newer packages". progress.md says the plan review's blocker B2, "a bare harness run would overwrite #1's evidence", was "confirmed and fixed".
  - The code is `engines <- if (length(args) >= 1) args else engines_all[!startsWith(engines_all, "lt")]`. With no arguments that is exactly #1's eight engines. A bare run (the first Usage line, `# #1's engines (not lt)`) therefore re-renders every #1 engine under the packages this branch installed (pagedown 0.25, bookdown 0.48, xfun 0.63.2, Chrome 158). `render_one()` unlinks and rewrites each PDF in `out/`, and `write_row()` replaces each #1 row in `results.csv` by key.
  - review-plan.md:11 names that hazard as B2. The fold changed only whether a bare run also includes lt, which was never B2's danger. So the comment states a protection the code does not give, and the PWF record calls the blocker fixed.
  - These are the committed evidence for table-engine.md's #1 rows. git keeps them, but the overwrite is silent, and table-engine.md:3 dates those rows to pagedown 0.24 and Chrome 157.
  - Fix, either way:
    - Make a bare run refuse. For example, require at least one engine name, or stop when the installed pagedown is not the version #1's rows record.
    - Or reword the comment: the lt engines are kept out of a bare run so that running them never touches #1's rows; a bare run still re-renders #1's engines under whatever is installed. Then change progress.md's "fixed" to match.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a justification that was never measured: a present-tense claim about a live guard, never executed against the code beside it).

- **[severity: fragile]** research/table-engine.md:91-95, with :14, the heading at :71, and :120. The list of "four of the print rules chef carries [that] are paged.js's, not kableExtra's, and lt needs each of them" is wrong in both directions. Line 14 calls them "four of the paged.js rules chef carries for kableExtra", and :120 calls them "the same four rules as kableExtra".
  - **It has one member it should not have: "a numbered caption written by chef".**
    - chef does not write kableExtra's caption. `chf_kable()` passes `caption = caption_text` to `knitr::kable()` (R/chf_kable.R:204 on main), and bookdown numbers it with no chef step. The results table at :43 shows kableExtra's caption and cross-reference as "yes".
    - The caption written beside the table is chef's route for DT. :89 says so itself ("chef's `chf_caption()` route, as for DT").
    - The rule is also bookdown's label rewrite, not paged.js's.
    - So this is a rule lt needs and kableExtra does not: a cost of moving to lt, not a rule the two share.
  - **It leaves out a member: rows kept whole.**
    - That rule is chef's rule 2 at :11, and the first rule in inst/chf_kable/chf_kable.css (`.chf-kable tr { break-inside: avoid; }`).
    - lt's clean print (:55, `*_f9_rowavoid_pad1`) ran with it.
    - Without it lt splits rows. In checks.csv, the 9-column `pad=1` runs `lt_visible_c9_pad1`, `lt_static_c9_pad1` and `lt_chunkcap_c9_pad1` have split_rows 8, 8 and 6, and each loses 1 id. The bar (task_plan.md:48) requires 0 rows split.
    - The list bullet "a row taller than a page" covers only the second half of :11's rule.
  - So "only under four" undercounts the rules the clean print needed, and "the same four rules as kableExtra" includes one that kableExtra does not use.
  - Round 3's prescribed list ("scroll box, width and spacing, a tall row, the caption") was adopted without checking it against chef's own rule list. The verdict's direction ("not yet worth it" for print) survives, but its stated reason does not.
  - Fix:
    - The shared rules: no scroll box; the text width and cell spacing; rows kept whole; a row taller than a page.
    - Separately: lt also needs its caption written beside the table, as DT does, which kableExtra does not need.
    - Carry the same change into :14, :71 and :120.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" ("A reviewer's prescribed wording is an unexecuted claim too"; a compression executed against itself, not against each source).

- **[severity: fragile]** research/table-engine.md:14 against :112. Round 3's finding 2 asked for the text-filter caveat on line 14. The caveat landed only at :112 ("A filter on a text column, which `chf_dt()` gives every column, was not measured").
  - Line 14 still reads: "for the web book and Shiny it does what `chf_dt()` does except frozen columns ... and the Excel button and reader-dragged column order". That is a claim over every column's filter, and the same file says the text-column case was not measured.
  - A second member is also unmeasured. `chf_dt()` documents CSV export in Shiny (R/chf_dt.R, the `renderDT(..., server = FALSE)` paragraph). probe_lt_shiny.R sets no `download` and records draw, filter and title only (results_lt_shiny.csv). So "for ... Shiny it does what `chf_dt()` does" covers an export nobody ran.
  - Fix: add the condition on line 14 ("text-column filters and Shiny's CSV export were not measured"), or narrow the claim to what the probes covered.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": a condition dropped when promoting :112 into the summary).

- **[severity: fragile]** research/table-engine.md:97 ("Three of chef's handlers were not run with lt: ... #34, ... #38 ... and ... #66") and :120 ("whether #34, #38 and #66 carry over is untested").
  - None of chef's print handlers was run with lt:
    - `chf_kable.js` was never loaded.
    - No `chf-kable-split` class was applied: probe_lt_tall_row.R toggles only `break-inside: avoid`, not #13's `break-before: page` and first-row-in-place rules.
    - The too-wide remedy of #10 and #50 (words may break, 2.5 em floor) was not run: :83 says "lt ran neither `fixed=1` nor `wrap=1`".
    - The browser re-layout of #48 was not run.
  - "Three of chef's handlers were not run" reads as if the rest were run, and the verdict's "whether #34, #38 and #66 carry over is untested" reads as if the others were tested.
  - What the runs measured is that lt needs those four (five, per the finding above) behaviours. Whether chef's code for them works on lt's markup was not measured. :97's own "would have to be re-aimed" admits this.
  - Fix:
    - Name what was measured: lt needs these rules.
    - Name what was not: none of chef's handlers was run with lt; three of the conditions they handle (#34, #38, #66) were not even set up.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (enumerate the population from its source, here CLAUDE.md's print-rule list and chf_kable.css, not from the reviewer's list).

- **[severity: low]** planning/active/task_plan.md:111. "each gap is met by chef's own CSS (...) or is cosmetic (the pager draws All as `∞` ...)". Measured from table-engine.md's own list, the gaps include members that are neither:
  - lt has no frozen columns. They take four CSS rules plus a 16-line script with a `ResizeObserver` (:114 and :117; results_lt_frozen.csv `js_lines` 16).
  - lt's own caption is not numbered. That is met by `chf_caption()` in R (:89).
  - Slider bounds snap outward (1.25 shows as 1.2, :109). That one is unlisted.
  - The no-upstream-stub decision rests on this sentence, and the file goes to the public archive.
  - Fix: "met by chef's own CSS, script or R, or cosmetic", and name the frozen columns, the caption and the bounds.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a quantifier over a set whose members were taken from a parenthetical, not from the source list).

## Enumeration

Population: every sentence in the branch's diff of research/*.md, CLAUDE.md, the comments in research/table-engine/*.R and table-engine.Rmd, plus round 3's planning rows. Line numbers are as of 853a56f.

| place (file:line) | claim | evidence | verdict |
|---|---|---|---|
| research/table-engine.md:14 | lt does what `chf_dt()` does except frozen columns, Excel button, column order | :112 says text filters were not measured; probe_lt_shiny.R has no download; R/chf_dt.R Shiny export paragraph | **contradicted** (finding 3; R3 fix incomplete) |
| research/table-engine.md:14, :71, :91-95, :120 | lt prints only under four of the paged.js rules chef carries for kableExtra / "the same four rules as kableExtra" | R/chf_kable.R:204 (kable writes the caption); :43; :89; chf_kable.css first rule; checks.csv `*_c9_pad1` split 6-8, 1 missing | **contradicted** (finding 2) |
| research/table-engine.md:97, :120 | three of chef's handlers (#34, #38, #66) were not run with lt; their carry-over is untested | chf_kable.js never loaded; probe_lt_tall_row.R CSS; :83 no `wrap=1`; CLAUDE.md #10/#13/#48/#50 | **misleading by compression** (finding 4) |
| research/table-engine.md:97 | #38's cause, an inline `style`, is written by kableExtra and not by lt's table | table-pdf-page-breaks.md:47; lt.js:541 writes `style` only when a table width is set; saved `lt_static_f9_rowavoid_pad1_paged.html` has a bare `<table class="lt-table">` | holds as run (hedged "may not apply") |
| research/table-engine.md:97 | moving print swaps kableExtra's overrides for lt's (wrapper overflow, padding, header borders) | :82-87; lt.css lines 1, 6, 33-34 | holds |
| research/table-engine.md:3 | lt 0.5.32, xfun 0.63.2, pagedown 0.25, bookdown 0.48, Chrome 158; four lt engines and `pad=1` | CSV `lt`/`chrome` columns; run_engines.R engines_all | holds |
| research/table-engine.md:26 | a clean print of lt's took 2.9-3.4 s | results.csv lt paged ok print_s range 2.9-3.4 (re-derived) | holds |
| research/table-engine.md:26 | twelve lt invocations each began with a control, all ok in 2.8 s | results.csv control rows 12-23 (2026-12-01), 12 rows, ok, 2.8 (re-derived) | holds |
| research/table-engine.md:30 | 300-char runs hung or printed where the full ones did | R3 pairwise check; 18 lt timeouts = 3 engines x 3 settings x 2 truncations (re-derived) | holds |
| research/table-engine.md:50 | lt as shipped: 2.9-3.0 s, 7 pages, 106-109 missing, 1-2 overflow, label raw | checks.csv lt.pdf (7, 109, 2), lt_f9_rowavoid.pdf (7, 106, 1); results.csv 2.9, 3.0 | holds |
| research/table-engine.md:51 | visible engines time out at 9 pt or at 6.75 pt with rows whole, 13 cols | results.csv 12/0 and 9/0/avoid, chef_pad FALSE: all timeout | holds |
| research/table-engine.md:52 | visible, 9 pt, 9 cols: 3.3-3.4 s, 31-32 pages, 0-1 missing, 14-21 split, 2-9 overflow | checks.csv lt_*_c9; results.csv 3.3/3.4/3.4 | holds |
| research/table-engine.md:53 | chef's spacing, 9 pt, 13 cols: timeout | results.csv 12/0 chef_pad TRUE: timeout x3 | holds |
| research/table-engine.md:54 | chef's spacing, 9 pt, 9 cols: 3.1 s, 18 pages, 1 missing, 6-8 split, 0 overflow | checks.csv `*_c9_pad1`; results.csv 3.1 x3 | holds |
| research/table-engine.md:55-56 | chef's spacing, 6.75 pt, rows whole: 14 pages, 0, 10/10, 0, 0; numbered only with the caption beside | checks.csv `*_f9_rowavoid_pad1`; chunkcap TRUE/TRUE, others FALSE | holds |
| research/table-engine.md:58 | 44 of 44 web pages for every #1 engine; lt's elsewhere | scoped to #1 | holds |
| research/table-engine.md:65 | List of Tables empty for every engine | checks.csv lt `in_lot` all FALSE | holds |
| research/table-engine.md:69 | swapping only the web engine saves little; almost all of chef's code is print | task_plan.md:12 (186 vs 1,152 + 591 lines) | holds |
| research/table-engine.md:79 | every lt run has `auto_format = FALSE` | Rmd switch arms; in the Print section, "lt run" means the harness runs (probe_lt_frozen.R does not set it) | holds in context |
| research/table-engine.md:82 | as shipped, lost 106-110 of 120; all 120 in the DOM; dynamic table built before paged.js | checks.csv 106/109/110; results_lt_paged.csv rows_before 120 | holds |
| research/table-engine.md:83 | visible lt hangs at 13 cols 9 pt and at 6.75 pt rows whole; neither `fixed=1` nor `wrap=1` | results.csv; run settings at :128 | holds |
| research/table-engine.md:84 | 5 px padding alone hangs | findings.md bisection | holds |
| research/table-engine.md:85 | 4 px borders on the header cells' sides, not the outer edges; 8 px between; either alone printed | lt.css:3, :33-34; findings.md bisection | holds |
| research/table-engine.md:87 | `pad=1`: 14 pages, every row, header every page; matches kableExtra's best row; 9 pt 13 cols hangs; 5 px and sticky survive paged.js | checks.csv; results.csv; results_lt_paged.csv | holds (against the AC1 bar's columns) |
| research/table-engine.md:88 | tall row hangs at 2 and 6 reps with the rule, prints without it, same as kableExtra | results_lt_tall_row.csv vs results_tall_row.csv (re-read) | holds |
| research/table-engine.md:89 | own caption not numbered; tidy = TRUE gave a code block; caption beside is numbered, on the first row's page | results_lt_caption.csv; results_lt_paged.csv | holds |
| research/table-engine.md:102-108 | three settings identical; sliders for every numeric and Date column; filter + CSV; HTML; `∞`; 11 px | results_lt_web.csv (re-read); 4 sliders = id, fractional, whole, day | holds |
| research/table-engine.md:109 | tojson ignores OutDec from xfun 0.63; lt asks 0.62; bounds snap outward | lt DESCRIPTION; findings.md (resolveSpec) | holds |
| research/table-engine.md:110 | Shiny draws, filters, title under both marks | results_lt_shiny.csv | holds |
| research/table-engine.md:112 | no Excel or reorder (dropped), no frozen columns; text-column filter not measured, probes filter numbers and dates | probe_lt_web.R table (html column only as text); probe_lt_shiny.R table | holds (R3 fix) |
| research/table-engine.md:114-118 | 4 CSS rules + 16-line script; k = 1, 2, 3 and group hold; spanner needs its own rule; `!important`; gaps 25-112 px; ResizeObserver leaves none | results_lt_frozen.csv; findings.md:150-159 | holds |
| research/table-engine.md:128 | lt as shipped ran three settings; visible engines four, with and without `pad=1` | results.csv aggregate (re-derived) | holds |
| research/README.md:10 | table-engine.md now also covers whether lt could replace DT and kableExtra (#75) | table-engine.md:67-120 | holds |
| CLAUDE.md:21 | DT maintenance-only; lt measured as its successor in #75, same file | table-engine.md:14, :120 (web verdict) | holds |
| research/table-functions.md:31 | DT maintenance-only, fix may never land, pin stays | table-engine.md:14 | holds |
| research/table-engine/run_engines.R:14 | bare run: #1's engines (not lt) | line 54 code | holds |
| research/table-engine/run_engines.R:16-17 | lt runs named on every invocation | line 54 code | holds |
| research/table-engine/run_engines.R:25-27 | `pad=1`: chef's 1 px cell padding, no caption padding, no header side borders | table-engine.Rmd chef-pad chunk; chf_kable.css | holds |
| research/table-engine/run_engines.R:52-53 | "so a bare run never re-renders #1's evidence under newer packages" | line 54 code; render_one() `unlink(pdf)`; write_row() key replace | **contradicted** (finding 1) |
| research/table-engine/table-engine.Rmd:35-39 | lt "runs three ways", plus `lt_chunkcap` as a caption route "on top" | four engines in engines_all | holds (three plus one, matching "four ways" at :73) |
| research/table-engine/table-engine.Rmd:38-39 | tidy = TRUE dropped: pandoc reads indented HTML as code | table-engine.md:89 | holds |
| research/table-engine/table-engine.Rmd:40 | with "auto", lt bakes through Node whenever Node is on PATH | `lt_export()`: `node = has_node() && method[1L] != "browser"` | holds |
| research/table-engine/table-engine.Rmd:45 | type size and full width every engine under test gets | :26 | holds |
| research/table-engine/table-engine.Rmd:49-50 | lt's div has `overflow-x: auto`; the chunk overrides that one rule | lt.css:1 | holds |
| research/table-engine/table-engine.Rmd:58-61 | chef-pad: chef's cell and caption padding; lt.css 4 px left and right borders, none at outer edges, 8 px between; kableExtra none | lt.css:3, :33-34; chf_kable.css padding rules | holds (R3 fix verified) |
| research/table-engine/table-engine.Rmd (switch) | label inside the title as a kable caption; plain, not interactive; `auto_format` comment | code | holds |
| research/table-engine/probe_lt_caption.R:1-14 | reads the drawn page; no stems means the four lt engines at defaults | line 18 | holds |
| research/table-engine/probe_lt_paged.R:1-21 | hook ahead of config.js; fields; no stems means every lt*_paged.html | code; pagedown config.js chaining (R3) | holds |
| research/table-engine/probe_lt_tall_row.R:1-8 | 20 rows, 9 px, full width, visible, 1 px padding, no header side borders; with and without the rule; 90 s | page.css lines in the code | holds |
| research/table-engine/probe_lt_web.R:1-19, :36, :77-84 | table columns, measures, CSV promise as chf_dt()'s | code; R/chf_dt.R doc | holds |
| research/table-engine/probe_lt_shiny.R:1-11 | app, filter leaves the largest id, process killed | code (`on.exit(p$kill())` inside `probe()`) | holds |
| research/table-engine/probe_lt_frozen.R:1-29, :38-39, :64-86, :119-166 | fields, `:nth-child` spanner limit, `!important` reason, resize | code; lt-interactive.css (R3) | holds |
| planning/active/findings.md:95-97 | every visible lt run timed out at 13 cols 12 px and `font=9 avoid=1` | results.csv chef_pad FALSE | holds |
| planning/active/findings.md:126-138 | 4 sliders, bounds, nothing thrown, 1 row, CSV `197391`, 5 `<b>`, `5 10 ∞`, 11 px | results_lt_web.csv | holds |
| planning/active/findings.md:148-159 | 0 px, gaps 35.6/111.9, overlap 44.4/55.4, 4 rules + 16 lines, shift -299 | results_lt_frozen.csv | holds |
| planning/active/findings.md:172-176 | pad=1 caption beside 14 pages 10/10; 120 rows before; tall row hangs at 2 and 6 | checks.csv; results_lt_paged.csv; results_lt_tall_row.csv | holds |
| planning/active/progress.md:20-21 | both plan-review blockers "confirmed and fixed" | B2 not fixed, per run_engines.R:54 | **contradicted** (finding 1) |
| planning/active/progress.md:22-28 | hangs; padding alone; borders beside the table rule; meets bar; 4 rules + 16 lines | as above | holds |
| planning/active/task_plan.md:111 | each gap is met by chef's own CSS or is cosmetic | table-engine.md:89, :109, :114 (frozen columns need a script; caption is R; bounds unlisted) | **contradicted** (finding 5; R3's `∞` fix holds) |
| planning/active/task_plan.md:62 | `lt` as shipped ran three settings; visible engines four, with and without pad=1 | results.csv | holds |
| planning/active/task_plan.md:12 | chf_dt.R 186, chf_kable.R 1,152, chf_kable.js 591 lines | R3 measurement | holds |

index, diff and changed files read from file
