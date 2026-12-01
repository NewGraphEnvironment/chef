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
- [ ] Install lt and xfun from yihui's r-universe; record the versions of lt, xfun, pagedown and Chrome
- [ ] Smoke test: one small lt table renders in an `rmarkdown::render()` web page and in a `pagedown::html_paged` page, both the dynamic and the baked form

## Phase 1: Record DT's status
- [ ] `research/table-engine.md`: note in "The answer" that the web and Shiny engine (DT) is maintenance-only (2026-11-30), linking the lt section below
- [ ] `research/table-functions.md`: change "The pin goes when DT writes the bounds itself" to say DT is maintenance-only and the upstream fix may never land; the pin stays

## Phase 2: Print test (decides the scope)
- [ ] Add engines `lt` (dynamic) and `lt_static` (baked through `lt.lt_static`) to `run_engines.R`'s `engines_all` and to `table-engine.Rmd`'s `switch()`: same data, same 12 px type and full width (through `lt_css()`), caption through `lt_header(title = )` with the `(#tab:engine-table)` label, plain (non-interactive) table for print
- [ ] Teach `check_outputs.R` the new stems if it keys on engine names
- [ ] Run both engines at the #1 settings: 13 columns at 9 pt, `avoid=1`, `font=9`, `ncol=9`, and both comment lengths; record each print's time or timeout
- [ ] Re-run `check_outputs.R`; add the lt rows to the results table in `research/table-engine.md`. For each form, answer:
  - is the table in the DOM before paged.js parses?
  - every row printed? header on every page?
  - rows split? words past the margin?
  - caption numbered and cross-reference resolved?
- [ ] Probe the two cases chef already handles for kableExtra: a row taller than a page (`probe_tall_row.R`'s table) and a header wider than the text block (`probe_wide_row.R`'s). Record whether lt prints, hangs or clips each one. Measure only; don't port chef's handlers
- [ ] Commit the PDFs under `out/` as #1 did, and the result CSVs

## Phase 3: Web and Shiny test
- [ ] `research/table-engine/probe_lt_web.R`, on `probe_dt_outdec.R`'s chromote pattern. With `lt_interactive(filter = "auto")` under `OutDec` `.`, `,` and `,` with `scipen = -5`, it counts range sliders and thrown errors. It also checks whether a CSV download control is present, and whether the type size can be set to `chf_font()`'s value through `lt_css()` (computed `font-size` read back)
- [ ] Numbered caption in the web book: read from the harness's `web` runs (`checks.csv` `caption_num`, `xref_ok`) for both forms
- [ ] Shiny: a minimal app with `lt_output()` and `render_lt()`, run in a background R process and loaded in chromote. Record whether the table draws, whether filtering works, and what happens to a caption
- [ ] Write results to `research/table-engine/results_lt_web.csv`

## Phase 4: Frozen left columns, proof of concept
- [ ] `research/table-engine/probe_lt_frozen.R`: an interactive lt table wider than its box, the first *k* columns given `position: sticky`, a cumulative `left` and an opaque background through `lt_css()`. Use *k* = 1 and *k* = 2, the latter with widths fixed by `lt_width()`
- [ ] Measure, don't eyeball: in chromote, scroll the box horizontally and read each frozen cell's `getBoundingClientRect().left` before and after. Check which cell draws on top at the header/column corner (`elementFromPoint`), and repeat with a spanner row and a row group
- [ ] Note the number of lines of CSS/JS it took

## Phase 5: Verdict
- [ ] Write "The web engine after DT" section and the lt print paragraph in `research/table-engine.md`, with a `**Verified:**` line naming the producers; update `research/README.md`'s row
- [ ] Verdict, one of:
  - lt can carry print and web
  - lt can carry web only
  - not yet, and why

  Plus the list of gaps
- [ ] File each gap as an `upstream-draft` stub (unsent). If the verdict is positive, file a chef issue for the switch, carrying the measured requirements
- [ ] If the verdict changes the engine choice, update the engine paragraph in `CLAUDE.md` above the marker; otherwise only the DT status line

## Validation
- [ ] Probe scripts run from the repo root with the commands written in their headers; result CSVs regenerate
- [ ] `/code-check branch` before the PR (probe scripts, harness edits, research text)
- [ ] `lintr` on the touched R files under `research/` (the `.lintr` config applies), compared with `origin/main`
- [ ] Every number in the research text traced to a CSV row or a PDF check
- [ ] PWF checkboxes match landed work; `/planning-archive`; `/gh-pr-push` into `main`, no bump

