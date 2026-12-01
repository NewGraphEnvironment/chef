# Findings — Evaluate lt as a table engine, print first: DT is maintenance-only (#75)

## Issue context

## Why

DT, chef's engine for the web book and Shiny, is in maintenance-only mode. Its previous maintainer said so in reply to `rstudio/DT#1184` (2026-11-30), our report of filter sliders failing under `options(OutDec = ",")`, so the fix offered there may never be merged. He pointed to **lt** (`yihui/lt`, MIT, on CRAN, imports only xfun), a newer table package that draws both static and interactive HTML tables from one spec, and can export to PDF and PNG through a headless browser.

DT still works, so nothing is urgent. But lt raises a bigger question than a web-engine swap.

## The question that decides it: print

Swapping only the web engine saves little: just a few dozen lines of `R/chf_dt.R` exist because of DT (the `OutDec` workaround, the font-size JS, the extensions list), although it would also drop DT, htmlwidgets and the DataTables/jQuery bundle. The complexity is in print: `R/chf_kable.R` and `inst/chf_kable/chf_kable.js` hold most of chef's code, and most of that works around how kableExtra tables and paged.js interact (rows split across pages, captions left behind, prints that hang; `research/table-pdf-page-breaks.md`, `research/table-pdf-sizing.md`).

If an lt table paginates cleanly in a pagedown PDF, chef could define a table once for print and web on one engine. It is a big if: gt and flextable both failed this test (`research/table-engine.md`), and lt builds its tables in JavaScript when the page loads, so a table may not exist yet when paged.js lays out the pages.

## Plan

1. **Record DT's status.** In `research/table-engine.md`, note that the web and Shiny engine is maintenance-only. In `research/table-functions.md`, change "the pin goes when DT writes the bounds itself" to say the upstream fix may never land.
2. **Print probe (first; it decides the scope).** Use the long, wide table from the engine comparison, printed through `pagedown::chrome_print()`: does an lt table exist before paged.js parses the page, print every row with readable cells and a numbered caption, and finish without hanging? Record what it does with a row too tall for the page and a header too wide for the text block.
3. **Web and Shiny probe**, against what `chf_dt()` provides:
   - filter sliders under a comma `OutDec` (`lt_interactive(filter = "auto")`)
   - CSV download (dropping the Excel button is acceptable)
   - a bookdown-numbered caption, which `chf_dt()` now writes with `htmlwidgets::prependContent()`; lt is not an htmlwidget
   - Shiny output through `render_lt()`
   - the type size, set by `chf_font()`
4. **Frozen left columns, a proof of concept on top of lt.** lt has no FixedColumns, but it already keeps its header in view with `position: sticky` inside its scroll box. Freeze the first *k* columns the same way (`position: sticky`, a cumulative `left` offset, an opaque background) through `lt_css()`, with fixed widths or a small measuring script. Check the corner where the sticky header meets the sticky columns, and lt's spanner and row-group rows.
5. **Write up the verdict** in `research/` and list any gaps to raise with lt. A switch, if any, is its own issue.

## Not needed

DT features chef carries that a switch may drop: the Excel button (CSV covers it) and readers dragging columns to reorder them.

## Phase 0 smoke test (2026-12-01)

Versions: lt 0.5.32 and xfun 0.63.2 from yihui's r-universe; knitr 1.52, rmarkdown 2.32,
pagedown 0.25, bookdown 0.48, chromote 0.5.1 (#1 ran pagedown 0.24, bookdown 0.47).
Scratch harness only (session scratchpad, not committed); Phase 2 re-measures in the #1 harness.

- **Both forms reach the PDF.** A 40-row lt table, dynamic (inline `<script>` spec) and baked
  (`options(lt.lt_static = list(fragment = TRUE))`), renders in `bookdown::html_document2` and
  `pagedown::html_paged`, and `chrome_print()` prints both in about 3 s.
- **As shipped, lt's wrapper clips the print like the `fpr_kable()` scroll box:** 17 of 40 rows,
  page 1 only, both forms. `lt.css` line 1 is `.lt-wrap { overflow-x: auto; }`, and paged.js does
  not split an element with overflow set (the gt failure in `research/table-engine.md`).
- **With `.lt-wrap { overflow: visible }`, `thead { position: static }` and `width: 100%`**, a
  200-row table printed every row on 12 pages, the header on 11, in 2.9-3.0 s, **both forms**.
  So the dynamic form's table is in the DOM before paged.js parses it: lt's inline scripts build
  it during page load.
- **The caption is not numbered** in either form: `lt_header(title = "(#tab:tt) ...")` prints the
  label literally ("(#tab:tt) A smoke table."), yet the prose reference printed "Table 1". The
  caption also wraps narrow ("A / smoke table") while the table is not full width.

## Errors Encountered

| Error | Resolution |
|-------|------------|
