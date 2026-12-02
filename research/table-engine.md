# Which table engine prints a long table cleanly in the paged PDF

**Verified:** 2026-12-01 (the engine runs are of 2026-11-12; lt's of 2026-12-01) · **Issues:** #1, #75, #79 · **Produced by:** `research/table-engine/run_engines.R`, `check_outputs.R` (runs 2026-11-12 19:59–20:37 UTC and later invocations, `results.csv`, `checks.csv`, PDFs in `research/table-engine/out/`; gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, knitr 1.52, pagedown 0.24, bookdown 0.47, DT 0.34.0, headless Chrome 157 on macOS). lt (#75): the same harness with four lt engines and a `pad=1` option, then `probe_lt_paged.R`, `probe_lt_tall_row.R`, `probe_lt_caption.R`, `probe_lt_web.R`, `probe_lt_shiny.R` and `probe_lt_frozen.R`, and for #79 `probe_lt_gaps.R` and the CSV download added to `probe_lt_shiny.R` (results in `results_lt_*.csv`; lt 0.5.32 and xfun 0.63.2 from yihui's r-universe, pagedown 0.25, bookdown 0.48, shiny as installed, headless Chrome 158). Run records: `planning/archive/2026-11-issue-1-table-engine/` and #75's archive. What each paged-PDF rule rests on is in [table-pdf-sizing.md](table-pdf-sizing.md), [table-pdf-page-breaks.md](table-pdf-page-breaks.md) and [table-browser-measure.md](table-browser-measure.md); Quarto with Typst is in [table-quarto-typst.md](table-quarto-typst.md); the functions built on this choice are in [table-functions.md](table-functions.md).

## The answer

**chef builds on kableExtra for print, and lt for the web book and Shiny** (DT until #79). kableExtra was the only engine that printed the full 13-column test table with every row, readable cells, the header repeated on every page, nothing past the margins and a numbered, cross-referenced caption. With one CSS rule (`tr { break-inside: avoid; }`) it also split no rows across pages. gt printed at most two pages of rows, whatever it was given. flextable printed only with fewer columns, or with every word allowed to break mid-word, and either way its caption lost its number and the cross-reference printed `??`.

Three things chef has to do around kableExtra, each measured:
1. **Never put a scroll box in print:** it clips the table to its first 10 rows and nothing warns.
2. **Keep rows whole,** since a row pagedown splits loses cells, and then handle the row too tall for a page, and a table that starts low on a page ([table-pdf-page-breaks.md](table-pdf-page-breaks.md)).
3. **Keep the header with the widest row no wider than the text block,** or the print hangs ([table-pdf-sizing.md](table-pdf-sizing.md)); estimating that in R and confirming it in the browser is in [table-browser-measure.md](table-browser-measure.md).

**DT is maintenance-only** (its previous maintainer, replying on `rstudio/DT#1184`, 2026-11-30): it still works and is on CRAN, but fixes may not land. lt, a newer package that draws static and interactive tables from one spec, was measured as a successor (#75) and replaced DT for the web book and Shiny in #79 (`chf_lt()`); what it does and the verdict are [below](#lt-as-the-engine).

**pagedown first, Typst second:** on Quarto 1.10.19 a book prints the 9-column table through Typst, with five things for chef to supply ([table-quarto-typst.md](table-quarto-typst.md)).

## What was rendered

The test table is 120 PSCIS stream crossing assessments since 2019 (BC Data Catalogue, `WHSE_FISH.PSCIS_ASSESSMENT_SVW`, retrieved 2026-11-12 by `make_table.R`). It has 13 columns and 114 non-empty free-text comments, three of them 600 characters or longer (606, 732 and 1,495). Comments containing a URL were left out: a URL is one unbreakable token far longer than any word, which would test something other than long text. Each run also cut every comment to 300 characters.

Each print engine rendered one R Markdown page to two outputs; DT, which is interactive, rendered to the web book only:
- **Paged PDF:** `pagedown::html_paged` then `chrome_print()`, on a letter page with 30 mm margins, a 10 pt body and the caption kept with its table, as in the reports.
- **Web book:** `bookdown::html_document2`, the format `bookdown::gitbook` builds on.

The page carries a numbered caption, a cross-reference to the table before it and another after it, and a List of Tables. Every print engine is set to 9 pt (12 px) type and full width, except `fpr_kable`, which runs exactly as reports call it (`font = 9`, which kableExtra reads as 9 px); `font_px` in `results.csv` is the size set for the engines under test, and `fpr_kable` ignores it. DT keeps its own styling. Each render ran in its own R process with a 300 s limit, and `chrome_print()` had its own 120 s limit (a clean print of #1's took 3–6 s, of lt's 2.9–3.4 s). Every invocation of the harness began with a control print of a trivial page; all eleven of #1's (one per invocation) succeeded, in 2.8–3.5 s, so the timeouts come from the documents, not from Chrome; #75's twelve lt invocations each began with one too, all ok in 2.8 s.

## Results

From `checks.csv`, which reads the words on each PDF page with `pdftools::pdf_data()`. Every row is the full comments; the 300-character runs hung or printed exactly where these did, and which rows a split lost differed between the two. "Rows split" counts the pages that carry part of the row before them, in any cell. Where the ids themselves wrap across lines, the id-based columns cannot be read and show "ids wrap".

| configuration | print | pages | rows missing | header on every table page | rows split | words past margin | caption + cross-ref | List of Tables |
|---|---|---|---|---|---|---|---|---|
| gt, 9 pt, 13 columns | ok, 3.3 s | 7 | 109 of 120 | yes (1 page) | 0 | 1 | yes | no |
| gt, `overflow: visible`, 6.75 pt | ok, 3.2 s | 7 | 99 | yes (2 pages) | 0 | 53 | yes | no |
| flextable (default), 9 pt | **timeout** | | | | | | | |
| flextable, `ft.shadow = FALSE`, 9 pt or 6.75 pt | **timeout** | | | | | | | |
| flextable, `ft.shadow = FALSE`, 9 pt, 9 columns | ok, 4.9 s | 32 | 0 | yes | 24 | 0 | **??** | no |
| flextable, `ft.shadow = FALSE`, 9 pt, 13 columns, any word may break, rows kept whole | ok, 5.1 s | 27 | ids wrap | ids wrap | ids wrap | 0 | **??** | no |
| kableExtra, 9 pt, 13 columns | **timeout** | | | | | | | |
| kableExtra, 9 pt, 9 columns | ok, 4.2 s | 22 | 2 | yes | 12 | 0 | yes | no |
| kableExtra, 6.75 pt, 13 columns | ok, 4.2 s | 18 | 0 | yes | 10 | 0 | yes | no |
| **kableExtra, 6.75 pt, 13 columns, rows kept whole** | ok, 4.2 s | 18 | **0** | **yes** | **0** | **0** | **yes** | no |
| kableExtra, 9 pt, 13 columns, any word may break | ok, 4.2 s | 20 | ids wrap | ids wrap | ids wrap | 0 | yes | no |
| kableExtra, 9 pt, 13 columns, any word may break, rows kept whole | ok, 4.0 s | 18 | ids wrap | ids wrap | ids wrap | 0 | yes | no |
| kableExtra, 9 pt, fixed layout and any word may break | ok, 5.3 s | 46 | 1 | yes | 28 or more | 0 | yes | no |
| kableExtra, 9 pt, fixed layout and any word may break, rows kept whole | **timeout** | | | | | | | |
| `fpr_kable()` as shipped (scroll box) | ok, 3.1 s | 5 | **110** | yes (1 page) | 0 | 0 | yes | no |
| `fpr_kable(scroll = FALSE)` | ok, 4.6 s | 18 | 0 | yes | 10 | 0 | yes | no |
| lt as shipped, 9 pt, or 6.75 pt with rows kept whole, 13 columns (#75) | ok, 2.9–3.0 s | 7 | 106–109 | yes (1 page) | 0 | 1–2 | label printed raw | no |
| lt, its wrapper's overflow visible (dynamic, baked, or caption beside), 9 pt, or 6.75 pt with rows kept whole | **timeout** | | | | | | | |
| lt, overflow visible, 9 pt, 9 columns | ok, 3.3–3.4 s | 31–32 | 0–1 | yes | 14–21 | 2–9 | caption beside: yes | no |
| lt with chef's print spacing, 9 pt, 13 columns | **timeout** | | | | | | | |
| lt with chef's print spacing, 9 pt, 9 columns | ok, 3.1 s | 18 | 1 | yes | 6–8 | 0 | caption beside: yes | no |
| **lt with chef's print spacing, 6.75 pt, 13 columns, rows kept whole, caption beside** | ok, 3.1 s | 14 | **0** | **yes** | **0** | **0** | **yes** | no |
| the same with lt's own caption, dynamic or baked | ok, 3.1 s | 14 | 0 | yes | 0 | 0 | label printed raw | no |

The page images agree with the table. gt's table runs off the right margin and simply ends. The `fpr_kable()` scroll box shows its first 10 rows and nothing more. The fixed layout breaks words mid-word, with no hyphen ("Structu / re", "Passab / le"), which is why it runs to 46 pages; a word broken mid-letter cannot be matched to its row, so that run's split count is a lower bound. `overflow-wrap: anywhere` breaks words the same way in the id, stream and road columns, so the checker cannot count those runs' rows; for flextable's, the loss of row 197446 was read from the page order instead, and a row missing from a split run was checked against the PDF's full text, not only its word positions. In the web book, the caption was numbered and both cross-references resolved for every #1 engine, DT included: 44 of 44 pages (lt's are under [lt as the engine](#lt-as-the-engine)).

## Why each engine came out the way it did

- **gt** wraps its table in a `<div>` with `overflow-x/y` set (`hidden` with `container.overflow.* = FALSE`, `auto` with `TRUE`). paged.js does not split an element with overflow set, so the table stops at the first page. Overriding that div to `visible` let it continue for one more page, at 6.75 pt or with 9 columns, then it ended with the remaining rows gone. Its columns also do not narrow to the text width, so the right-hand columns were cut off.
- **flextable** renders into a shadow DOM by default, which paged.js treats as one block it cannot split. With `ft.shadow = FALSE` it paginates, but it hung at 6.75 pt where kableExtra printed, which suggests its autofit columns lay out wider (no run measured column widths). In paged output its caption lost its number and the cross-reference printed `??`. Its own class rule sets `table-layout: auto`, which outranks a page's `table-layout: fixed`, so in the "fixed layout" runs only `overflow-wrap: anywhere` reached flextable.
- **kableExtra** emits a plain HTML `<table>` with a real `<thead>`. pagedown splits it across pages and repeats the header itself (`RepeatingTableHeadersHandler` in pagedown's `hooks.js`). It failed on width and on rows split across pages, and both have a remedy: fewer columns or smaller type, and rows kept whole. A fixed layout or letting any word break forces the fit but breaks words mid-letter.
- **The List of Tables** is empty for every engine: pagedown builds it (`loft.lua`) from pandoc's own tables, and all three engines write raw HTML. So fpr#71 is a limit of the approach, not of kableExtra.

## lt as the engine

DT is maintenance-only (2026-11-30), so #75 asked whether **lt** (yihui/lt, 0.5.32), which builds a table from one spec as static HTML or as an interactive table, could replace DT for the web book and Shiny, and kableExtra for print. Swapping only the web engine would save chef little; the question that decides it is print, where almost all of chef's code is.

### Print

The harness ran lt four ways:
- **`lt`**: as shipped
- **`lt_visible`**: with its wrapper's `overflow-x: auto` overridden to `visible`, as `gt_visible` does for gt
- **`lt_static`**: baked to static HTML at knit time (`options(lt.lt_static = list(fragment = TRUE, method = "browser"))`), also visible
- **`lt_chunkcap`**: `lt_visible` with no `lt_header()`, the caption written beside the table as the DT run writes it

Every lt run has `auto_format = FALSE`: lt's default writes 197380 as `197 380` (a no-break space), which the checker can't read as an id and a report would not want.

What it found:
- **lt's wrapper clips the table in print, as a scroll box does.** As shipped, every run printed its first page of rows and lost 106–110 of 120. paged.js does not split an element with overflow set, the gt failure above: all 120 rows are in the DOM, as shipped too, but the wrapper clips what prints. The dynamic form's table is built before paged.js starts: `probe_lt_paged.R` counted 120 rows from inside pagedown's `PagedConfig.before` hook.
- **Visible, lt hangs the print at 13 columns and 9 pt, as kableExtra does, and also at 6.75 pt with rows kept whole, where kableExtra printed** (lt ran neither `fixed=1` nor `wrap=1`). Taking lt's stylesheet apart on saved pages (#75's findings) found two width rules:
  - `padding: 5px` on every cell is enough on its own to hang the print. It is the 5 px of Bootstrap padding that hung kableExtra ([table-pdf-sizing.md](table-pdf-sizing.md)).
  - 4 px transparent borders on the sides of the header cells, every side but the table's two outer edges: 8 px at each boundary between columns. With 1 px padding in place, lt's stylesheet without those borders printed (14 pages) and the borders with lt's table rule hung, while either alone printed.

  With chef's 1 px cell padding and no caption padding (#51), plus those header borders removed (the harness's `pad=1`, "chef's print spacing"), lt prints the 13-column table at 6.75 pt with rows kept whole: 14 pages, every row, the header on every table page, no row split and nothing past the margin. That is kableExtra's best row. At 9 pt and 13 columns it still hangs, as kableExtra does. lt's nested CSS survives paged.js: the 5 px padding and the sticky header are still computed after pagination.
- **A row taller than a page, kept whole, hangs the print as it does for kableExtra.** `probe_lt_tall_row.R`, an lt copy of `probe_tall_row.R`, hung at two and six repeats of the long comment with `break-inside: avoid` and printed without it, at the same repeats as kableExtra in `results_tall_row.csv`.
- **lt's own caption is not numbered.** bookdown numbers the cross-reference but rewrites a `tab:` label only on a line starting `<caption`, which lt's markup does not give it. Baking with `tidy = TRUE`, which does start that line, indents the table, and pandoc then printed the markup as a code block. Written beside the table, the caption is numbered, the cross-reference resolves, and the caption prints on the same page as the first row: chef's `chf_caption()` route, as for DT.

lt needed each of these four rules to print cleanly:
- no scroll box
- the text block's width, and the cell spacing it is measured with
- rows kept whole (without it, lt split 6–8 rows at 9 pt and 9 columns and lost one)
- a row taller than a page

lt also needs one rule kableExtra does not: its caption written by chef beside the table, as DT's is, where bookdown numbers a kable's caption itself.

What was measured is which rules lt needs, set with plain CSS in the harness, not chef's code on lt's markup. None of chef's handlers ran with lt: not `chf_kable.js` with its browser re-layout (#48), not the split of a row taller than a page (#13), not the word-break remedy (#10, #50), and not the handlers for a table whose first row misses its page (#34), a table printed twice after a heading (#38) or a first row that fits only alone (#66). Moving print to lt would swap kableExtra's overrides for lt's (its wrapper's overflow, its padding, its header borders), and chef's estimate and handlers would have to be re-aimed at lt's markup. One handler may not apply: #38's cause is paged.js setting aside a table with an inline `style`, which kableExtra writes and lt's table does not ([table-pdf-page-breaks.md](table-pdf-page-breaks.md)).

### The web engine after DT

`probe_lt_web.R` and `probe_lt_shiny.R` measured what `chf_dt()` gives a reader:
- Under `OutDec` `.`, `,`, and `,` with `scipen = -5`, every result was identical:
  - range sliders built for every numeric and Date column, with nothing thrown
  - the first row's values unchanged
  - a slider filters, and the CSV download holds exactly the filtered rows
  - `lt_html()` cells keep their HTML
  - the page-length menu offers all rows (drawn `∞`)
  - `lt_css()` sets the 11 px type
- lt serialises its spec with `xfun::tojson()`, which ignores `OutDec` from xfun 0.63 (lt itself asks for 0.62), so chef would require xfun >= 0.63. lt's slider bounds snap outward to the slider's step (1.25 shows as 1.2), under any `OutDec`.
- In Shiny, `render_lt()` draws, filters and shows its title under both decimal marks.
- The numbered caption goes beside the table, as in print.
- lt has no Excel button or reader-dragged column order, which the owner dropped as requirements, and no frozen columns.
- **Text columns filter, and the alignment holds** (#79, `probe_lt_gaps.R`: the first 40 rows of the test table, under `OutDec` `.` and `,`, identical both ways):
  - `filter = "auto"` gives a text column with many values (stream name) a funnel with an expression box. Typing "Stratton" kept the 2 rows R counts, and the CSV download held those 2 rows.
  - A text column with at most 10 values (barrier result) gets a checklist. Unticking "Barrier" kept the 29 rows R counts, `NA` included.
  - `lt_align(<every column>, "center")` centres every column-label header cell and every body cell, as `chf_dt()`'s `dt-center` does.
  - The pager starts on its **first** size and draws its menu in the order given, so a start of 10 among 5, 10, 25, 50 and all reads `10 5 25 50 ∞`.
  - Scrolled fully right with no click, the last column lies inside a 700 px box: the tip `chf_caption()` adds by default, to click a sort arrow before scrolling, was written for DT and does not apply to lt.
  - lt labels columns in the browser (`auto_label`): `stream_name` shows, and downloads, as `stream name`.
- **The CSV download works in Shiny** (#79, `probe_lt_shiny.R`): under both decimal marks, the download held all 12 rows before a filter (not the page of 5, which DT's `renderDT(server = TRUE)` gave) and exactly the 1 filtered row after it.

**Frozen columns take four CSS rules and a 16-line script** (`probe_lt_frozen.R`, the test table in a 700 px box scrolled 300 px):
- `position: sticky`, a `left` offset and an opaque background on the first *k* columns' cells hold the body cells and the column-label header cells in place for *k* = 1, 2 and 3, with a row group too. The frozen cell draws on top at the header corner. A spanner row would need its own rule: `:nth-child()` counts a row's cells, not its columns, and a spanner cell covers several (the probe measures the column-label row only).
- The rule needs `!important`, because lt-interactive.css sets `position: relative` on any header cell holding a resize handle.
- Offsets written as fixed widths don't line up: after the scroll they left gaps of 25–112 px between frozen body cells, and the cells overlapped after a reader dragged a column wider. Offsets set from the measured widths, re-measured by a `ResizeObserver`, leave none, before or after a resize.
- A row group's label row scrolls with the table.

**Verdict:** on what was measured, lt can carry the web book and Shiny, with frozen columns and the caption written by chef; text-column filters, the CSV download in Shiny and the alignment were measured by #79 and hold. The switch landed in #79: `chf_lt()` replaced `chf_dt()`, with frozen columns from chef's script, measured in a knit and in Shiny ([table-functions.md](table-functions.md)). For print it is not yet worth it: lt needs the measured rules kableExtra needs and a caption from chef besides, so what was measured saves only in having one engine, not in chef's print code; chef's handlers were not run on lt's markup. A switch would still mean two lt specs per table, plain for print and interactive for the web, chosen by `chf_output()`.

## Limits

- One machine, one Chrome (157, macOS) and one page size (letter, 30 mm margins) for the engine runs; the hang threshold depends on the text width, so a narrower page fails sooner.
- Why kableExtra with a fixed layout plus `break-inside: avoid` hangs was not isolated: it hung with comments whole and cut to 300 characters, and the same rule with `overflow-wrap: anywhere` and the browser's own layout printed, in kableExtra and in flextable, with the 1,495-character comment.
- That a table whose narrowest layout is wider than the page triggers the hang is inferred from the runs of 2026-11-12 and then measured ([table-pdf-sizing.md](table-pdf-sizing.md)); one run does not fit the inference: gt with its overflow wrapper forced visible ran past the margin, split onto a second page and printed in 3.2 s, then lost the remaining rows, while plain gt never split the table (one table page in all six of its PDFs).
- The runs come from eleven invocations of `run_engines.R`, each row with its own `run_utc`: no arguments (the base set), then `gt gt_visible flextable_flat kableExtra ncol=9`, the same four with `font=9`, `kableExtra font=9 avoid=1`, `kableExtra flextable_flat avoid=1 fixed=1`, `kableExtra fixed=1`, `kableExtra wrap=1` and `kableExtra wrap=1 avoid=1`; #10 added three on 2026-11-16 (`kableExtra font=11 ncol=11`, `kableExtra ncol=10`, `kableExtra font=10 ncol=12`).
- lt's runs: one machine, Chrome 158, the same page; lt 0.5.32 from its author's r-universe, not CRAN's older 0.5. The harness ran `lt` as shipped at the default, `font=9 avoid=1` and `ncol=9`, and the visible engines at those and `font=9 ncol=9`, each with and without `pad=1`; why lt's table rule hangs only beside the header borders was not isolated further, and the frozen-column script was not run with a spanner row.
