# Code-check round 3: branch `1-pick-the-table-engine-render-one-long-ta` against 1868973

Reviewer: subagent, 2026-11-12. All measurements were taken from the committed PDFs, `results.csv`,
`checks.csv` and `table.csv`, from the gitignored `out/web/*.html`, and from installed package
sources, using scripts in the session scratchpad. Nothing in the repo was run or modified apart
from this file.

## Checklist read

- **code-check.md:** I read the prose of all 14 H3s under `## Mechanisms`, with "A guard's scope,
  escape hatches, and remedies" read in full. I also read the four H3s under "Spreadsheets and
  PDFs", "Documentation Staleness" and the opening of "An assertion that matches an interpolated
  value cannot see the claim around it". That is 20 of 38 H3s read and 18 not read (Security,
  YAML, credentials, idempotent-config and the other rules for tools this diff does not use).
- **code-check-r.md:** I read 8 sections in full:
  - "One very long table cell hangs paged.js, and it presents as a Chrome timeout"
  - "Regenerated binaries churn git even when nothing changed"
  - "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"
  - "`$` on a list partial-matches, so a longer sibling key answers for a missing one"
  - "A duplicate knitr chunk label fails the build, and reading the diff will not find it"
  - "`R CMD build` ships every top-level directory not in `.Rbuildignore`"
  - "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"
  - "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"

  I read every index line. 113 sections were not read in full.
- **code-check-shell.md:** I read 1 section, "`git check-ignore -v` prints the matching pattern, and
  its exit status is not a per-file verdict", plus the index. 70 were not read. The diff carries no
  shell beyond usage comments.
- **code-check-spatial.md:** I read 3 sections: "bcdata: `filter()` translates the calls inside
  it…", "The BC WFS caps an un-paged `GetFeature` at 10,000 features…" and "bcdata returns a
  column whose values are all missing as character…" (`make_table.R` uses bcdata). 91 were not
  read.

## The mechanism

All the round-1 and round-2 defects, and those below, have one shape. A sentence quantifies over a
population ("every", "only", "none", "N of M", a list of conditions under which something
happened). The evidence behind the sentence is a different list that happens to agree with it on
the members someone looked at. There are three ways the lists come apart:

1. **The checker's readable subset stands in for all runs.** A run the checker cannot read
   (labelled "ids wrap") silently leaves the population, while the sentence still says "every row"
   or "5 of the 8". R2's "only engine that put every row" was this shape. Finding 1 is this shape.
   The label hides a whole row lost under the rule chef is going to ship.
2. **A configuration label is derived from the flag's name, not from the CSS that reached the
   table.** R2's flextable "fixed layout" runs, which received only the word wrap, were this shape.
   It recurs for kableExtra: every "fixed layout" run also carried `overflow-wrap: anywhere`
   (Finding 3).
3. **A fix lands at one statement site and not at its siblings.** R1 reworded the width mechanism
   as an inference in point 3 only. The "Why each engine" section still states flextable's wider
   autofit columns as fact (Finding 4). R2's CLAUDE.md instance was the same shape.

The mechanism reaches these places:

- research/table-engine.md :10-15, :23-26, :28-30, :51, :58, :80, :87-88, :112-113, :143-145 and
  :174-178
- CLAUDE.md :25-26
- check_outputs.R's `id_fragments` and `left_col`, which decide what counts as readable and what
  counts as the id column (Findings 8 and 9)

## Findings

- **[severity: bug]** research/table-engine.md:25-26: "With `break-inside: avoid`, every row printed whole and none went missing."
  - This is contradicted by 2 of the 6 PDFs that printed with the rule:
    - `flextable_flat_rowavoid_fixed.pdf` and `flextable_flat_cut300_rowavoid_fixed.pdf` both lack row 64 (id 197446, "Trib to Jamieson", comment "Poison Hill area. Possible Weyrhauser road").
    - Page 13 ends at 197445 with space left below it, and page 14 opens at 197448.
    - "Poison" and "Weyrh" are absent from the text of both PDFs. They are present in `kableExtra_f9_rowavoid.pdf` and `kableExtra_rowavoid_wrap.pdf`, and in both flextable `_paged.html` inputs.
    - So paged.js dropped a whole row under `tr { break-inside: avoid; }`.
  - The four kableExtra PDFs with the rule hold: 120 of 120 ids are recovered and 0 rows are split. The two wrap runs were checked by re-joining wrapped id fragments.
  - The results table (:80) reports the flextable runs as "ids wrap", so the loss is invisible. The Limits (:174-178) name only "a row taller than a page" as the remaining risk of the rule. `chf_kable()` (:143-145) and CLAUDE.md:25-26 ship the rule as the fix for lost cells.
  - The rule chef ships has been observed to lose a whole row, silently. That belongs in Limits and in `chf_kable()`'s issue. Whether it can happen with kableExtra was not tested here.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** research/table-engine.md:23-25: "In 5 of the 8 kableExtra and `fpr_kable` runs that split rows, at least one crossing id went missing."
  - 5 of 8 is true of the runs the checker can read.
  - Two more kableExtra runs split rows, with ids re-joined:
    - `kableExtra_wrap.pdf`: 7 splits, and row 120 (204365) is lost.
    - `kableExtra_cut300_wrap.pdf`: 5 splits, no row lost.
  - So the full population is 6 of 10. The sentence does not say it is restricted to readable runs.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/table-engine.md:28-30: "It printed when it had fewer columns, smaller type, a fixed layout, or `overflow-wrap: anywhere`".
  - The fixed-layout CSS (table-engine.Rmd:44-45) always applied `overflow-wrap: anywhere` too. No run had a fixed layout without it, and the wrap-alone run printed. So "a fixed layout" is not shown to be a condition under which the table printed.
  - The results-table label "kableExtra, 9 pt, fixed layout" (:87-88) omits the word wrap that the flextable label (:80) states.
  - The sentence's subject is the 13-column table "in kableExtra and in flextable". For flextable, smaller type hung (`flextable_flat` font_px 9, timeout, both truncations), and a fixed layout never reached the table (:114-116).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** research/table-engine.md:112-113: "its autofit columns are wider than kableExtra's at the same size, so it hung even at 6.75 pt".
  - No run measured column widths. Both engines' 9-column PDFs sit within the margins, with 0 words past them.
  - This states as fact the width inference that R1 reworded in point 3 (:33-34), at a second site.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/table-engine.md:46: "It has 13 columns and three free-text comments of 606, 732 and 1,495 characters."
  - The table has 114 non-empty comments. 606, 732 and 1,495 are the three that are 600 characters or longer (make_table.R:39-44). As written, the sentence says the table has three comments.
  - **Rule:** none

- **[severity: bug]** research/table-engine.md:51 and :58.
  - :51 says "Each engine rendered one R Markdown page … to two outputs". DT renders to the web book only (run_engines.R:114).
  - :58 says "Every engine is set to 9 pt (12 px) type and full width, except `fpr_kable`". DT gets no type size or width (table-engine.Rmd:96-101).
  - Both universal quantifiers are false for an engine the file names.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:47-48: "(88 characters in this data)".
  - No committed script or output produces this number. make_table.R drops URL comments without reporting their length, and table.csv has none by construction.
  - The number cannot be re-derived from the repo.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine/check_outputs.R:61, :66 and :85-103.
  - `left_col` (the minimum id x across pages, plus 40 pt) assumes the id column never moves right. In `kableExtra_c9.pdf`, page 19, a split row's comment flowed into the id column and widened it, so 199278 prints at x = 151, beyond left_col = 135.
  - Page 19 therefore drops out of `table_pages`, and `prev_page` stays at 18.
  - Pages 20 and 21 are then judged against row 118 instead of row 119. Page 21's split was detected only through the shared words "was", "for" and "further".
  - All three verdicts are right; I checked the page images of pages 19-21. But they are right by coincidence, and a stale `prev_row` can also make a false positive. `kableExtra_wrap.pdf` page 20 has the same shift.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** research/table-engine/check_outputs.R:6-7 and :110-115.
  - `id_fragments` is documented as "ids wrapped across lines, so the id-based counts on this row cannot be read". In four readable runs, every fragment is a number from a split row's comment continuation printed at the left margin:
    - `kableExtra_fixed` 11 ("520", "360", "920", "50", …)
    - `flextable_flat_c9` 11
    - the two cut300 twins, 2 each
  - The research file rightly reports those runs' counts, so the column contradicts its own description. A reader who applies the documented rule to `checks.csv` would discard four readable runs.
  - **Rule:** code-check.md "A proxy is not the property"

## Split-rows checker verified by hand

- `kableExtra_f9.pdf` (checker: 10). I printed, per page boundary, the tokens that triggered the
  checker:
  - The page-6 split (continuation "Structure 16.50 4.1 NA … Coho fry identified below bridge.",
    shifted left) is visible in the image.
  - Pages 7 and 9 have no split in the image. The checker found none on pages 7, 8 and 9.
  - Pages 10-18 trigger on distinctive comment words.
  - Page 18 is the last row's continuation above "After". This agrees with 10.
- `fpr_kable_noscroll_cut300.pdf` (checker: 5). Page 13 has no split in the image. Page 15 shows
  the last row's continuation shifted left above "After the table". This agrees with 5.
- `kableExtra_c9.pdf` pages 19-21: the verdicts are correct, but see the left_col finding above.
- The wrap-only and avoid runs were re-checked with re-joined ids:
  - `kableExtra_rowavoid_wrap` 0 splits, 120 ids
  - `kableExtra_cut300_rowavoid_wrap` 0 splits, 120 ids
  - `kableExtra_wrap` 7 splits, 119 ids (row 120 lost)
  - `kableExtra_cut300_wrap` 5 splits, 120 ids
  - flextable fixed+avoid ×2: 0 splits, 119 ids (row 64 lost)

## Enumeration: research/table-engine.md and the CLAUDE.md project section

| line | claim | source | measured | verdict |
|---|---|---|---|---|
| md:5-6 | gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, pagedown 0.24, bookdown 0.47, DT 0.34.0 | installed packages | same | holds |
| md:4 | "runs 19:59–20:37 UTC" | results.csv run_utc | 19:59:19Z–20:36:54Z | holds |
| md:10-12 | kableExtra "the only engine that printed the full 13-column test table with every row, readable cells, the header repeated on every page, nothing past the margins and a numbered, cross-referenced caption" | checks.csv, PDFs | kableExtra_f9: 0 missing, header 13/13, 0 overflow, caption and xref TRUE. gt: 99-109 missing. flextable at 13 columns: timeout, or words broken plus `??` plus row 197446 lost | holds |
| md:12-13 | with `break-inside: avoid` "it also split no rows" | checks.csv | kableExtra_f9_rowavoid 0, cut300_f9_rowavoid 0 | holds |
| md:13 | "gt printed at most two pages of rows, whatever it was given" | checks.csv table_pages | max 2 over 12 gt PDFs | holds |
| md:14 | "flextable printed only with fewer columns, or with every word allowed to break" | results.csv | flextable ok paged: c9 ×2, fixed(+wrap)+avoid ×2 | holds |
| md:15 | "either way its caption lost its number and the cross-reference printed `??`" | PDF text | all 4: no "Table 1.1:", "Table ?? lists … Table ?? again" | holds |
| md:19-20 | `fpr_kable()` adds `scroll_box()` by default | fpr 1.2.0 source | `scroll = TRUE` | holds |
| md:20-21 | clips "to its first 10 rows. The other 110 rows are missing" | fpr_kable.pdf words | ids of rows 1-10 present, 110 missing | holds |
| md:22-24 | continuation "without the id, stream, road and date, and the end of the row before it can vanish" | page images | kableExtra_f9 p6 continuation starts at crossing type. kableExtra_fixed row 197398 absent | holds |
| md:23-25 | "In 5 of the 8 kableExtra and fpr_kable runs that split rows" | checks.csv plus re-joined ids | 5 of 8 readable runs; 6 of 10 with the two wrap-only runs | unsupported (population unstated) |
| md:25-26 | "With `break-inside: avoid`, every row printed whole and none went missing" | PDFs | kableExtra 4/4 whole and complete; flextable 2/2 lost row 197446 | **wrong** |
| md:27-28 | at 9 pt the 13-column table hung "in kableExtra and in flextable" | results.csv | kableExtra 12 px 13 col timeout ×2; flextable and flextable_flat timeout ×2 each | holds |
| md:28-30 | "It printed when it had fewer columns, smaller type, a fixed layout, or `overflow-wrap: anywhere`" | results.csv, Rmd CSS | kableExtra: all four printed, but "fixed" always included the wrap. flextable: 6.75 pt hung, fixed never applied | unsupported |
| md:30-31 | "the comments' longest word is 17 characters (the table's, a road name, is 19)" | table.csv, whitespace split | 17 `boulder-dominated`; 19 `Chuchinka-Colbourne` (ROAD_NAME) | holds |
| md:32 | hang "with comments cut to 300 characters" | results.csv | kableExtra 300/12/0 timeout | holds |
| md:32-33 | "the 1,495-character comment printed once the columns fit" | kableExtra_f9.pdf text | the comment's last 40 characters are present | holds |
| md:35 | "gt ran off the margin without hanging" | results.csv, PDFs | all gt runs ok; right-hand columns clipped | holds |
| md:39-40 | DT caption numbered and cross-referenced in the web book | web/DT*.html | "Table 1.1: PSCIS…", "Table 1.1 lists/again" | holds |
| md:44 | "120 PSCIS stream crossing assessments since 2019" | table.csv | 120 rows, 2019-06-04 to 2025-04-01 | holds |
| md:46 | "13 columns" | table.csv | 13 | holds |
| md:46 | "three free-text comments of 606, 732 and 1,495 characters" | table.csv | 114 non-empty comments; the three that are 600 characters or longer are 606, 732 and 1,495 | **wrong** (as written) |
| md:47-48 | URL token "88 characters in this data" | none committed | not derivable | unsupported |
| md:49 | "Each run also cut every comment to 300 characters" | results.csv | every non-control configuration has a truncate=300 twin | holds |
| md:51 | "Each engine rendered … to two outputs" | run_engines.R:114 | DT web only | **wrong** (DT) |
| md:53-54 | letter page, 30 mm margins, 10 pt body, caption kept with table | table-engine.css | same | holds |
| md:55 | web book `bookdown::html_document2` | run_engines.R:136 | same | holds |
| md:58 | "Every engine is set to 9 pt (12 px) type and full width, except fpr_kable" | Rmd:59-101 | DT has no size or width | **wrong** (DT) |
| md:59 | fpr_kable `font = 9` read as 9 px | fpr_kable_paged.html | `font-size: 9px` present | holds |
| md:60-61 | 300 s process limit, 120 s chrome_print limit | run_engines.R:116-117 | same | holds |
| md:61 | "a clean print here took 3–6 s" | results.csv print_s, ok non-control | 3.1–5.3 | holds |
| md:61-63 | "Every invocation … began with a control print…; all eight succeeded, in 2.8–3.3 s" | results.csv | 8 control rows, each before its invocation's runs, 2.8–3.3 | holds |
| md:67-68 | "Every row is the full comments" | table vs results | all table rows are truncate=0 runs | holds |
| md:68 | "The 300-character runs hung or printed exactly where these did" | results.csv | status agrees in all 21 pairs | holds |
| md:68-69 | "which rows a split lost differed between the two" | checks.csv | c9: 2 vs 0; f9: 0 vs 1 | holds |
| md:75 | gt 9 pt: ok 3.3 s, 7, 109 of 120, yes (1 page), 0, 1, yes, no | results/checks | same | holds |
| md:76 | gt visible 6.75 pt: ok 3.2 s, 7, 99, yes (2 pages), 0, 53, yes, no | results/checks | same | holds |
| md:77-78 | flextable default, and flat at 9 / 6.75 pt: timeout | results.csv | same | holds |
| md:79 | flextable 9 col: ok 4.9 s, 32, 0, yes, 24, 0, ??, no | results/checks | same (25/25 header) | holds |
| md:80 | flextable 13 col wrap + avoid: ok 5.1 s, 27, ids wrap… | results/checks, PDF | 27 pages; ids re-joined show row 197446 lost | label hides a lost row (Finding 1) |
| md:81 | kableExtra 9 pt 13 col: timeout | results.csv | same | holds |
| md:82 | kableExtra 9 col: 4.2 s, 22, 2, yes, 12, 0, yes, no | results/checks | same | holds |
| md:83 | kableExtra 6.75 pt: 4.2 s, 18, 0, yes, 10, 0, yes, no | results/checks | same | holds |
| md:84 | kableExtra 6.75 pt avoid: 4.2 s, 18, 0, yes, 0, 0, yes, no | results/checks | same | holds |
| md:85 | kableExtra wrap: 4.2 s, 20, ids wrap…, 0 | results/checks | same | holds |
| md:86 | kableExtra wrap + avoid: 4.0 s, 18, ids wrap…, 0 | results/checks | same (re-joined: 120 ids, 0 splits) | holds |
| md:87 | kableExtra fixed: 5.3 s, 46, 1, yes, 28 or more, 0 | results/checks, PDF | same; 197398 truly absent; label omits the word wrap | holds (label: Finding 3) |
| md:88 | kableExtra fixed + avoid: timeout | results.csv | same | holds |
| md:89 | fpr_kable as shipped: 3.1 s, 5, 110, yes (1 page), 0, 0, yes, no | results/checks | same | holds |
| md:90 | fpr_kable(scroll = FALSE): 4.6 s, 18, 0, yes, 10, 0, yes, no | results/checks | same | holds |
| md:93 | scroll box "shows its first 10 rows and nothing more" | fpr_kable.pdf | rows 1-10 | holds |
| md:94 | fixed layout breaks words, "Structu / re", "Passab / le" | kableExtra_fixed words | 113 "Structu", 59 "Passab" | holds |
| md:96-97 | `overflow-wrap: anywhere` gives "19740 / 0" | kableExtra_wrap words | 10 "19740" tokens | holds |
| md:97-98 | missing rows checked against the full text: "the id is not there" | PDF text, whitespace removed | 0 missing ids found in any non-wrap run | holds |
| md:100-101 | web book: "every engine, DT included: 44 of 44 pages" | checks.csv (gitignored HTML) | 44 web rows, all caption and xref TRUE; 3 spot-checked | holds |
| md:105-106 | gt's div has overflow set (`hidden` with FALSE) | gt_paged.html | `overflow-x:hidden;overflow-y:hidden` | holds (`auto` branch not checked) |
| md:107-109 | visible "let it continue for one more page, at 6.75 pt or with 9 columns" | checks.csv | gt_visible c9/f9: 2 table pages; 13 col 9 pt: 1 | holds |
| md:109-110 | gt "right-hand columns were cut off" | gt PDF words | gt.pdf has no "comment" or "habitat" header | holds |
| md:112-113 | flextable "autofit columns are wider than kableExtra's at the same size" | no measurement | none | unsupported |
| md:114-116 | flextable's class rule `table-layout: auto` outranks a page's `fixed` | flextable_flat_rowavoid_fixed_paged.html | `.cl-eefbcfb5{table-layout:auto;width:100%;}` vs `table { table-layout: fixed; … }` | holds |
| md:117-118 | `RepeatingTableHeadersHandler` in pagedown's `hooks.js` | pagedown 0.24 | present | holds |
| md:122-123 | "The List of Tables is empty for every engine"; `loft.lua` | checks.csv in_lot; LoT page; pagedown | 32/32 FALSE; page 3 holds only "List of Tables"; loft.lua present | holds |
| md:174-177 | fixed + avoid hung, whole and cut; wrap + avoid printed in kableExtra and flextable with the 1,495-character comment | results.csv | same | holds |
| md:177-178 | "A row taller than a page is still a risk for the rule chef ships" | — | a lost row is also a risk (Finding 1) | incomplete |
| md:179-180 | `fpr_kable` ignores font_px and renders at 9 px | fpr source, paged HTML | same | holds |
| md:181-184 | eight invocations as listed | results.csv control rows | 8, timestamps consistent with the list | holds |
| CLAUDE:22-24 | kableExtra "the only engine that printed a long, wide table … with every row, readable cells and a numbered caption" | as md:10 | same | holds |
| CLAUDE:24 | "gt stopped after one or two pages of rows" | checks.csv | max 2 | holds |
| CLAUDE:24-25 | "flextable hung or lost its caption number" | results/checks | same | holds |
| CLAUDE:25 | scroll box "clips the table to its first rows" | fpr_kable.pdf | rows 1-10 | holds |
| CLAUDE:25-26 | "keeps rows whole (a split row loses cells)" | PDFs | true of splits; the rule itself lost a row in flextable (Finding 1) | holds, but the caveat is missing |
| CLAUDE:26-27 | too-wide table hung chrome_print(), "most likely because of its width" | stated as inference | — | holds |

## Checked and not a defect

- `results.csv` and `checks.csv` match one to one:
  - 32 ok paged rows ↔ 32 PDFs
  - 44 web rows ↔ 44 web checks
  - every page count agrees
  - no stale PDF exists for a timed-out run
- The knitr chunk labels in table-engine.Rmd are unique. `research`, `planning` and `dev` are in
  `.Rbuildignore`. `out/web` is gitignored, by design. No private path, host or project name
  appears in an added line.
- `ids_missing` could in principle be masked: ids 7924 and 57681 are quoted in their own row's
  comment (R2 checked other rows' cells only). No run currently has such an id present only
  outside the id column. The only two cases are 199278 in kableExtra_c9 and 204365 in
  kableExtra_wrap, and both are column shifts, not quotes.
- `$` reads on the callr result list (`r$render_s`, `r$print_s`, `r$pages`) have no prefix-sibling
  keys, so partial matching cannot answer for a missing one.

## Triage (main session)

| # | Finding | Verdict | Fix |
|---|---------|---------|-----|
| 1 | "With break-inside: avoid every row printed whole" false: flextable runs lost 197446 | Real, confirmed by page order (inside round 1/2's wording) | Scoped to kableExtra; flextable loss stated; chf_kable tests count rows |
| 2 | "5 of 8" holds only for readable runs | Real | Stated as readable runs; wrapped runs now NA in checks.csv |
| 3 | "fixed layout" always carried overflow-wrap; flextable 6.75 pt hung | Real | Per-engine sentence; table labels say "fixed layout and any word may break" |
| 4 | flextable "autofit columns wider" stated as fact | Real | Stated as inference |
| 5 | "three free-text comments" | Real | "114 non-empty comments, three of 600+" |
| 6 | DT not two outputs, not 9 pt | Real | Print engines vs DT stated |
| 7 | "88 characters" has no producer | Real | Number removed |
| 8 | left_col assumes id column never moves right | Real | 80 pt slack |
| 9 | id_fragments counts comment numbers in readable runs | Real | Replaced by ids_wrapped (more than 50 pieces); a join attempt made false ids (hid kableExtra_wrap's lost last row), so it was removed |
