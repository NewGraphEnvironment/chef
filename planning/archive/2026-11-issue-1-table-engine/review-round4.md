# Code-check round 4 (enumeration round) — branch `1-pick-the-table-engine-render-one-long-ta`

Reviewed at `16f01eb` against base `1868973`. Nothing in the repo was modified except this file.
Every probe read the committed PDFs, CSVs and `table.csv` from the main checkout with scratch
scripts (none of `run_engines.R` or `check_outputs.R` was run).

## Checklist read

- **code-check.md** (38 H3): read 16. All 14 under `## Mechanisms` (prose, table rows skipped),
  including "A guard's scope, escape hatches, and remedies" in full; plus "Extracted PDF text
  carries corrupted glyphs, and a tolerant parser turns them into wrong numbers" and "Verify PDF
  links from the annotations, not the extracted text". Not read: 22.
- **code-check-r.md** (121 H3): read 13. "One very long table cell hangs paged.js…", "Read-back
  shape must match write-back shape", "CSV whitespace: `trim_ws` and `strip.white`…", "`$` on a
  list partial-matches…", "`tryCatch()` nests its handlers…", "`sort()` and `order()` collate by
  `LC_COLLATE`…", "`ifelse()` with an all-NA test…", "`tempfile()` lives in the session
  tempdir…", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "A duplicate
  knitr chunk label fails the build…", "`source()`ing a config into the render environment…",
  "Regenerated binaries churn git…", "`paste()` with a zero-length argument…". Not read: 108.
- **code-check-spatial.md** (94 H3): read 3. "bcdata: `filter()` translates the calls inside
  it…", "bcdata returns a column whose values are all missing as character…", "The BC WFS caps
  an un-paged `GetFeature` at 10,000 features…". Not read: 91.
- **code-check-shell.md** (71 H3): read 0 (the diff adds no shell). Not read: 71.

## Findings

- **[severity: bug]** research/table-engine.md:38-39 — "gt ran off the margin without hanging,
  because it never tried to split the table." The causal clause is false for `gt_visible`: at
  6.75 pt and at 9 columns it split the table across two pages (`checks.csv` table_pages = 2,
  header repeated on both; page 6 of `gt_visible_f9.pdf` continues with rows 197389–197401 under
  a repeated header), and it ran past the right margin (53 words past the margin on page 5 of
  `gt_visible_f9.pdf`, x 513–551, the comment column; 9 words in `gt_visible_c9.pdf`), and it did
  not hang (print 3.2 s). The file contradicts itself: line 115 says the override "let it
  continue for one more page". This matters beyond the wording, because the sentence is what
  reconciles gt with the width inference in the same paragraph (and CLAUDE.md:27, "most likely
  because of its width"): gt_visible at 6.75 pt is the one run that was both wider than the text
  block and split by paged.js, and it printed. The inference is accepted as an inference, but the
  run that does not fit it should be named rather than explained away by a false clause. Scope the
  sentence to `gt` with its overflow wrapper (which never split: table_pages = 1 in all six `gt`
  PDFs) and add the gt_visible exception to the inference or to Limits.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a sentence that
    gained a causal link is unsupported until the source is checked; execute a compression against
    each source)

- **[severity: fragile]** research/table-engine/check_outputs.R:114-115 — the comment that
  justifies the `ids_wrapped` threshold states measurements that do not hold: "Readable runs carry
  at most 11 such pieces …; wrapped runs carry 135 or more." Recomputed with the code as committed
  (80 pt slack, `^[0-9]{1,5},?$`): readable runs carry up to **24** (`kableExtra_fixed.pdf`; 17 in
  `flextable_flat_c9.pdf`, 14 in `kableExtra_cut300_fixed.pdf`), and wrapped runs carry **232 or
  more** (232 `flextable_flat_cut300_rowavoid_fixed`, 273, 282, 287, 294, 295). The threshold of 50
  still separates every PDF today (no misclassification), but the documented margin on the readable
  side is half what the comment claims, and the stated cause is incomplete: every PDF carries 2
  pieces from the section number "1" and the prose "120" on the first table page, and fixed-layout
  runs add road-name digits at x = 155 ("3", "0", "1"). A readable fixed-layout or 9-column run
  with a few more split rows would approach 50. Correct the numbers and name what the pieces are.
  - **Rule:** code-check.md, "A guard that fails toward pass" ("A comment stating a property is an
    unexecuted claim … execute it over the population it quantifies over"); "The probe is broken
    before the world is" ("Write the numbers last … re-measure when a fix lands")

- **[severity: fragile]** planning/active/findings.md:40, 46, 64 — the measurement record carries
  numbers round 3 corrected in the research file but not here: line 40 "ok, 2.8 s, in each of the
  six invocations" (results.csv: 8 control rows, 2.8–3.3 s); line 64 "every web page (40 of 40)"
  (checks.csv and results.csv: 44 web rows, all caption and xref TRUE); line 46 "fixed layout all
  print" (every fixed-layout run also carried `overflow-wrap: anywhere`, which round 3 finding 3
  fixed in the research table but not here). `planning.md` makes findings.md part of the archived
  measurement record, so the stale figures will outlive the branch.
  - **Rule:** code-check.md, "A fix lands in one of two callers that share a harness" (a fix in one
    of two places that state the same fact); "Written data outlives the fix" (enumerate every
    artifact quoting a value that changed)

## Required 1: round 3's checker fixes

| item | measured | verdict |
|---|---|---|
| `ids_wrapped` (> 50 pieces) | readable max 24, wrapped min 232; every PDF classified as checks.csv says | classifies correctly; comment wrong (Finding 2) |
| `na_if_wrapped` | applied to ids_missing, table_pages, header_pages, split_rows; overflow, caption, xref, LoT still read (they do not depend on ids) | correct |
| 80 pt `left_col` slack | in every PDF, no id lies between `left_col` and x = 300 (0 ids missed); largest shift in a readable run 151 pt vs left_col 175 (`kableExtra_c9`); in `kableExtra_wrap` (NA run) an id sits at 167 vs left_col 168 | correct today; 1 pt margin only in a run whose columns are NA anyway |
| `split_rows` | rows-kept-whole kableExtra runs read 0; independent checks agree: (a) unique-token page sets show no row on two pages except tokens that also occur in the header/caption ("width", "pscis"); (b) page 12 image of `kableExtra_f9_rowavoid` shows rows whole; quoted ids (6432, 7924, 57681 in their own comments) never print as a bare id word, so they cannot pose as a first id and suppress a split; no ligature glyphs in any PDF | no pass-proxy found |
| missing ids in readable runs | 7 missing ids across 6 runs; each absent from the whitespace- and comma-stripped full text, and each sits at a page boundary (previous id on page p, next on p+1, or the table's last row) | `ids_missing` reads true |
| wrapped runs, reconstructed independently (digit stream in the id column matched against table order) | kableExtra wrap+avoid (whole and cut): 120 of 120; kableExtra_cut300_wrap: 120; kableExtra_wrap: 119 (204365 not found); flextable wrap+avoid (both): 119, missing 197446 only | supports md:25-28; kableExtra_wrap's loss is not claimed anywhere |

## Required 2: enumeration

Sources: R = results.csv, C = checks.csv, T = table.csv, P = PDF words/text/images (own probes),
S = package source. "holds" means measured equal.

### research/table-engine.md

| line | claim | source | measured | verdict |
|---|---|---|---|---|
| 3 | Verified 2026-11-12 | R run_utc | all rows 2026-11-12 | holds |
| 4 | runs 19:59–20:37 UTC | R | 19:59:19–20:36:54 | holds |
| 5-6 | gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, pagedown 0.24, bookdown 0.47, DT 0.34.0 | installed | same | holds (installed now) |
| 10 | kableExtra "the only engine that printed the full 13-column test table with every row, readable cells, header on every page, nothing past the margins and a numbered, cross-referenced caption" | C, P | kableExtra_f9(_rowavoid): 0 missing, header 13/13 and 14/14, overflow 0, caption+xref TRUE; no gt or flextable run meets all | holds |
| 12-13 | one CSS rule; "split no rows" | C, P | f9_rowavoid and cut300_f9_rowavoid split 0; independent checks agree | holds |
| 13 | gt "at most two pages of rows, whatever it was given" | C, P | table_pages max 2 over 12 gt PDFs; rows present 10–21 | holds |
| 14 | flextable printed "only with fewer columns, or with every word allowed to break" | R | ok paged flextable runs: c9 (×2), rowavoid_fixed (×2) | holds |
| 15 | "either way" caption lost its number and xref printed `??` | P | all 4 printed flextable PDFs: "Table ?? lists", "Table ?? again", caption unnumbered | holds |
| 17 | "Three things" | file | 3 items | holds |
| 19-20 | `fpr_kable()` adds `scroll_box()` by default | S | `scroll = TRUE` default; `scroll_box(height = "500px")` | holds |
| 20-21 | clips to "its first 10 rows. The other 110 rows are missing" | P | rows 1–10 present, 110 absent, both fpr_kable PDFs | holds |
| 22-24 | a split row "loses cells"; continuation "without the id, stream, road and date" | P | kableExtra_c9 p12: continuation comment of lost row 125175 with no id/stream/road/date; kableExtra_f9 loses words of 204365 with 0 ids missing | holds |
| 24-25 | "5 of the 8 kableExtra and fpr_kable runs that split rows and whose ids can be read" lost an id | C | 8 runs with split > 0 and readable; missing > 0 in c9, cut300_f9, cut300_fixed, fixed, noscroll_cut300 = 5 | holds |
| 25-26 | kableExtra with `break-inside: avoid` "printed every row whole with none missing, with comments whole and cut" | C, P | 4 printed runs: f9_rowavoid ×2 (0/0), wrap+avoid ×2 (120/120 reconstructed, no row on two pages); fixed+avoid timed out, not printed | holds |
| 27 | "both flextable runs that used it" | R | 2 flextable runs with row_avoid | holds |
| 27-28 | row 197446 missing; "page 13 ends at 197445; no page carries 197446" | P | both runs: p13 last id 197,445, p14 first 197,448; reconstruction 119/120 missing 197446 only | holds |
| 30-31 | at 9 pt 13 columns hung "in kableExtra and in flextable" | R | kableExtra 12/0 timeout ×2; flextable and flextable_flat 12/0 timeout ×4 | holds |
| 31-33 | kableExtra printed with fewer columns, smaller type, or wrap, alone or with fixed | R | c9, f9, wrap, fixed(+wrap) all ok | holds |
| 33-34 | flextable printed only with fewer columns or wrap; at 6.75 pt it hung | R | flextable_flat f9 timeout ×2 | holds |
| 35 | comments' longest word 17; table's 19, a road name | T | 17 "boulder-dominated"; ROAD_NAME 19 "Chuchinka-Colbourne" | holds |
| 36 | hang also with comments cut to 300 | R | cut300 rows timeout where full did | holds |
| 36-37 | the 1,495-character comment printed once the columns fit | P | row 199278 present; all comment words present in kableExtra_c9 and f9 | holds |
| 38 | "no run measured that width directly" | code | no width measurement in harness | holds |
| 38-39 | gt ran off the margin without hanging "because it never tried to split the table" | C, P | gt_visible f9/c9 split to 2 pages, past margin, no hang | **wrong** (Finding 1) |
| 43-44 | DT caption numbered and cross-referenced in the web book | C | DT, DT_cut300 TRUE/TRUE | holds |
| 48 | 120 assessments since 2019 | T | 120 rows; dates 2019-06-04 to 2025-04-01 | holds |
| 50 | 13 columns; 114 non-empty comments | T | 13; 114 (6 NA) | holds |
| 50-51 | three of 600+ (606, 732, 1,495) | T | 606, 732, 1495 | holds |
| 51-53 | URL comments left out | T | 0 comments match `https?://` or `www.` | holds |
| 53 | each run also cut every comment to 300 | R, Rmd | every config has a cut300 twin | holds |
| 55-56 | each print engine two outputs; DT web only | R | DT has only web rows | holds |
| 58-59 | letter page, 30 mm, 10 pt body, caption kept with table | css | same | holds |
| 62-63 | numbered caption, xref before and after, List of Tables | Rmd | `lot: true`, two `\@ref` | holds |
| 63-64 | every print engine 9 pt (12 px), full width, except fpr_kable at 9 px | Rmd, S | gt px(12)/pct(100); flextable 9 pt/width 1; kableExtra font_size 12/full_width; fpr font = 9 | holds |
| 65 | DT keeps its own styling | Rmd | no font set | holds |
| 66-67 | 300 s per process; 120 s chrome_print | run_engines.R | 300, 120 | holds |
| 67 | a clean print took 3–6 s | R | ok paged print_s 3.1–5.3 | holds |
| 67-69 | every invocation began with a control; "all eight succeeded, in 2.8–3.3 s" | R | 8 control rows, all ok, 2.8–3.3 | holds |
| 73-74 | every row is the full comments | table | yes | holds |
| 74-75 | 300-character runs "hung or printed exactly where these did" | R | status identical for all 21 config pairs (42 paged rows) | holds |
| 75 | which rows a split lost differed | C | e.g. c9 2 vs cut300_c9 0; f9 0 vs cut300_f9 1 | holds |
| 81 | gt 9 pt 13 col: ok 3.3 s, 7, 109 of 120, yes (1 page), 0, 1, yes, no | R, C | same | holds |
| 82 | gt visible 6.75 pt: ok 3.2 s, 7, 99, yes (2), 0, 53, yes, no | R, C | same | holds |
| 83 | flextable default 9 pt: timeout | R | timeout | holds |
| 84 | flextable flat 9 or 6.75 pt: timeout | R | both timeout | holds |
| 85 | flextable flat 9 col: 4.9 s, 32, 0, yes, 24, 0, `??`, no | R, C, P | same | holds |
| 86 | flextable flat 13 col wrap avoid: 5.1 s, 27, ids wrap…, 0, `??`, no | R, C, P | same | holds |
| 87 | kableExtra 9 pt 13 col: timeout | R | timeout | holds |
| 88 | kableExtra 9 col: 4.2 s, 22, 2, yes, 12, 0, yes, no | R, C | same; 125175, 125253 absent from text | holds |
| 89 | kableExtra 6.75 pt: 4.2 s, 18, 0, yes, 10, 0 | R, C | same | holds |
| 90 | kableExtra 6.75 pt avoid: 4.2 s, 18, 0, yes, 0, 0 | R, C, P | same | holds |
| 91 | kableExtra wrap: 4.2 s, 20, ids wrap, 0 | R, C | same | holds |
| 92 | kableExtra wrap avoid: 4.0 s, 18, ids wrap, 0 | R, C | same | holds |
| 93 | kableExtra fixed+wrap: 5.3 s, 46, 1, yes, 28 or more, 0 | R, C, P | same; 197398 absent; header on all 30 id pages and the 10 id-less table pages | holds |
| 94 | kableExtra fixed+wrap avoid: timeout | R | timeout | holds |
| 95 | fpr_kable shipped: 3.1 s, 5, 110, yes (1 page), 0, 0, yes, no | R, C | same | holds |
| 96 | fpr_kable(scroll = FALSE): 4.6 s, 18, 0, yes, 10, 0, yes, no | R, C | same | holds |
| 98-99 | gt "runs off the right margin and simply ends" | P | gt.pdf p6: table clipped at the margin, 11 rows then nothing | holds |
| 99 | scroll box "first 10 rows and nothing more" | P | rows 1–10 | holds |
| 100 | "Structu / re", "Passab / le"; 46 pages | P | 113 "Structu", 59 "Passab" in kableExtra_fixed; 46 pages | holds |
| 102-103 | wrap breaks ids "19740 / 0" | P | 10 "19740" words in kableExtra_wrap | holds |
| 103-104 | flextable's loss read from page order | P | as md:27-28 | holds |
| 104-105 | each missing row checked against full text: "the id is not there" | P | 7 of 7 absent from stripped text | holds |
| 107-108 | caption and both xrefs for every engine in the web book, "44 of 44" | C, R | 44 web rows ↔ 44 web checks, all TRUE | holds |
| 112-113 | gt div overflow `hidden` with FALSE, `auto` with TRUE | S, paged HTML | `preprocess_tab_option`: TRUE → auto, FALSE → hidden; HTML `overflow-x:hidden;overflow-y:hidden` | holds |
| 114 | "the table stops at the first page" | C | all six `gt` PDFs table_pages 1 | holds |
| 114-116 | visible: one more page at 6.75 pt or 9 columns, then ended | C | gt_visible f9/c9: 2; 13 col 9 pt: 1 | holds |
| 116-117 | gt's right-hand columns cut off | P | gt_visible_f9 p6 ends at "final score" | holds |
| 118-119 | flextable shadow DOM not split | R | flextable default timeout; flat paginates | holds (mechanism from flextable's `ft.shadow`) |
| 119-120 | hung at 6.75 pt where kableExtra printed; widths inference | R | as stated, inference labelled | holds |
| 121 | paged caption lost number, `??` | P | as md:15 | holds |
| 121-123 | flextable class rule `table-layout: auto` outranks a page's `fixed` | paged HTML | `table-layout:auto;width:100%` on a class vs `table { table-layout: fixed }` | holds |
| 125 | `RepeatingTableHeadersHandler` in pagedown `hooks.js` | S | present | holds |
| 126-127 | both failures "have a remedy" | C | width: c9/f9 print; splits: avoid 0 | holds |
| 129 | List of Tables "empty for every engine" | P | all 32 PDFs' LoT page reads only "List of Tables ii" | holds |
| 130 | `loft.lua` | S | present | holds |
| 141-143 | `chf_dt` defaults `cols_freeze_left = 3, page_length = 10, font_size = "11px"`; `chf_caption(..., tip = TRUE)` | my_dt_table / my_tab_caption source in a report | 3, 10, '11px'; tip_flag = TRUE | holds |
| 150, 155, 169-170 | fpr#96 truncated report; fpr#129 global font_set; fpr#71 List of Tables | gh | titles match (all open; fpr is public) | holds |
| 160 | `my_dt_table()` filter, Buttons (Excel and CSV), frozen columns | Rmd, source | same | holds |
| 168 | Imports knitr, kableExtra, DT, htmltools | dev/dev.R | same four | holds (consistent) |
| 180-181 | one machine, one Chrome, one page size | R | single host run | holds |
| 182-184 | fixed + avoid hung "with comments whole and cut to 300" | R | both timeout | holds |
| 184-185 | same rule with wrap printed "in kableExtra and in flextable, with the 1,495-character comment" | R, P | ok; 199278 present in both kableExtra wrap+avoid and flextable wrap+avoid | holds |
| 187-188 | `fpr_kable` ignores font_px, renders at 9 px | Rmd, S | `font = 9` hardcoded | holds |
| 189-192 | "eight invocations", each listed | R | 8 control timestamps; each block of rows between them matches the listed arguments | holds |

### CLAUDE.md project section (lines 21-28)

| line | claim | source | measured | verdict |
|---|---|---|---|---|
| 22-24 | kableExtra "the only engine" with every row, readable cells and a numbered caption | as md:10 | same | holds |
| 24 | gt "stopped after one or two pages of rows" | C | 1 or 2 | holds |
| 24 | flextable "hung or lost its caption number" | R, P | every flextable run either timed out or printed `??` | holds |
| 25 | scroll box "clips the table to its first rows" | P | rows 1–10 | holds |
| 26 | "a split row loses cells" | P | as md:22-24 | holds |
| 26-27 | a too-wide table hung chrome_print(), "most likely because of its width" | R | stated as inference; gt_visible at 6.75 pt was too wide and printed (Finding 1) | holds as worded; inference omits a counter-run |

### Also checked, not a defect

- No private path, host, client or project name in any added line of the files reviewed. The
  report-repo path used above to read `my_dt_table` is a local lookup, not committed text.
- `write_row()` read-back/write-back shape: reads results.csv with the same columns it writes,
  fills absent diagnostic columns with defaults, and keys control rows by `run_utc`; idempotent.
- `$` reads on callr result lists (`r$render_s`, `r$print_s`, `r$pages`): no prefix-sibling keys.
- Comma stripping in `check_outputs.R` is a targeted digit-comma-3-digit substitution, not a
  strip of all non-digits; no word after it matches an id it was not (no id is printed twice in
  any PDF).
- `make_table.R` passes a plain local variable (`since`) to `bcdata::filter()`, which translates
  fine; 1,916 rows is under the WFS cap and bcdata pages anyway.

Verdict: one wrong claim (Finding 1) and two stale/incorrect recorded numbers (Findings 2, 3).
Every other number and quantifier in the research file and the CLAUDE.md project section holds.

## Triage (main session)

| # | Finding | Verdict | Fix |
|---|---------|---------|-----|
| 1 | "gt ran off the margin without hanging, because it never tried to split the table" false for gt_visible | Real (round 1's rewording, a fix's sibling) | Scoped to plain gt (1 table page in all six PDFs); gt_visible named as the run that does not fit the width inference |
| 2 | ids_wrapped comment numbers wrong (11 / 135) | Real; re-measured 2–24 readable, 232–295 wrapped | Comment rewritten from the measurement |
| 3 | findings.md kept figures round 3 corrected elsewhere | Real | 8 invocations, 2.8–3.3 s; 44 of 44; fixed layout carried overflow-wrap |

Loop end: round 4's enumeration (~95 claims) found one wrong row, now corrected and its
numbers re-measured; every other row holds. Terminated by enumeration, not by a quiet round.
