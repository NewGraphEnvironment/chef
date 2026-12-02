# Task: Backlog move 8: chf_dt() on lt (#79)

**If we do it:** `chf_dt()` runs on lt, a maintained engine, before forwarders and outside users depend on `...` reaching DT. **If we never do:** chef stays on a maintenance-only DT and keeps its `OutDec` workaround indefinitely, and a later switch breaks callers who pass DT options.

Member: #76 (Move chf_dt() from DT to lt for the web book and Shiny). Branch `79-backlog-move-8-chf-dt-on-lt` off `origin/main` (141a4ed); one PR into `main`, `Bump: minor`, closing #79 and #76.

## Context

DT, the engine behind `chf_dt()`, is maintenance-only. #75 measured lt (yihui/lt) as its successor for the web book and Shiny (`research/table-engine.md`, "The web engine after DT"). chef has no outside users yet: v0.1.0 is tagged, and the repo is still private and pre-public. So the switch is a clean break. `chf_dt()` goes, `chf_lt()` replaces it, and nothing forwards from the old name. #75 left three gaps unmeasured: a filter on a text column, the CSV download in Shiny, and column alignment. Those are measured first.

## Decided at the gate (owner, 2026-12-01)

- **Name:** `chf_lt()`, a hard break. `chf_dt()` is removed with no forwarder ("package not public yet and no one has used anything ... start fresh with chf_lt, no DT involved"). DT and htmlwidgets leave `Imports`. The staticimports forwarder for `my_dt_table()` (#17) will target `chf_lt()`.
- **`...` goes to `lt::lt()`** (the owner asked whether that is safe and simpler). It is simpler. It is not quite safe on its own: `lt::lt()` takes `...` and silently drops any name it does not know, so `escape = FALSE` left over from a DT call would vanish with no error (checked: `lt::lt(data.frame(a = 1), escape = FALSE)` returns a table). So `chf_lt()` refuses a name in `...` that `lt:::lt.default` has no formal for, and the error says to pipe lt verbs instead (`lt::lt_html()` for HTML cells). That guard is about 3 lines. `auto_format` defaults to `FALSE` (lt's default writes 197380 as `197 380`), and a caller can override it through `...`.
- **Shiny:** a new export, `chf_lt_output(outputId)`. It is `lt::lt_output()` plus chef's frozen-column script and stylesheet as an `htmltools::htmlDependency`. The app writes `chf_lt_output("id")` in the UI and `lt::render_lt(chf_lt(x))` in the server.
- **lt source:** `Imports: lt (>= 0.5.32)` with `Remotes: yihui/lt` until lt 0.6 reaches CRAN (CRAN's lt 0.5 lacks `filter = "auto"`, the `@scope` `lt_css()` rules and the pager's ∞). Also `xfun (>= 0.63)`, where `tojson()` stopped following `OutDec`.
- **Mechanism, decided in the plan:**
  - The return is an `lt_tbl` with class `chf_lt` prepended (checked: the class survives piping `lt::lt_html()` afterwards).
  - `knit_print.chf_lt` (S3 method for knitr's generic) writes the numbered caption in a bookdown knit, then lt's own HTML, then chef's assets once per document.
  - Outside bookdown (plain knit, console, Shiny), `caption_text` becomes lt's `lt_header(title =)`, unnumbered, as DT's caption is today.
  - `col_align` takes `"center"` (default), `"left"` or `"right"`, applied with `lt_align()` to every column.
  - `pager = c(5, 10, 25, 50, Inf)`, with `page_length` as the starting size, in the way Phase 1 finds lt allows.
  - The Excel button and reader-dragged column order are dropped (decided on #75).

## Phase 1: Measure the three gaps #75 left

- [x] Before building: re-check that each member of batch 9 is still free (the backlog tooling's member check). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] `research/table-engine/probe_lt_gaps.R`, in the style of `probe_lt_web.R`, writing `results_lt_gaps.csv`. It measures:
  - a filter on a text column under `filter = "auto"`: the checklist for few distinct values, the plain box otherwise; each filters, and the CSV holds the filtered rows
  - `lt_align("center")` reaching every body and header cell (computed `text-align`)
  - how lt sets the starting page size when the pager offers `c(5, 10, 25, 50, Inf)`
  - whether `chf_caption()`'s default tip ("click on one of the sort arrows ... before scrolling") still describes lt
- [x] The CSV download in Shiny: `probe_lt_shiny.R` gains the download after a filter, with the app served from a separate R process (chromote waits on a private event loop, so it cannot load a page R serves itself).
- [x] Record the results in `research/table-engine.md`, "The web engine after DT", replacing the "not measured" sentences. A gap that fails is a scope fork: put it to the owner, and carry on with the phases that do not depend on it. An lt defect gets an `upstream-draft` stub on our side, not a workaround.

## Phase 2: chf_lt(), tests first

- [x] `tests/testthat/test-chf_lt.R`, replacing `test-chf_dt.R`. It checks the spec, not DT's JSON:
  - filters, pager, CSV download, `auto_format = FALSE`, alignment, the type size through `lt_css()`, the freeze count
  - `...` reaches `lt()`, and an unknown name is refused, naming it
  - the caption paths: a bookdown knit writes the `(#tab:label)` caption before the table; a plain knit, the console and Shiny use the `lt_header` title; a Quarto knit stops; a label bookdown cannot read is refused
  - the spec is identical under `OutDec = ","` with `scipen = -5`
  - the web-book render test: the caption is numbered and both cross-references resolve
- [x] `R/chf_lt.R`: `chf_lt(dat, caption_text = NULL, cols_freeze_left = 3, page_length = 10, col_align = "center", font_size = chf_font(), ...)`, plus `knit_print.chf_lt`. `chf_css_size()` moves here. Delete `R/chf_dt.R` and `test-chf_dt.R`.
- [x] Repoint `chf_dt()` calls in `test-chf_caption.R:103` and `test-chf_kable.R:2180` (the Bootstrap 5 caption test) to `chf_lt()`.
- [x] `DESCRIPTION`:
  - `Imports`: drop DT and htmlwidgets (nothing else in `R/` uses them); add `lt (>= 0.5.32)` and `xfun (>= 0.63)`
  - `Remotes: yihui/lt`
  - `Suggests`: add `chromote` for Phase 3's browser tests
- [x] `devtools::document()`; in `_pkgdown.yml`, `chf_dt` becomes `chf_lt` and `chf_lt_output`.

## Phase 3: Frozen columns, in a knit and in Shiny

*Revised by the Plan review (`review-plan.md`, Blocker 1 and Gaps 8–10): lt replaces the whole `tbody` on every redraw, so the script sets `--chf-left-1..k` on the wrapper (ResizeObserver on the label row, hooked through `LT.onMount`) and the sticky rules go per table through `lt::lt_css()`, which `render_lt()` carries to Shiny. The dependency is the script alone, attached as the knit output's `knit_meta`. No `chf_lt.css`, no MutationObserver. A Shiny frozen-column probe was added.*

- [x] `inst/chf_lt/chf_lt.js` and `chf_lt.css`, from `probe_lt_frozen.R`:
  - CSS: `position: sticky !important`, `left`, an opaque background and `z-index` on the first *k* columns
  - JS: each `left` taken from the measured header widths, re-measured by a `ResizeObserver`, applied to every `.lt-table` inside a wrapper that carries `data-chf-freeze="k"` (set with `lt_wrap()`)
  - re-applied when lt redraws the body (paging, filtering, sorting), through a `MutationObserver` on `tbody`
  - a spanner row is a documented limit (`:nth-child()` counts cells, not columns)
- [x] The dependency, in a knit through `knitr::knit_meta_add()` from `knit_print.chf_lt`, and in Shiny through `chf_lt_output()` (`R/chf_lt_output.R`, with its own test file and runnable example).
- [x] Browser tests through chromote (skipped without Chrome or on CRAN), on a saved page:
  - frozen cells move 0 px when the box scrolls 300 px, for k = 1 and 3
  - no gap after a resize drag
  - the cells stay frozen after paging to page 2
  - sliders build and filter under `OutDec = ","`
- [x] `chf_lt_output()` test: the dependency is present, and the output div is lt's.

## Phase 4: Docs and research

- [x] `vignettes/chef.Rmd`:
  - "How do I give the web book an interactive table?" is rewritten for lt
  - the Shiny example becomes `chf_lt_output()` with `lt::render_lt()`
  - the paged/web chunk calls `chf_lt()`
- [x] `README.Rmd` line 62 calls `chf_lt()`; re-knit `README.md`.
- [x] Roxygen: `chf_caption()` refers to `chf_lt()`. If Phase 1 finds the tip is DT-only, file an issue for its default text rather than change it here.
- [x] `NEWS.md` bullet under a development heading: `chf_dt()` is replaced by `chf_lt()` on lt, with `chf_lt_output()` for Shiny; the Excel button and column reordering are gone.
- [x] `research/table-functions.md`: the `chf_dt()` rows become `chf_lt()`, the `OutDec` pin is retired, and the header line is re-verified. `research/table-engine.md`: the verdict says the switch landed.
- [x] `CLAUDE.md` (above the marker):
  - the engine is now kableExtra for print and lt for the web and Shiny
  - chef's assets reach a document through `chf_kable()`, or `chf_lt()` and `chf_lt_output()` for the frozen-column script
- [x] File an issue: drop `Remotes: yihui/lt` once lt 0.6 is on CRAN.

## Phase 5: Issue bodies

- [x] #79 and #76 bodies: `## Decisions` with the gate's answers (done right after approval).
- [x] #17's and #56's bodies: the `my_dt_table()` forwarder targets `chf_lt()`, translates `escape = FALSE` into `lt::lt_html()` on the text columns, and chef needs `Remotes: yihui/lt` until lt 0.6 is on CRAN. This stays in both bodies, as work owed between two open issues.

## Validation

- [x] `devtools::test()` passes (error grep in the same call)
- [x] `lintr::lint_package()` compared per file against `origin/main`, with no new lints
- [x] `devtools::document()` and `pkgdown::check_pkgdown()`
- [x] `devtools::check()`: 0 errors and 0 warnings
- [x] Vignette: install the branch, then build the article with pkgdown and confirm the lt table draws and filters on the site page (lt is not an htmlwidget, so check whether it survives pkgdown's article format)
- [x] `/code-check branch`, three-round floor: seven rounds; ended by the owner's decision after round 7, not by the stopping rule (findings.md, "how the loop ended")
- [ ] PWF checkboxes match landed work; `/planning-archive`, then `/gh-pr-push` with `Bump: minor`, `Closes #79`, `Closes #76`

How each change is proved: the gaps by `results_lt_gaps.csv` and the Shiny probe's CSV; `chf_lt()`'s spec by unit tests; the caption by the web-book render test; frozen columns and comma `OutDec` by chromote tests on real pages; the package by `R CMD check`; the docs by the built pkgdown article.

## Owed at the end (reported, done after merge)

- [ ] Update move 8's state cell in `planning/backlog.md` (as `/gh-pr-merge` does for a move).

