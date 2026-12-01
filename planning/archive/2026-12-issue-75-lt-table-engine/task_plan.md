# Task: Evaluate lt as a table engine, print first: DT is maintenance-only (#75)

## Why

DT, chef's engine for the web book and Shiny, is in maintenance-only mode. Its previous maintainer said so in reply to `rstudio/DT#1184` (2026-11-30), our report of filter sliders failing under `options(OutDec = ",")`, so the fix offered there may never be merged. He pointed to **lt** (`yihui/lt`, MIT, on CRAN, imports only xfun), a newer table package that draws both static and interactive HTML tables from one spec, and can export to PDF and PNG through a headless browser.

DT still works, so nothing is urgent. But lt raises a bigger question than a web-engine swap.

## Plan context


DT, chef's web/Shiny engine, is maintenance-only (`rstudio/DT#1184` reply, 2026-11-30), so the `OutDec` pin in `chf_dt()` may be permanent. lt (yihui/lt, MIT, imports only xfun) draws static and interactive tables from one spec. Swapping only the web engine saves little (`R/chf_dt.R` is 186 lines). The complexity is in print: `R/chf_kable.R` (1,152 lines) and `inst/chf_kable/chf_kable.js` (591 lines), almost all of it working around how kableExtra and paged.js interact. So the deciding question is whether an lt table prints the long, wide test table cleanly through pagedown. This is research only: no package code changes. Any switch gets its own issue.

What exploration found that shapes the plan:
- The #1 harness can take lt as two more engines. `research/table-engine/run_engines.R` renders `table-engine.Rmd` per engine, in a callr subprocess with timeouts, to the paged PDF and the web book. Options: `font=`, `ncol=`, `avoid=1` (rows kept whole), `fixed=`, `wrap=`. `check_outputs.R` then reads every PDF and writes `checks.csv`: rows missing, header on every page, rows split, words past the margin, caption number and cross-reference, List of Tables. The results table in `research/table-engine.md` comes from it.
- lt has two ways into a knit (`R/render.R`, `knit_print.lt_tbl`):
  - **Dynamic:** inline `<script>` blocks queue a JSON spec, and the lt runtime builds the table in the browser.
  - **Baked:** with `options(lt.lt_static = list(fragment = TRUE))`, `lt_export()` turns the table into static HTML before the knit writes it.

  The baked form gives paged.js a plain `<table>`, as kableExtra does. The dynamic form only works if the runtime builds the table before paged.js parses the page. Both get tested.
- bookdown numbers a caption only where a line of HTML starts `<caption>(#tab:label)`. The dynamic form writes no such line, so its caption is expected to need what `chf_dt()` does now (`htmlwidgets::prependContent()`, which lt can't use since it isn't an htmlwidget) or the DT run's separate caption chunk in `table-engine.Rmd`. The probe records what happens.
- `research/table-engine/probe_dt_outdec.R` already loads pages in headless Chrome through chromote and counts sliders and thrown errors. The web probes reuse that pattern.
- lt isn't installed. It needs xfun >= 0.62, and xfun 0.60 is installed.

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-30.

- **lt from yihui's r-universe, current version**, as the maintainer recommends (`install.packages(c('lt','xfun'), repos = 'https://yihui.r-universe.dev')`). The version is recorded on every result row. CRAN has an older 0.5. Mechanism: the evaluation should test what the maintainer ships now.
- **Machine change:** this installs lt and upgrades xfun (0.60 to >= 0.62) in the user R library. xfun sits under knitr and rmarkdown everywhere. Approving this plan approves that install.
- **Where results live:** the print results become rows and an "lt" paragraph in `research/table-engine.md`, since that file answers "which engine". The web, Shiny and frozen-column findings go in a new section of the same file, "The web engine after DT". The `research/README.md` row is updated. No new topic file.
- **Excel button and drag-to-reorder columns are not requirements**: owner, 2026-11-30.
- **No upstream posting.** Any lt gap becomes an `upstream-draft` stub, filed per the "Upstream, we are guests" rule, and is not sent.
- **No version bump.** `research/` and `planning/` are in `.Rbuildignore`, so the PR changes nothing in the package (`Bump:` none).

## Phase 0: Set up
- [x] Install lt and xfun from yihui's r-universe; record the versions of lt, xfun, pagedown and Chrome
- [x] Smoke test: one small lt table renders in an `rmarkdown::render()` web page and in a `pagedown::html_paged` page, both the dynamic and the baked form

## Phase 1: Record DT's status
- [x] `research/table-engine.md`: note in "The answer" that the web and Shiny engine (DT) is maintenance-only (2026-11-30), linking the lt section below
- [x] `research/table-functions.md`: change "The pin goes when DT writes the bounds itself" to say DT is maintenance-only and the upstream fix may never land; the pin stays

## Phase 2: Print test (decides the scope)

*Revised after the Plan review (`review-plan.md`): B1, B2, G1-G7, A1, A2, O1, O2, S1 and AC1.*

**Bar for "lt can carry print"** (AC1): match kableExtra's best row in `research/table-engine.md`, meaning 0 rows missing, the header on every table page, 0 rows split, 0 words past the margin, a caption numbered with a resolved reference, and no timeout. A caption route counts if chef could ship it. `in_lot` is FALSE for every raw-HTML engine (#12), so it isn't counted against lt.

- [x] Three engines in `run_engines.R` (four, with `lt_chunkcap` for the caption route; plus `pad=1`, chef's print spacing, after the hang bisection) and `table-engine.Rmd`:
  - `lt`: dynamic, as shipped
  - `lt_visible`: dynamic, with `.lt-wrap { overflow: visible }`, the gt_visible analogue (the smoke test showed that rule alone suffices)
  - `lt_static`: baked through `lt.lt_static`, `method = "browser"` pinned (G5), and visible

  All three get `lt::lt(tab, auto_format = FALSE)` (B1: the default splits ids with a no-break-space thousands mark), plain (not interactive). The 12 px type and full width are set with a document `<style>`, not `lt_css()`, because paged.js moves styles to `<head>` (G3). With no names, the runner runs only #1's engines (B2)
- [x] `probe_lt_paged.R` (G2, G3): load the runner's saved `_paged.html` files in chromote with a `PagedConfig.before` hook. Count `.lt-table tbody tr` before pagination. Read computed font-size, td padding and thead position before and after pagination
- [x] Caption routes (G1):
  - (a) baked with `tidy = TRUE`: dropped, because pandoc printed the indented markup as a code block
  - (b) dynamic with no `lt_header()` and a separate caption chunk, as `chf_caption()` writes it

  Check that the caption prints on the same page as the first row
- [x] Settings matrix (A1), lt engines named on every invocation (`lt` as shipped ran the first three only; the visible engines ran all four, with and without `pad=1`):
  - default (13 columns at 12 px, which is also the "header wider than the text block" case, G7)
  - `font=9 avoid=1`
  - `ncol=9`
  - `font=9 ncol=9`

  Both comment lengths each time. Record the print time or timeout
- [x] Re-run `check_outputs.R` and add the lt rows to the results table in `research/table-engine.md`
- [x] A row taller than a page: `probe_lt_tall_row.R`, an lt copy of `probe_tall_row.R` (`.lt-table tr`, `auto_format = FALSE`). Measure only; don't port chef's handlers. Skipped if lt fails the bar at every setting (S1)
- [x] Commit the PDFs under `out/` as #1 did, and the result CSVs

## Phase 3: Web and Shiny test

*Revised after the Plan review: G1, G8, G9, G11 and G12.*

- [x] `research/table-engine/probe_lt_web.R` (chromote, `probe_dt_outdec.R`'s pattern). Under `OutDec` `.`, `,` and `,` with `scipen = -5`, it reads:
  - range sliders and their bounds, plus cell text (G8: a comma could corrupt the JSON silently; state the xfun floor chef needs)
  - thrown and logged errors
  - whether a slider filters
  - the CSV download after a filter: rows and ids in the file (G9)
  - the page-length menu with All (`pager` with `Inf`) and an HTML cell through `lt_html()` (G12)
  - the cells' computed font-size from `lt_css()` at `chf_font()`'s 11 px
- [x] Numbered caption in the web book, read from the drawn DOM (G1): the caption text, and whether an element with id `tab:engine-table` exists. Both forms and both caption routes
- [x] Shiny (G11), under `.` and `,`:
  - a minimal `lt_output()`/`render_lt()` app in a background R process, on a fixed port, waited on until it answers, then killed
  - in chromote: the table draws; set a filter by script and count visible rows before and after; note what happens to a caption
- [x] Results in `research/table-engine/results_lt_web.csv`

## Phase 4: Frozen left columns, proof of concept

*Revised after the Plan review: G10.*

- [x] `research/table-engine/probe_lt_frozen.R`: an interactive lt table wider than its box. The first *k* columns get `position: sticky`, a cumulative `left` and an opaque background through a document `<style>`. Run *k* = 1, 2 and 3 (`chf_dt()`'s default is 3), with widths fixed by `lt_width()` for *k* > 1
- [x] Measure in chromote, not by eye:
  - each frozen cell's `getBoundingClientRect().left` before and after a horizontal scroll
  - the gap between frozen columns
  - which cell draws on top at a frozen body cell and at the header/column corner (`elementFromPoint`)
  - the same with a spanner row and with an `lt_group()` row group
  - record what a column-resize drag does to the offsets, as a limit
- [x] Note the number of lines of CSS it took

## Phase 5: Verdict
- [x] Write "The web engine after DT" section and the lt print paragraph in `research/table-engine.md`, with a `**Verified:**` line naming the producers; update `research/README.md`'s row
- [x] Verdict (AC2: a positive result still means two lt specs per table, plain for print and interactive for web, chosen by `chf_output()`), one of:
  - lt can carry print and web
  - lt can carry web only
  - not yet, and why

  Plus the list of gaps
- [x] File each gap as an `upstream-draft` stub (unsent). If the verdict is positive, file a chef issue for the switch, carrying the measured requirements. *Done:* #76 (the web switch). No upstream stub filed: nothing blocks chef. The Excel button and column reorder were dropped as requirements; the wrapper's overflow under paged.js, the padding and header borders and the resize rule outranking a sticky header are met by chef's CSS, the frozen offsets by a 16-line script and the caption by `chf_caption()`; the `∞` label and the slider bounds snapping outward are cosmetic. One may help lt's other users: lt asks for xfun >= 0.62, while `tojson()` ignores `OutDec` only from xfun 0.63. Left to the owner whether to stub it (not measured below 0.63)
- [x] If the verdict changes the engine choice, update the engine paragraph in `CLAUDE.md` above the marker; otherwise only the DT status line

## Validation
- [x] Probe scripts run from the repo root with the commands written in their headers; result CSVs regenerate
- [x] `/code-check branch` before the PR (probe scripts, harness edits, research text)
- [x] `lintr` on the touched R files under `research/` (the `.lintr` config applies), compared with `origin/main`
- [x] Every number in the research text traced to a CSV row or a PDF check
- [x] PWF checkboxes match landed work; `/planning-archive`; `/gh-pr-push` into `main`, no bump

