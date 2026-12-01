# Which table engine prints a long table cleanly in the paged PDF

**Verified:** 2026-11-25 (the engine runs are of 2026-11-12) · **Issues:** #1 · **Produced by:** `research/table-engine/run_engines.R`, `check_outputs.R` (runs 2026-11-12 19:59–20:37 UTC and later invocations, `results.csv`, `checks.csv`, PDFs in `research/table-engine/out/`; gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, knitr 1.52, pagedown 0.24, bookdown 0.47, DT 0.34.0, headless Chrome 157 on macOS). Run record: `planning/archive/2026-11-issue-1-table-engine/`. What each paged-PDF rule rests on is in [table-pdf-sizing.md](table-pdf-sizing.md), [table-pdf-page-breaks.md](table-pdf-page-breaks.md) and [table-browser-measure.md](table-browser-measure.md); Quarto with Typst is in [table-quarto-typst.md](table-quarto-typst.md); the functions built on this choice are in [table-functions.md](table-functions.md).

## The answer

**chef builds on kableExtra for print, and DT for the web book and Shiny.** kableExtra was the only engine that printed the full 13-column test table with every row, readable cells, the header repeated on every page, nothing past the margins and a numbered, cross-referenced caption. With one CSS rule (`tr { break-inside: avoid; }`) it also split no rows across pages. gt printed at most two pages of rows, whatever it was given. flextable printed only with fewer columns, or with every word allowed to break mid-word, and either way its caption lost its number and the cross-reference printed `??`.

Three things chef has to do around kableExtra, each measured:
1. **Never put a scroll box in print:** it clips the table to its first 10 rows and nothing warns.
2. **Keep rows whole,** since a row pagedown splits loses cells, and then handle the row too tall for a page, and a table that starts low on a page ([table-pdf-page-breaks.md](table-pdf-page-breaks.md)).
3. **Keep the header with the widest row no wider than the text block,** or the print hangs ([table-pdf-sizing.md](table-pdf-sizing.md)); estimating that in R and confirming it in the browser is in [table-browser-measure.md](table-browser-measure.md).

**DT is maintenance-only** (its previous maintainer, replying on `rstudio/DT#1184`, 2026-11-30): it still works and is on CRAN, but fixes may not land. Whether lt, a newer package that draws static and interactive tables from one spec, could take the web book and Shiny, or print as well, is being evaluated in #75.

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

## Limits

- One machine, one Chrome (157, macOS) and one page size (letter, 30 mm margins) for the engine runs; the hang threshold depends on the text width, so a narrower page fails sooner.
- Why kableExtra with a fixed layout plus `break-inside: avoid` hangs was not isolated: it hung with comments whole and cut to 300 characters, and the same rule with `overflow-wrap: anywhere` and the browser's own layout printed, in kableExtra and in flextable, with the 1,495-character comment.
- That a table whose narrowest layout is wider than the page triggers the hang is inferred from the runs of 2026-11-12 and then measured ([table-pdf-sizing.md](table-pdf-sizing.md)); one run does not fit the inference: gt with its overflow wrapper forced visible ran past the margin, split onto a second page and printed in 3.2 s, then lost the remaining rows, while plain gt never split the table (one table page in all six of its PDFs).
- The runs come from eleven invocations of `run_engines.R`, each row with its own `run_utc`: no arguments (the base set), then `gt gt_visible flextable_flat kableExtra ncol=9`, the same four with `font=9`, `kableExtra font=9 avoid=1`, `kableExtra flextable_flat avoid=1 fixed=1`, `kableExtra fixed=1`, `kableExtra wrap=1` and `kableExtra wrap=1 avoid=1`; #10 added three on 2026-11-16 (`kableExtra font=11 ncol=11`, `kableExtra ncol=10`, `kableExtra font=10 ncol=12`).
