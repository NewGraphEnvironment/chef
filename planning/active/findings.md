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
  `overflow: visible` alone gave the same result (smoke3). That the dynamic form's table is in
  the DOM before paged.js parses it is an **inference** from those PDFs (lt.js mounts each spec
  synchronously as its inline script runs; paged.js starts at `readyState` interactive), until
  `probe_lt_paged.R` counts rows from inside `PagedConfig.before`.
- **The caption is not numbered** in either form: `lt_header(title = "(#tab:tt) ...")` prints the
  label literally ("(#tab:tt) A smoke table."), yet the prose reference printed "Table 1". The
  caption also wraps narrow ("A / smoke table") while the table is not full width.

## The header borders, bisected with chef's padding in place (2026-12-01)

On `out/web/lt_static_f9_rowavoid_pad1_paged.html` as rendered by the first `pad=1` runs
(2026-12-01 02:12-02:30Z), when `pad=1` set only chef's cell and caption padding (1 px cell padding
already overriding lt's 5 px). The harness has since overwritten that page with `pad=1`'s header-border
rule too (commit eb75887), so to reproduce, re-render without the `thead th` line of the Rmd's
`chef-pad` chunk,
with lt's stylesheet replaced by a flattened copy of chosen rules (scratchpad `hang5.R`,
`chrome_print(timeout = 45)`). Numbers refer to the flattened rules:
- rule 1: the wrapper's overflow
- rule 2: `.lt-table` itself (separate border model, `margin: 1em auto`, top and bottom borders)
- rule 3: the padding
- rules 4-5: the caption
- rules 9-10: the header cells' 4 px side borders

| variant | result |
|---|---|
| wrapper only | 18 pages |
| every rule but the padding | timeout |
| wrapper + 2 + 9 + 10 | timeout |
| wrapper + 9 + 10 | 18 pages |
| wrapper + 2 | 16 pages |
| wrapper + 4 + 5 | 18 pages |
| every rule but the padding and 9-10 | 14 pages |
| every rule but the padding and 4-5 | timeout |

So with 1 px padding, the header borders hang the print beside `.lt-table`'s own rule, and either
alone prints. `pad=1` therefore also removes the header borders.

## First harness run (2026-12-01, before the review's fixes)

- `lt` (as shipped): 7 pages, the table clipped to its first page of rows, as the smoke test found.
- `lt_visible` and `lt_static`, 13 columns at 12 px: **timeout**, both comment lengths. That's the
  setting where kableExtra also hung (a header wider than the text block).
- lt's default number format printed crossing id 197380 as `197 380` (a no-break space):
  check_outputs.R can't read those PDFs (review B1). Re-run with `auto_format = FALSE`.

## Why lt hangs the print: its cell padding (2026-12-01)

After the review's fixes (`auto_format = FALSE`, `method = "browser"`):
- **Every visible lt run timed out** (`lt_visible`, `lt_static`, `lt_chunkcap`), at 13 columns and
  12 px and at `font=9 avoid=1`, where kableExtra printed every row. `lt` as shipped printed
  7 pages because its wrapper clips the table to its first page.
- **`lt_static_tidy` "printed" 14-20 pages, but they were the table's markup as text.** Pandoc
  read tidy's indented HTML as a code block (`<pre><code>&lt;/caption&gt; ...`), which the
  review warned of (G1a). The engine was dropped, along with its rows and PDFs.
- **Bisected on the saved page** `out/web/lt_static_f9_rowavoid_paged.html`, with
  `chrome_print(timeout = 45)` and scripts in the session scratchpad:

  | variant | result |
  |---|---|
  | as saved | timeout |
  | `thead { position: static }` | timeout |
  | caption `<div>` removed | timeout |
  | **lt.css block removed** | **18 pages, 3 s** (kableExtra's best row is also 18 pages) |
  | lt.css flattened (no nesting), all rules | timeout |
  | flattened, any one rule dropped | timeout |
  | the wrapper rule alone | 18 pages |
  | wrapper + one rule, for each rule | prints, except `th, td { padding: 5px }`, which times out |

  So lt's 5 px cell padding is enough on its own to hang the print. Some combinations of the
  other rules also hang, since dropping the padding alone wasn't enough. This is the width hang
  `research/table-pdf-sizing.md` records for kableExtra under Bootstrap's 5 px padding ("Left alone,
  5 px of padding made two tables too wide and hung the print"), not a new paged.js fault.
  chef's stylesheet sets 1 px cell padding and no caption padding (#51), so the harness gained
  `pad=1` to test lt with chef's padding.

## Web and Shiny (2026-12-01, lt 0.5.32, xfun 0.63.2, Chrome 158)

`results_lt_web.csv` (`probe_lt_web.R`): a 12-row table (id, fractional, whole, Date, an
`lt_html()` column) with `filter = "auto"`, `pager = c(5, 10, Inf)` and a CSV download. Under `.`,
`,` and `,` with `scipen = -5`, every row is the same:
- 4 range sliders, bounds `197380..197391 | 1.2..10.5 | 1..10 | 0..2`, and nothing thrown or logged.
  The `1.2` is lt snapping the bound outward to its 0.1 step so it brackets 1.25
  (`resolveSpec()` in lt-interactive.js); it's the same under `.`. Dates slide by index.
- The first row reads `197380 | 1.25 | 1 | 2020-01-01 | a`: no comma reached the data. xfun made
  `tojson()` immune to OutDec in 0.63 (xfun NEWS), and lt's floor is 0.62, so chef would require
  xfun >= 0.63.
- The id slider's low thumb sent to its maximum leaves 1 row, and the CSV download then holds
  exactly that row (`197391`).
- `lt_html()` cells keep their HTML (5 `<b>` on the first page). The pager menu reads `5 10 ∞`:
  "All" is drawn as `∞`.
- `lt_css("td, th" = list(fontSize = "11px"))` gives the cells 11 px (`chf_font()`'s web default).

`results_lt_shiny.csv` (`probe_lt_shiny.R`): under `.` and `,`, `render_lt()` draws the table
(5 rows on the first page), the filter leaves 1, the first row reads `197380 | 1.25 | 2020-01-01`,
`lt_header(title = )` shows as the caption, and nothing is thrown.

## Frozen columns (2026-12-01)

`results_lt_frozen.csv` (`probe_lt_frozen.R`), the test table's first 20 rows in a 700 px box,
scrolled 300 px:
- **The first try froze nothing in the header.** lt-interactive.css sets
  `th:has(.lti-resizer) { position: relative }` for the resize handle, later in the page and as
  specific as the freeze rule. With `position: sticky !important`, header and body cells move
  0 px for k = 1, 2 and 3, with a spanner and with a row group, and the frozen cell draws on top
  at the body and at the header corner.
- **Fixed offsets don't line up.** `left` written in em, beside `lt_width()` widths in em,
  leaves gaps of 35.6 px after column 1 and 111.9 px after column 2. A reader's resize drag of
  80 px then overlaps by 44.4 px (55.4 px with a row group).
- **Offsets set from measured widths by a 16-line script** (re-run by a `ResizeObserver` on the
  frozen header cells) give 0 px gaps, still 0 after the resize drag, with or without a row
  group. With that, the whole freeze is 4 CSS rules plus 16 lines of script.
- A row-group row is one cell across the table, so it scrolls with the table (shift -299 px): its
  label leaves view unless it is made sticky too.

## Caption in the web book (2026-12-01)

`results_lt_caption.csv` (`probe_lt_caption.R`, the drawn pages of the default runs): with the
label inside `lt_header(title = )` (`lt`, `lt_visible`, `lt_static`), the caption shows
"(#tab:engine-table) PSCIS ...", and the prose reference reads "1.1" but links to an id no element
carries. With the caption written beside the table (`lt_chunkcap`, as `chf_caption()` and the DT
run do), it reads "Table 1.1: PSCIS ...", and the link's target exists. So a numbered lt caption
goes the way chef already numbers DT's: written by chef beside the table, not through lt.

## Print matrix and the verdict (2026-12-01)

All lt rows are in `results.csv` and `checks.csv`, and are summarised in `research/table-engine.md`'s results table and its "lt as the engine" section.
- With chef's print spacing (`pad=1`), the caption beside the table, 6.75 pt, 13 columns and rows kept whole: 14 pages, 0 rows missing, the header on 10/10 table pages, 0 rows split, 0 words past the margin, a numbered caption and a resolved cross-reference. That meets the bar.
- `probe_lt_paged.R`: 120 rows before paged.js in every form. The padding (5 px, or 1 px under `pad=1`) and the sticky thead are still computed after pagination. Caption and first row print on the same page.
- `probe_lt_tall_row.R`: hangs at 2 and 6 repeats with rows kept whole, as kableExtra does.
- Verdict: lt for the web and Shiny (#76); print stays on kableExtra.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| lt PDFs unreadable by check_outputs.R: ids printed `197 380` | `lt::lt(tab, auto_format = FALSE)` |
| `lt_static_tidy` printed the table's HTML as a code block | dropped the engine; pandoc reads indented raw HTML as code |
| frozen header cells moved with the scroll | lt-interactive.css's `th:has(.lti-resizer) { position: relative }` wins; `position: sticky !important` |
| check_outputs.R rewrote checks.csv and checks_quarto.csv without the rows whose files are not on this disk (#1's gitignored web pages, the Quarto PDFs' checks) | restored checks_quarto.csv from HEAD; checks.csv rebuilt as HEAD's rows plus the lt rows |
| every visible lt print timed out | lt.css's cell padding makes the table too wide; `pad=1` tests chef's 1 px padding |
