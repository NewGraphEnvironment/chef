# Which table engine prints a long table cleanly in the paged PDF

**Verified:** 2026-11-12 · **Issues:** #1 · **Produced by:** `research/table-engine/run_engines.R`
and `check_outputs.R` (runs 19:59–20:24 UTC, `results.csv`, `checks.csv`, PDFs in
`research/table-engine/out/`) · gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, pagedown 0.24,
bookdown 0.47, DT 0.34.0, Chrome on macOS.

## The answer

**Build chef on kableExtra.** It was the only engine that put all 120 rows of the test table
into the paged PDF, with the header repeated on every page and nothing past the margins. With
one CSS rule (`tr { break-inside: avoid; }`) it also split no rows across pages. gt printed at
most two pages of rows, whatever it was given. flextable hung on the full-width table and,
where it printed at all, lost its caption number and cross-reference.

Three things chef has to do around kableExtra, each measured here:

1. **Never put a scroll box in print.** `fpr_kable()` adds `scroll_box()` by default, and in the
   PDF that box clips the table to its first 10 rows. The other 110 rows are missing, and
   nothing warns.
2. **Keep rows whole.** A row that pagedown splits across a page loses cells. Its
   continuation prints shifted, without the id, stream, road and date, and the end of the row
   before it can vanish too. In 5 of the 8 kableExtra and `fpr_kable` runs that split rows, at
   least one crossing id went missing from the PDF. With `break-inside: avoid`, every row printed
   whole and none went missing.
3. **Keep the table no wider than the text block.** At 9 pt the 13-column table hung
   `chrome_print()` until it timed out, in kableExtra and in flextable. It printed when it had
   fewer columns, smaller type, or a fixed layout that forces the fit. The long cell was not
   the cause: the table's longest word is 17 characters, the hang happened with comments cut
   to 300 characters, and the 1,495-character comment printed once the columns fit. That a
   table's narrowest layout being wider than the page is what triggers the hang is inferred
   from those runs; no run measured that width directly. gt ran off the margin without
   hanging, because it never tried to split the table.

DT stays the web book and Shiny path whatever the print engine is. Its caption is numbered and
cross-referenced in the web book the same way the reports do it now.

## What was rendered

The test table is 120 PSCIS stream crossing assessments since 2019 (BC Data Catalogue,
`WHSE_FISH.PSCIS_ASSESSMENT_SVW`, Open Government Licence – British Columbia, retrieved
2026-11-12 by `make_table.R`). It has 13 columns and three free-text comments of 606, 732 and
1,495 characters. Comments containing a URL were left out: a URL is one unbreakable token
(88 characters in this data) that would test something other than long text. Each run also cut
every comment to 300 characters.

Each engine rendered one R Markdown page (`table-engine.Rmd`) to two outputs:

- **Paged PDF:** `pagedown::html_paged` then `chrome_print()`, on a letter page with 30 mm
  margins, a 10 pt body and the caption kept with its table, as in the reports.
- **Web book:** `bookdown::html_document2`, the format `bookdown::gitbook` builds on.

The page carries a numbered caption, a cross-reference to the table before it and another after
it, and a List of Tables. Every engine is set to 9 pt (12 px) type and full width, except
`fpr_kable`, which runs exactly as reports call it (`font = 9`, which kableExtra reads as 9 px).
Each render ran in its own R process with a 300 s limit, and `chrome_print()` had its own 120 s
limit (a clean print here took 3–6 s). Every invocation of the harness began with a control
print of a trivial page; all six succeeded, in 2.8 s, so the timeouts below come from the
documents, not from Chrome.

## Results

From `checks.csv`, which reads the words on each PDF page with `pdftools::pdf_data()`. Every
row is the full comments. The 300-character runs hung or printed exactly where these did; which
rows a split lost differed between the two.

| configuration | print | pages | rows missing | header on every table page | rows split | words past margin | caption + cross-ref | List of Tables |
|---|---|---|---|---|---|---|---|---|
| gt, 9 pt, 13 columns | ok, 3.3 s | 7 | 109 of 120 | yes (1 page) | 0 | 1 | yes | no |
| gt, `overflow: visible`, 6.75 pt | ok, 3.2 s | 7 | 99 | yes (2 pages) | 0 | 53 | yes | no |
| flextable (default), 9 pt | **timeout** | | | | | | | |
| flextable, `ft.shadow = FALSE`, 9 pt or 6.75 pt | **timeout** | | | | | | | |
| flextable, `ft.shadow = FALSE`, 9 pt, 9 columns | ok, 4.9 s | 32 | 0 | yes | 19 | 0 | **??** | no |
| kableExtra, 9 pt, 13 columns | **timeout** | | | | | | | |
| kableExtra, 9 pt, 9 columns | ok, 4.2 s | 22 | 2 | yes | 6 | 0 | yes | no |
| kableExtra, 6.75 pt, 13 columns | ok, 4.2 s | 18 | 0 | yes | 9 | 0 | yes | no |
| **kableExtra, 6.75 pt, 13 columns, rows kept whole** | ok, 4.2 s | 18 | **0** | **yes** | **0** | **0** | **yes** | no |
| kableExtra, 9 pt, fixed layout | ok, 5.3 s | 46 | 1 | yes | 6 | 0 | yes | no |
| kableExtra, 9 pt, fixed layout, rows kept whole | **timeout** | | | | | | | |
| `fpr_kable()` as shipped (scroll box) | ok, 3.1 s | 5 | **110** | yes (1 page) | 0 | 0 | yes | no |
| `fpr_kable(scroll = FALSE)` | ok, 4.6 s | 18 | 0 | yes | 9 | 0 | yes | no |

The page images agree with the table. gt's table runs off the right margin and simply ends. The
`fpr_kable()` scroll box shows its first 10 rows and nothing more. The fixed layout breaks words
mid-word, with no hyphen ("Structu / re", "Passab / le"), which is why it runs to 46 pages. A
row missing from a split run was checked against the PDF's full text, not only its word
positions: the id is not there.

In the web book, the caption was numbered and both cross-references resolved for every engine,
DT included: 40 of 40 pages.

## Why each engine came out the way it did

- **gt** wraps its table in a `<div>` with `overflow-x/y` set (`hidden` with
  `container.overflow.* = FALSE`, `auto` with `TRUE`). paged.js does not split an element with
  overflow set, so the table stops at the first page. Overriding that div to `visible` let it
  continue for one more page, at 6.75 pt or with 9 columns, then it ended with the remaining
  rows gone. gt's columns also do not narrow to the text width, so the right-hand columns
  were cut off.
- **flextable** renders into a shadow DOM by default, which paged.js treats as one block it
  cannot split. With `ft.shadow = FALSE` it paginates, but its autofit columns are wider than
  kableExtra's at the same size. So it hung even at 6.75 pt, and in paged output its caption
  lost its number and the cross-reference printed `??`.
- **kableExtra** emits a plain HTML `<table>` with a real `<thead>`. pagedown splits it across
  pages and repeats the header itself (`RepeatingTableHeadersHandler` in pagedown's `hooks.js`).
  It failed on width and on rows split across pages, and both have a remedy: fewer columns or
  smaller type, and rows kept whole. Fixed layout forces the fit but makes the table unreadable.
- **The List of Tables** is empty for every engine. pagedown builds it (`loft.lua`) from
  pandoc's own tables, and all three engines write raw HTML. So fpr#71 is a limit of the
  approach, not of kableExtra.

## The function names this leads to

This is a proposal for the user to settle; each function gets its own issue once its name is
agreed. chef keeps the reports' split, a static table for print and an interactive one for
the web, and puts both behind one entry point later.

| proposed | replaces | engine | outputs |
|---|---|---|---|
| `chf_kable(dat, caption = NULL, font_size = getOption("chef.font_size"), footnote = NULL, col_width_min = NULL, scroll = NULL)` | `fpr::fpr_kable()` | kableExtra | paged PDF, web book |
| `chf_dt(dat, cols_freeze_left = 3, page_length = 10, font_size = "11px", ...)` | `my_dt_table()` (staticimports) | DT | web book, Shiny |
| `chf_caption(caption, label = knitr::opts_current$get("label"), tip = TRUE)` | `my_tab_caption()` (staticimports) | raw HTML caption | web book |

What each one settles:

- **`chf_kable()`**
  - Caption and label: from `caption` and the chunk label, the way bookdown numbers them now.
  - Scroll box: `scroll = NULL` means on in HTML outputs and never in paged output. That fixes
    the silent clipping above and the truncated report in fpr#96.
  - Page CSS: it carries the print rule that keeps rows whole, which also stops rows losing
    cells at a page break.
  - Type size: from `getOption("chef.font_size")`, which a report sets once for each output.
    This replaces the global `font_set` (fpr#129), and the size is documented as pixels.
  - Width: it should warn when a table is likely too wide for the page. No measure of "likely"
    was tested here, so that check gets its own issue.
- **`chf_dt()`** keeps `my_dt_table()`'s filter, Buttons (Excel and CSV) and frozen columns.
- **`chf_caption()`** writes the `(#tab:label)` caption that bookdown needs to number a widget.
  It takes the label as an argument and defaults to the current chunk's label.
- **Forwarders.**
  - fpr keeps `fpr_kable()`, which warns once and calls `chef::chf_kable()`.
  - staticimports copies its functions into each report when the report calls
    `staticimports::import()`, so its copies become calls to `chf_dt()` and `chf_caption()`.
    The once-per-session warning lives in the copy.
- **Imports.** `knitr`, `kableExtra` and `DT` in `Imports`, plus `htmltools` for the page CSS.
- **fpr issues.** The move closes fpr#96 and fpr#129. fpr#71 (the List of Tables) moves to chef
  as a known limit.

**The alternative** is one function, `chf_table(dat, caption, interactive = NULL)`, that picks
kableExtra in print and DT on the web. It is the "define once" promise in a single call, but
it bundles two argument sets that barely overlap (column freezing means nothing in print). I
recommend the three functions first and `chf_table()` on top of them once they settle, so a
report can move one helper at a time.

## Limits

- One machine, one Chrome and one page size (letter, 30 mm margins). The hang threshold
  depends on the text width, so a narrower page fails sooner.
- Why fixed layout plus `break-inside: avoid` hangs was not isolated. With whole comments, the
  1,495-character comment in a narrow column makes a row taller than a page, which the rule
  cannot honour. With comments cut to 300 characters it hung too, and no row there is
  obviously taller than a page. A row taller than a page is a risk for the rule chef ships,
  so `chf_kable()`'s issue should test one.
- `font_px` in `results.csv` is the size set for the engines under test. `fpr_kable` ignores
  it and renders at 9 px.
- The runs come from six invocations of `run_engines.R`, each row with its own `run_utc`:
  with no arguments (the base set), then `gt gt_visible flextable_flat kableExtra ncol=9`, the
  same four with `font=9`, `kableExtra font=9 avoid=1`, `kableExtra flextable_flat avoid=1
  fixed=1`, and `kableExtra fixed=1`.
