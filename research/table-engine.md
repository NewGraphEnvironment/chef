# Which table engine prints a long table in the paged PDF, and the functions chef built on it

**Verified:** 2026-11-25 (the engine runs are of 2026-11-12; the functions are read against the code as of #70) · **Issues:** #1, #6, #7, #8, #9, #17, #18, #19, #22 · **Produced by:** `research/table-engine/run_engines.R`, `check_outputs.R` and `probe_output.R` (runs 2026-11-12 19:59–20:37 UTC and later invocations, `results.csv`, `checks.csv`, PDFs in `research/table-engine/out/`; gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, knitr 1.52, pagedown 0.24, bookdown 0.47, DT 0.34.0, headless Chrome 157 on macOS); `probe_caption.R` (2026-11-14, bookdown 0.47, DT 0.34.0, htmlwidgets 1.6.4); `probe_dt_outdec.R` (2026-11-15, `results_dt_outdec.csv`, Chrome 157 through chromote 0.5.1). Run records: `planning/archive/2026-11-issue-1-table-engine/`, `…-issue-6-chf-output/`. What each paged-PDF rule rests on is in [table-paged-size.md](table-paged-size.md), [table-paged-breaks.md](table-paged-breaks.md) and [table-browser-fit.md](table-browser-fit.md); Quarto with Typst is in [table-quarto-typst.md](table-quarto-typst.md).

## The answer

**chef builds on kableExtra for print, and DT for the web book and Shiny.** kableExtra was the only engine that printed the full 13-column test table with every row, readable cells, the header repeated on every page, nothing past the margins and a numbered, cross-referenced caption. With one CSS rule (`tr { break-inside: avoid; }`) it also split no rows across pages. gt printed at most two pages of rows, whatever it was given. flextable printed only with fewer columns, or with every word allowed to break mid-word, and either way its caption lost its number and the cross-reference printed `??`.

Three things chef has to do around kableExtra, each measured:
1. **Never put a scroll box in print:** it clips the table to its first 10 rows and nothing warns.
2. **Keep rows whole,** since a row pagedown splits loses cells, and then handle the row too tall for a page, and a table that starts low on a page ([table-paged-breaks.md](table-paged-breaks.md)).
3. **Keep the header with the widest row no wider than the text block,** or the print hangs ([table-paged-size.md](table-paged-size.md)); estimating that in R and confirming it in the browser is in [table-browser-fit.md](table-browser-fit.md).

**pagedown first, Typst second:** on Quarto 1.10.19 a book prints the 9-column table through Typst, with five things for chef to supply ([table-quarto-typst.md](table-quarto-typst.md)).

## What was rendered

The test table is 120 PSCIS stream crossing assessments since 2019 (BC Data Catalogue, `WHSE_FISH.PSCIS_ASSESSMENT_SVW`, retrieved 2026-11-12 by `make_table.R`). It has 13 columns and 114 non-empty free-text comments, three of them 600 characters or longer (606, 732 and 1,495). Comments containing a URL were left out: a URL is one unbreakable token far longer than any word, which would test something other than long text. Each run also cut every comment to 300 characters.

Each print engine rendered one R Markdown page to two outputs; DT, which is interactive, rendered to the web book only:
- **Paged PDF:** `pagedown::html_paged` then `chrome_print()`, on a letter page with 30 mm margins, a 10 pt body and the caption kept with its table, as in the reports.
- **Web book:** `bookdown::html_document2`, the format `bookdown::gitbook` builds on.

The page carries a numbered caption, a cross-reference to the table before it and another after it, and a List of Tables. Every print engine is set to 9 pt (12 px) type and full width, except `fpr_kable`, which runs exactly as reports call it (`font = 9`, which kableExtra reads as 9 px); `font_px` in `results.csv` is the size set for the engines under test, and `fpr_kable` ignores it. DT keeps its own styling. Each render ran in its own R process with a 300 s limit, and `chrome_print()` had its own 120 s limit (a clean print took 3–6 s). Every invocation of the harness began with a control print of a trivial page; all eleven (one per invocation) succeeded, in 2.8–3.5 s, so the timeouts come from the documents, not from Chrome.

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

The page images agree with the table. gt's table runs off the right margin and simply ends. The `fpr_kable()` scroll box shows its first 10 rows and nothing more. The fixed layout breaks words mid-word, with no hyphen ("Structu / re", "Passab / le"), which is why it runs to 46 pages; a word broken mid-letter cannot be matched to its row, so that run's split count is a lower bound. `overflow-wrap: anywhere` breaks words the same way in the id, stream and road columns, so the checker cannot count those runs' rows; for flextable's, the loss of row 197446 was read from the page order instead, and a row missing from a split run was checked against the PDF's full text, not only its word positions. In the web book, the caption was numbered and both cross-references resolved for every engine, DT included: 44 of 44 pages.

## Why each engine came out the way it did

- **gt** wraps its table in a `<div>` with `overflow-x/y` set (`hidden` with `container.overflow.* = FALSE`, `auto` with `TRUE`). paged.js does not split an element with overflow set, so the table stops at the first page. Overriding that div to `visible` let it continue for one more page, at 6.75 pt or with 9 columns, then it ended with the remaining rows gone. Its columns also do not narrow to the text width, so the right-hand columns were cut off.
- **flextable** renders into a shadow DOM by default, which paged.js treats as one block it cannot split. With `ft.shadow = FALSE` it paginates, but it hung at 6.75 pt where kableExtra printed, which suggests its autofit columns lay out wider (no run measured column widths). In paged output its caption lost its number and the cross-reference printed `??`. Its own class rule sets `table-layout: auto`, which outranks a page's `table-layout: fixed`, so in the "fixed layout" runs only `overflow-wrap: anywhere` reached flextable.
- **kableExtra** emits a plain HTML `<table>` with a real `<thead>`. pagedown splits it across pages and repeats the header itself (`RepeatingTableHeadersHandler` in pagedown's `hooks.js`). It failed on width and on rows split across pages, and both have a remedy: fewer columns or smaller type, and rows kept whole. A fixed layout or letting any word break forces the fit but breaks words mid-letter.
- **The List of Tables** is empty for every engine: pagedown builds it (`loft.lua`) from pandoc's own tables, and all three engines write raw HTML. So fpr#71 is a limit of the approach, not of kableExtra.

## What the reports did, which chef takes over

Reports switched between the web book and the PDF by hand with a `gitbook_on` value that a render script rewrote in `index.Rmd`, and every output-dependent choice read it: `fpr_kable(scroll = )` set by hand in about 250 calls (about 190 off, 56 as `scroll = gitbook_on`), chunk headers such as `eval = gitbook_on` on over 200 photo, map and table chunks, and a `font_set` per output (9 for the PDF, 11 for the web). That count is a text grep of local report checkouts on 2026-11-12, so it is approximate.

A function can tell the two outputs apart itself. `knitr::pandoc_to()` reads `html` for both, and under `pagedown::html_paged` knitr's pandoc arguments carry pagedown's Lua filters where `bookdown::gitbook` has none, but that leans on how pagedown passes its filters. pagedown 0.21 and later sets the `is.paged.js` knit option for every paged.js format, and its NEWS names `isTRUE(knitr::opts_knit$get("is.paged.js"))` as the way to detect it (#6); the filters are added by `html_paged()` but not by `html_resume()`, so they are the weaker signal. `chf_output()` reads the option, and its tests render a book both ways through `bookdown::render_book`, as `probe_output.R` does.

## The functions as built

chef keeps the reports' split, a static table for print and an interactive one for the web. It keeps `fpr_kable()`'s argument names, so the calls already in the reports work through the forwarder unchanged.

| function | replaces | engine | outputs |
|---|---|---|---|
| `chf_output()`: `"paged"`, `"web"` or `"shiny"` | the `gitbook_on` switch and the script that rewrites it | none | all |
| `chf_kable()` | `fpr::fpr_kable()` | kableExtra | paged PDF, web book |
| `chf_dt()` | `my_dt_table()` (staticimports) | DT | web book, Shiny |
| `chf_caption()` | `my_tab_caption()` (staticimports) | raw HTML caption | web book |

- **`chf_output()`** reads `"paged"` when the `is.paged.js` knit option is set, `"shiny"` when `shiny::isRunning()`, and otherwise `"web"`. Chunk headers use it in place of the switch: `eval = chef::chf_output() == "paged"` for `eval = identical(gitbook_on, FALSE)`, and `!= "paged"` for `eval = gitbook_on`, so the render scripts no longer rewrite `index.Rmd`.
- **`chf_kable()`**
  - Arguments: `fpr_kable()`'s by name and order.
  - Caption and label: the table is written as HTML with knitr's chunk label (`fpr_kable()`'s `label = NA` never numbered anything). With no `format`, `kable()` in a knit writes a pipe table, and `kable_styling()` rebuilds it with the chunk label and drops `table.attr`.
  - Scroll box: `scroll = NULL` means on in the web book and never in paged output; an explicit `scroll = TRUE` in paged output is ignored, with a message (the owner's decision).
  - Type size: `chf_font()` returns the report's size for the output it is rendering (`getOption("chef.font_paged")` or `"chef.font_web"`), in place of the global `font_set` (fpr#129). kableExtra reads it as pixels.
  - Width, rows and type: [table-paged-size.md](table-paged-size.md), [table-paged-breaks.md](table-paged-breaks.md).
- **`chf_dt()`** keeps `my_dt_table()`'s arguments (less `style_input`, which its body never reads), filter, Buttons (Excel and CSV) and frozen columns. `font_size` defaults to `chf_font()`, not `"11px"`, so one option sets the web type size for both tables (#8, decided at the gate); otherwise the widget is `identical()` to `my_dt_table()`'s on the calls the reports make, in a session whose `OutDec` is `"."`.
  - **Filter sliders under a comma `OutDec`** (#19, `probe_dt_outdec.R`, DT 0.34.0). DT writes each numeric column's slider bounds into the filter row's HTML through htmltools, which formats them with `as.character()`, and that follows `OutDec`. Under `OutDec = ","` a fractional column's bounds read `1,25`, `datatables.js` reads them as `NaN`, and noUiSlider throws `'range' value isn't numeric`. The throw stops the filter row, so **no** column gets its slider, whole-number and Date columns included; the rows still show. With a negative `scipen` the whole-number and Date bounds take the comma too (`1,5e+05`). DT's development version writes them the same way. `scipen` alone breaks nothing.
  - So `chf_dt()` sets `OutDec = "."`, and only that, while `DT::datatable()` runs; the data, the options and every argument in `...` are evaluated before it, in the caller's settings, and the cells are written at print time, outside it. The pin also changes a number in `colnames`, `caption` or a `container`, which DT itself formats. Probe: unfixed, 3 / 0 / 0 sliders for `.` / `,` / `,` with `scipen = -5`; pinned, 3 / 3 / 3, nothing thrown. The pin goes when DT writes the bounds itself: reported upstream as `rstudio/DT#1184` (2026-11-15) with the tested fix inline; the fix and a test are on our fork (`NewGraphEnvironment/DT`, branch `slider-bounds-outdec`).
- **`chf_caption()`** keeps `my_tab_caption()`'s arguments and writes the `(#tab:label)` caption bookdown needs to number a widget, taking the label as an argument (default: the current chunk's label). `chf_dt()` takes `caption_text`, after `...` because before it R would partially match `caption =` to it, and writes the numbered caption in front of the widget (#9, `probe_caption.R`):
  - bookdown numbers a table caption only on an HTML line starting `<caption` (or the line after one). A tag printed in its own chunk, raw HTML `cat()` under `results = "asis"`, and a tag put in front of the widget with `htmlwidgets::prependContent()` were all numbered, with references before and after resolved. DT's own `caption =` is not numbered: the label stays literal in the widget's JSON while references to it still get the number.
  - A label with `_` numbers nothing and leaves `@ref()` literal. References resolve by `[-:[:alnum:]]`, so a label with `/` or a non-ASCII letter gets a number no reference reaches; chef accepts ASCII letters, digits and `-` only.
  - Quarto does not read `(#tab:)`; it numbers a chunk with `#| label: tbl-` and `#| tbl-cap:`. A Quarto knit sets knitr's `quarto.version` option, which `chf_caption()` reads to stop, and `chf_dt()` stops with it.
  - A Shiny render drops prepended content, and outside bookdown nothing numbers `(#tab:)`, so in a plain R Markdown knit, a Shiny app or at the console `chf_dt()` uses DT's caption, unnumbered.
- **Forwarders.** fpr keeps `fpr_kable()`, which warns once and passes its arguments to `chef::chf_kable()`. staticimports copies its functions into each report when the report calls `staticimports::import()`, so its copies become calls to `chf_dt()` and `chf_caption()`, with the once-per-session warning in the copy. The owner set backwards compatibility aside as a constraint: the reports keep their own copies, and the forwarder (#17) adapts.
- **Imports.** `knitr`, `kableExtra` and `DT` in `Imports`, plus `htmltools` for the page CSS, `htmlwidgets` for `chf_dt()`'s caption, and `stringi` and `xml2` for the width and height estimates; `shiny` in `Suggests`, for `chf_output()`. The move closes fpr#96 and fpr#129; fpr#71 (the List of Tables) moves to chef as a known limit.

One function that picks kableExtra in print and DT on the web (`chf_table()`) was set aside for the three functions and `chf_output()`: it would bundle two argument sets that barely overlap (column freezing means nothing in print), and a report can move one helper at a time. It can go on top of them once they settle.

## Limits

- One machine, one Chrome (157, macOS) and one page size (letter, 30 mm margins) for the engine runs; the hang threshold depends on the text width, so a narrower page fails sooner.
- Why kableExtra with a fixed layout plus `break-inside: avoid` hangs was not isolated: it hung with comments whole and cut to 300 characters, and the same rule with `overflow-wrap: anywhere` and the browser's own layout printed, in kableExtra and in flextable, with the 1,495-character comment.
- That a table whose narrowest layout is wider than the page triggers the hang is inferred from the runs of 2026-11-12 and then measured ([table-paged-size.md](table-paged-size.md)); one run does not fit the inference: gt with its overflow wrapper forced visible ran past the margin, split onto a second page and printed in 3.2 s, then lost the remaining rows, while plain gt never split the table (one table page in all six of its PDFs).
- The runs come from eleven invocations of `run_engines.R`, each row with its own `run_utc`: no arguments (the base set), then `gt gt_visible flextable_flat kableExtra ncol=9`, the same four with `font=9`, `kableExtra font=9 avoid=1`, `kableExtra flextable_flat avoid=1 fixed=1`, `kableExtra fixed=1`, `kableExtra wrap=1` and `kableExtra wrap=1 avoid=1`; #10 added three on 2026-11-16 (`kableExtra font=11 ncol=11`, `kableExtra ncol=10`, `kableExtra font=10 ncol=12`).
