# Which table engine prints a long table cleanly in the paged PDF

**Verified:** 2026-11-12 (pagedown), 2026-11-13 (Typst; the tall row under "Limits"), 2026-11-14
(widget captions), 2026-11-15 (kableExtra type size; DT filter sliders), 2026-11-16 (table width),
2026-11-17 (Markdown in a cell; row height), 2026-11-18 (Typst on Quarto 1.10.19, the book; a
table starting low on a page), 2026-11-20 (fitting from the browser's layout), 2026-11-21 (type scale; a floor under each column of a wrapped table), 2026-11-22 (the browser's fit shipped; re-run after #46), 2026-11-24 (a row and its page-mates; a table printed twice after a heading) · **Issues:** #1, #3,
#4, #6, #7, #9, #10, #13, #18, #19, #22, #26, #34, #36, #40, #41, #38, #46, #47, #48, #50, #51, #54, #55, #66, #70 · **Produced by:**
`research/table-engine/probe_page_layout.R` (2026-11-24; `results_page_layout.csv`, and `results_page_layout_464956b.csv` for the handler before #70; pagedown 0.24 with paged.js 0.1.43);
`research/table-engine/probe_browser_fit.R` re-run 2026-11-22 21:39–21:42 UTC with two more typographies (`results_browser_fit.csv`; pagedown 0.24 with paged.js 0.1.43, bookdown 0.47; #47's own run is that file at commit 9d2085a) and `probe_late_word.R` (2026-11-22 22:04 UTC) for what shipped in #48;
`research/table-engine/probe_row_height.R` re-run 2026-11-21 15:47 UTC for the floor (`results_row_height.csv`) and the print test `in a table marked too wide every column stays readable` in `tests/testthat/test-chf_kable.R`;
`research/table-engine/probe_type_scale.R` for the type scale (runs 2026-11-21 00:50 UTC,
`results_type_scale.csv`, `results_type_scale_web.csv`, pictures in `out/type_scale/`; poppler's
pdftotext 26.08.0 for the word boxes);
`research/table-engine/probe_browser_fit.R` with its handler `probe_browser_fit.js` for fitting from
the browser's layout (runs 2026-11-20 22:51–23:12 UTC, `results_browser_fit.csv`,
`results_browser_fit_warn.csv`, `results_browser_fit_hang.csv`, PDFs in `out/browser_fit/`; pagedown
0.25 with paged.js 0.1.43, bookdown 0.48, rmarkdown 2.32, chromote 0.5.1, headless Chrome 158 on
macOS); `research/table-engine/probe_caption_low.R` for a table starting low
on a page (runs 2026-11-18 17:19–17:27 UTC on the shipped handler, `results_caption_low.csv`,
`results_caption_low_cases.csv`, `results_caption_low_fork.csv`);
`research/table-engine/probe_markdown_cells.R` for Markdown in a cell (run 2026-11-17,
`results_markdown_cells.csv`, pandoc 3.9.0.2);
`research/table-engine/probe_row_height.R` and `probe_tall_row_threshold.R` for row height (runs
2026-11-17 22:31 and 22:45–22:55 UTC, `results_row_height.csv`, `results_tall_row_threshold.csv`);
`research/table-engine/probe_table_width.R`, `probe_wide_row.R` and `probe_breaks.R` for the
table width (runs 2026-11-16 00:05–01:00 UTC, `results_table_width.csv`, `results_wide_row.csv`,
`results_breaks.csv`, three more
`run_engines.R` invocations in `results.csv`, PDFs in `out/` and `out/wide_row/`);
`research/table-engine/probe_caption.R` for the widget captions (2026-11-14);
`probe_dt_outdec.R` for the DT filter sliders (runs 2026-11-15, `results_dt_outdec.csv`);
`research/table-engine/run_engines.R`, `check_outputs.R` and `probe_output.R` (runs 2026-11-12
19:59–20:37 UTC, `results.csv`, `checks.csv`, PDFs in `research/table-engine/out/`);
`probe_tall_row.R` (run 2026-11-13 18:11–18:15 UTC, `results_tall_row.csv`);
`run_quarto.R`, `run_book.R`, `check_outputs.R`, `compare_quarto.R`, `probe_tall_rows.R`, `probe_juice_cut.R` and `probe_typst_hang.R` for
Typst on Quarto 1.10.19 (grid 2026-11-18 00:00–00:08 UTC, the book, juice runs and probe to 00:12,
`results_quarto.csv`, `checks_quarto.csv`, PDFs and the book's Typst source in
`research/table-engine/out/typst/`); the same scripts and `probe_typst_columns.R` on Quarto 1.8.25
(runs 2026-11-13 05:14–06:04 UTC, files at commit 638d1d7) · gt 1.3.0,
flextable 0.10.4, kableExtra 1.4.0, knitr 1.52, pagedown 0.24, bookdown 0.47, DT 0.34.0, Chrome on
macOS; Quarto 1.10.19 with Typst 0.15.1 and Pandoc 3.10 (bundled with RStudio 2026.11.0), and
before it 1.8.25 with Typst 0.13.0 and Pandoc 3.6.3 (bundled with RStudio 2026.01.0).

## The answer

**Build chef on kableExtra.** It was the only engine that printed the full 13-column test table
with every row, readable cells, the header repeated on every page, nothing past the margins and
a numbered, cross-referenced caption. With one CSS rule (`tr { break-inside: avoid; }`) it also
split no rows across pages. gt printed at most two pages of rows, whatever it was given.
flextable printed only with fewer columns, or with every word allowed to break mid-word, and
either way its caption lost its number and the cross-reference printed `??`.

Three things chef has to do around kableExtra, each measured here:

1. **Never put a scroll box in print.** `fpr_kable()` adds `scroll_box()` by default, and in the
   PDF that box clips the table to its first 10 rows. The other 110 rows are missing, and
   nothing warns.
2. **Keep rows whole.** A row that pagedown splits across a page loses cells. Its
   continuation prints shifted, without the id, stream, road and date, and the end of the row
   before it can vanish too. In 5 of the 8 kableExtra and `fpr_kable` runs that split rows and
   whose ids can be read, at least one crossing id went missing from the PDF. In kableExtra,
   `break-inside: avoid` printed every row whole with none missing, with comments whole and cut.
   The rule is not a guarantee: in both flextable runs that used it, row 197446 is missing
   (page 13 ends at 197445; no page carries 197446), so chef's own tests should count the rows
   in the PDF.

   *Revised 2026-11-18 (#34):* kept whole, a first row that does not fit below the caption and
   header on the page the table starts on moves to the next page alone, and the PDF lost the
   caption (details under "Limits"). chef now ships a paged.js handler that moves such a table
   whole.
3. **Keep the table no wider than the text block.** At 9 pt the 13-column table hung
   `chrome_print()` until it timed out, in kableExtra and in flextable. kableExtra printed with
   fewer columns, smaller type, or `overflow-wrap: anywhere` (which lets any word break, so the
   table's narrowest layout shrinks), alone or with a fixed layout. flextable printed only with
   fewer columns or `overflow-wrap: anywhere`; at 6.75 pt it still hung. The long cell was not the cause: the
   comments' longest word is 17 characters (the table's, a road name, is 19), the hang
   happened with comments cut to 300 characters, and the 1,495-character comment printed once
   the columns fit. That a table's narrowest layout being wider than the page triggers the
   hang is inferred from those runs; no run measured that width directly, and one run does not
   fit it: gt with its overflow wrapper forced visible (`gt_visible`, at 6.75 pt or with 9
   columns) ran past the margin, split onto a second page and printed in 3.2 s, then lost the
   remaining rows. Plain gt never split the table (one table page in all six of its PDFs), so
   its running past the margin says nothing either way. Letting any word break
   keeps the PDF building, but it breaks ids, stream names and roads mid-word, so it is a
   fallback, not a fix.

   *Revised 2026-11-16 (#10):* measured, and narrowed. What has to fit is not the whole table
   but **the header with the widest row**, because paged.js lays the table out a page at a time.
   The table that hung needs 656 px for its header alone (589 px of text width), so no page can
   hold it. Tables up to 600 px wide as a whole printed inside the margins, since each page held
   only rows that fitted. One row too wide under a header that fits printed too, running 5–12
   words past the margin on its page. Details under `chf_kable()`'s Width, below.

   *Revised 2026-11-20 (#47):* chef's width and row-height estimates match the browser's layout
   at the reports' typography, on letter and A4. Under another font or a taller line height
   they read low, and a row they missed hung the layout. A paged.js handler can measure the
   browser's layout before pagination (a row alone with its header; beside other rows a row printed
   up to 8 lines taller, the largest gaps on pages that also held part of a split row), and its
   warnings reach R through `chrome_print()`. Details under
   [Fitting from the browser's layout](#fitting-from-the-browsers-layout-47).

DT stays the web book and Shiny path whatever the print engine is. Its caption is numbered and
cross-referenced in the web book the same way the reports do it now.

**chef builds the pagedown renderer first, and Typst second.** On Quarto 1.10.19 a Quarto book
printed the 9-column table to Typst with every row, the header on every table page and a numbered,
cross-referenced caption, and the hang Quarto 1.8.25 showed with rows kept whole is gone. As on
pagedown, 13 columns do not fit, and a row taller than a page needs handling: kept whole, Typst
cuts it off at the page foot. chef would supply the list of tables, the page and a table path other
than kableExtra, and a broken Quarto step for HTML tables (#36) must be settled before a Typst
report ships. Details are under [Quarto with Typst](#quarto-with-typst).

## What was rendered

The test table is 120 PSCIS stream crossing assessments since 2019 (BC Data Catalogue,
`WHSE_FISH.PSCIS_ASSESSMENT_SVW`, retrieved 2026-11-12 by `make_table.R`). It has 13 columns and 114 non-empty free-text comments, three
of them 600 characters or longer (606, 732 and 1,495). Comments containing a URL were left
out: a URL is one unbreakable token far longer than any word, which would test something other
than long text. Each run also cut every comment to 300 characters.

Each print engine rendered one R Markdown page (`table-engine.Rmd`) to two outputs; DT, which
is interactive, rendered to the web book only:

- **Paged PDF:** `pagedown::html_paged` then `chrome_print()`, on a letter page with 30 mm
  margins, a 10 pt body and the caption kept with its table, as in the reports.
- **Web book:** `bookdown::html_document2`, the format `bookdown::gitbook` builds on.

The page carries a numbered caption, a cross-reference to the table before it and another after
it, and a List of Tables. Every print engine is set to 9 pt (12 px) type and full width, except
`fpr_kable`, which runs exactly as reports call it (`font = 9`, which kableExtra reads as 9 px).
DT keeps its own styling, as `my_dt_table()` does.
Each render ran in its own R process with a 300 s limit, and `chrome_print()` had its own 120 s
limit (a clean print here took 3–6 s). Every invocation of the harness began with a control
print of a trivial page; all eight succeeded, in 2.8–3.3 s, so the timeouts below come from
the documents, not from Chrome.

## Results

From `checks.csv`, which reads the words on each PDF page with `pdftools::pdf_data()`. Every
row is the full comments. The 300-character runs hung or printed exactly where these did; which
rows a split lost differed between the two. "Rows split" counts the pages that carry part of
the row before them, in any cell. Where the ids themselves wrap across lines, the id-based
columns cannot be read and show "ids wrap".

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

The page images agree with the table. gt's table runs off the right margin and simply ends. The
`fpr_kable()` scroll box shows its first 10 rows and nothing more. The fixed layout breaks words
mid-word, with no hyphen ("Structu / re", "Passab / le"), which is why it runs to 46 pages; a
word broken mid-letter cannot be matched to its row, so that run's split count is a lower
bound. `overflow-wrap: anywhere` breaks words the same way in the id, stream and road columns
("19740 / 0"), so the checker cannot count those runs' rows; for flextable's, the loss of row
197446 was read from the page order instead. A row missing from a split run was checked against
the PDF's full text, not only its word positions: the id is not there.

In the web book, the caption was numbered and both cross-references resolved for every engine,
DT included: 44 of 44 pages.

## Why each engine came out the way it did

- **gt** wraps its table in a `<div>` with `overflow-x/y` set (`hidden` with
  `container.overflow.* = FALSE`, `auto` with `TRUE`). paged.js does not split an element with
  overflow set, so the table stops at the first page. Overriding that div to `visible` let it
  continue for one more page, at 6.75 pt or with 9 columns, then it ended with the remaining
  rows gone. gt's columns also do not narrow to the text width, so the right-hand columns
  were cut off.
- **flextable** renders into a shadow DOM by default, which paged.js treats as one block it
  cannot split. With `ft.shadow = FALSE` it paginates, but it hung at 6.75 pt where kableExtra
  printed, which suggests its autofit columns lay out wider; no run measured column widths. In paged output its caption lost
  its number and the cross-reference printed `??`. Its own class rule sets
  `table-layout: auto`, which outranks a page's `table-layout: fixed`, so in the "fixed
  layout" runs only `overflow-wrap: anywhere` reached flextable; that is the row in the table.
- **kableExtra** emits a plain HTML `<table>` with a real `<thead>`. pagedown splits it across
  pages and repeats the header itself (`RepeatingTableHeadersHandler` in pagedown's `hooks.js`).
  It failed on width and on rows split across pages, and both have a remedy: fewer columns or
  smaller type, and rows kept whole. A fixed layout or letting any word break forces the fit
  but breaks words mid-letter.
- **The List of Tables** is empty for every engine. pagedown builds it (`loft.lua`) from
  pandoc's own tables, and all three engines write raw HTML. So fpr#71 is a limit of the
  approach, not of kableExtra.

## Quarto with Typst

**Typst now prints the long table at 9 columns as a book, so it becomes chef's second print
renderer, built after pagedown.** On Quarto 1.10.19 (Typst 0.15.1, Pandoc 3.10, the copy bundled
with RStudio 2026.11.0), a Quarto book printed the 9-column table with no row missing or stacked,
though with rows kept whole six rows taller than a page lost their end, the header repeated on
every table page, a numbered caption, both cross-references
resolved and the list of tables chef supplies (#4). The hang with rows kept whole at 7 pt, which
Quarto 1.8.25 showed (#3), is gone. Five things stand between that and a report:

- **chef supplies the list of tables.** The book format's own list comes out titled but empty.
- **chef supplies the page.** The book format prints on A4 whatever the document asks for.
- **chef handles a row taller than a page.** With rows kept whole, Typst runs such a row off the foot
  of the page and never prints the rest of it; with rows allowed to split, nothing is lost. On
  pagedown the same row hung the print until chef split it (#13).
- **The table path is not kableExtra**, which Quarto refuses for Typst, but `kable_html` (gt with its
  CSS printed worse, below).
- **HTML tables depend on a Quarto step that is broken both ways** (juice, below). As our machines
  stand, a gt table loses its styling. If that step is repaired, a long table can vanish. #36
  carries the three defects found here to their projects.

The page-width limit is the same as on pagedown: 13 columns do not fit the text block in Typst
either.

### What was rendered

Typst lays the table out itself, with no browser in the print path. The same test table went
through one Quarto page (`table-engine.qmd`: letter, 30 mm margins, 10 pt body, the table at 9 pt,
the same prose with Quarto cross-references) to Typst and to HTML, and through a two-chapter
Quarto book (`book/`) to Typst and to the web book. Each render ran as its own `quarto render` with
a 300 s limit. A grid render that printed took 2.5–4.8 s to Typst and 3.6–4.3 s to HTML (the two
kableExtra renders failed in 1.4 s), and the control render
of a trivial page took 0.9–1 s.

Four switches made the grid. All 110 of its Typst runs are in `results_quarto.csv`, with the book's
three renders and the juice runs below.

- **Table path.** `kable_md` is a knitr pipe table. `kable_html` is knitr's HTML table, which Quarto
  parses into a table of its own. `gt` reaches Typst the same way, as HTML. kableExtra could not
  run: `kable_styling()` declares an HTML dependency, and Quarto refuses those in a Typst document.
  The `prefer-html: true` its error message offers applies only to markdown outputs
  (`share/rmd/execute.R`, `is_html_prefered()`, the same file in 1.8.25 and 1.10.19).
- **Figure breakable or not.** Quarto puts a captioned table inside a Typst `figure`, which is one
  unbreakable block by default. The breakable runs add
  `#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)`.
- **Rows kept whole** (`#set table.cell(breakable: false)`), the counterpart of #1's
  `break-inside: avoid`.
- **Column widths.** Quarto's default, or `tbl-colwidths: false`.

Each combination ran with comments in full and cut to 300 characters, at 13 columns and 9 pt,
9 columns and 9 pt, and 13 columns and 7 pt. The book ran the grid's best case: `kable_html`,
9 columns at 9 pt, breakable figure, rows kept whole.

Two more columns in `checks_quarto.csv` catch a way Typst fails that #1's checks cannot see.
**Rows stacked** counts ids printed on the same line as another id. **Words overprinted** counts
words whose boxes overlap another word on their line. Typst draws text it cannot place, so a lost
row's text is still in the PDF and "rows missing" stays at 0. **Words below the page** counts words
printed below the bottom margin, page numbers aside: a kept-whole row taller than a page runs off the
page's foot while its id still prints, and a shorter one can spill into the margin.
`probe_tall_rows.R` tells the two apart: for the row at the foot of each such page, it looks for
the end of its comment anywhere in the PDF. For these runs the
header check reads the header words of the columns printed, not of all 13 (`check_outputs.R`).

### Results

Full comments, Quarto 1.10.19:

| configuration | render | pages | rows missing | rows stacked | header on every table page | rows split | words below the page | words past margin | words overprinted |
|---|---|---|---|---|---|---|---|---|---|
| Quarto's defaults (unbreakable figure), any path, 13 columns, 9 pt | ok, 3.7–4.3 s | 3 | 0 | **112–114** | yes (1 page) | 0 | 1,023–1,994 | 38–124 | 1,018–2,134 |
| gt, breakable, 13 columns | ok, 4.6 s | 51 | 0 | 0 | yes | 37 | 0 | 134 | 50 |
| gt, breakable, rows whole, 13 columns | ok, 4.6 s | 37 | 0 | 0 | yes | 0 | **104** | 93 | 50 |
| `kable_html`, breakable, rows whole, 13 columns | ok, 4.1–4.3 s | 37 | 0 | 0 | yes | 0 | **104** | 177 | 266 |
| `kable_md`, breakable, 13 columns | ok, 3.6 s | 18 | 0 | 0 | printed, but overprinted | 2 | 0 | 192 | 2,820 |
| gt, breakable, 13 columns, 7 pt | ok, 4.4–4.8 s | 35 | 0 | 0 | yes | 24 | 0 | 19 | 10 |
| gt, breakable, rows whole, 13 columns, 7 pt | ok, 4.4–4.5 s | 30 | 0 | 0 | yes | 0 | **101** | 17 | 10 |
| `kable_html` (and the pipe table with `tbl-colwidths: false`), breakable, rows whole, 13 columns, 7 pt | ok, 3.9–4.2 s | 30 | 0 | 0 | yes | 0 | **101** | 25 | 24 |
| **gt or `kable_html`, breakable, 9 columns** | ok, 3.7–4.0 s | 33 | **0** | **0** | **yes** | 23 | **0** | 5 | **0** |
| gt or `kable_html`, breakable, rows whole, 9 columns | ok, 3.6–4.0 s | 29 | 0 | 0 | yes | 0 | **79** | 4 | 0 |
| `kable_md` with `tbl-colwidths: false`, breakable, rows whole, 9 columns | ok, 3.5 s | 29 | 0 | 0 | yes | 0 | **79** | 4 | 0 |
| the book (`kable_html`, breakable, rows whole, 9 columns, A4) | ok, 4.8 s | 35 | 0 | 0 | yes | 0 | **49** | 7 | 0 |

In all 108 grid PDFs and the book the caption was numbered ("Table 1:", "Table 1.1:" in the book)
and both cross-references resolved; every PDF with the stand-in outline listed the table. In all
9 HTML pages (8 from the grid, and the book's chapter) the caption was numbered and both
cross-references resolved.

`compare_quarto.R 638d1d7` lists what moved from the 1.8.25 run, against its checks as re-run at
that commit with the header fix (the table-span overflow and words below the page came later):

- The five 7 pt rows-kept-whole runs that hung now print, with every row present and none split,
  and long rows cut off at the page foot, as below.
- With rows allowed to split, Typst 0.15.1 splits a few more: at 9 columns 23 rows where 1.8.25
  split 19 for gt and `kable_html` (13 where it split 11, with comments cut to 300), 20 and 14 for
  the pipe table with `tbl-colwidths: false`, and one in the 13-column pipe table cut to 300, where
  there were none. The PDFs are as long as before; one more page holds only the continuation of a
  split row, so the count of pages carrying an id fell by one in four of those runs.
- Nothing else moved but words overprinted, by one word in 20 runs. The table-span overflow also
  reads differently in 20 runs, because it is counted differently now, not because the PDFs moved.
- The rows cut off at the page foot are not new: in the 1.8.25 PDFs at 638d1d7, the 9-column
  kept-whole runs of gt and `kable_html` have the same 79 words below the page and gt's 13-column one
  the same 104, while gt's 9-column run with rows allowed to split and `kable_html`'s kept whole with
  comments cut to 300 have none. #3 read the kept-whole runs as losing no row.

What the runs show:

- **Quarto's defaults lose the table.** In all 36 unbreakable runs, the rows that do not fit on
  the table's page are drawn on top of each other at its foot (109–114 ids stacked).
- **A breakable figure fixes that.** None of the 72 breakable runs misses or stacks a row. Typst
  repeats the header on every table page in every gt and `kable_html` run. It splits rows across
  pages unless they are kept whole (up to 37 rows); kept whole, none of the 36 runs splits a row.
  On the 1.8.25 page images, a split row's cells carried on in place under the repeated header.
- **Kept whole, a row taller than a page loses its end.** Typst places it on a fresh page, runs it
  past the foot and prints the rest nowhere. With full comments in a narrow comment column, 6 rows
  lose their end at 9 columns, 7 at 7 pt and 13 at 13 columns, three of those with comments of only
  329–350 characters; cut to 300 characters, 9 rows still lose theirs at 13 columns
  (`probe_tall_rows.R`). Words below the page read 79–104 in those full-comment runs and 95 in the 13-column runs
  cut to 300. Allowed to split, no run prints a word below the page. Cut to 300 at 9 columns or at
  7 pt, no row is that tall.
- **13 columns at 9 pt does not fit the text block.** Pandoc writes 13 automatic columns. Typst
  narrows them to share the text width, and words that do not fit a narrowed column run into the
  next one and past the right margin: 92–246 words past it and 50–266 overprinted in the breakable
  gt and `kable_html` runs. Giving the comment column the remaining width does not help
  (`probe_typst_columns.R`, on 1.8.25): the other 12 columns at their natural widths already take
  more than the text block, so the comment gets no width at all. Typst prints such a table
  overprinted, where pagedown hung.
- **9 columns fit for gt, `kable_html`, and the pipe table with `tbl-colwidths: false`.** A few
  words that cannot be broken ("Weyrhauser", "(40-120mm") still run past the margin in the narrow
  comment column: with comments in full, 4 words with rows kept whole, up to 12 pt (gt) or 32 pt
  (`kable_html`) past, and a fifth with rows allowed to split, up to 16 pt and 38 pt; with comments
  cut to 300, 3 words either way. The pipe table at its default widths
  does not fit even at 9 columns: 152–188 words past the margin and 666–1,852 overprinted.
- **Column widths matter only for the pipe table.** gt and `kable_html` carry no widths in their
  HTML, so `tbl-colwidths` changed nothing for them. The pipe table takes its widths from its dash
  counts: the 1,495-character comment gets 85% of the width, and the other columns overprint. With
  `tbl-colwidths: false` it prints like the other two.
- **No hang with rows kept whole at 7 pt.** On 1.8.25, 5 of the 6 full-comment runs hung, and
  `probe_typst_hang.R` placed the hang in Typst 0.13.0, on the `table.cell(breakable: false)` rule.
  On 1.10.19 all six print in 30 pages, or 15 for the pipe table at default widths, the five with a
  narrow comment column losing the ends of 7 rows as above, and the same
  probe renders the hung configuration in 4.1 s and compiles its Typst in 0.5 s, 0.6 s without the
  rule.

### The book

Quarto 1.9 and later render a book to Typst through the bundled orange-book format. The book
printed the table in 35 pages with every row present, a header on all 26 table pages, no row split
and no word overprinted, and like the kept-whole grid runs it ran 6 long rows past the page foot
and lost their ends (49 words below its 2.5 cm bottom margin): row 199278 stops at "Roughly 150m
down-" on page 33, and row 125179 at "Abundant large woody" on page 24. The page images (5, 7, 10 and 33) show the header
repeated and a running header above the table.
Three things about the format decide what chef supplies:

- **A book with no author does not compile** (`expected content, found array`, orange-book 0.7.1,
  `lib.typ:584`): the format defaults the author to an empty array. The test book carries one, as
  the reports do.
- **It prints on A4 with 3 cm side margins and 10 pt type, whatever the document sets.** Quarto's
  template sets the page from `papersize` and `margin`, then orange-book's `book()` sets it again
  from its own defaults, which the template does not pass on. The text block is 17 pt narrower than letter's. The
  book's 7 words past the margin, 11–34 pt past, are unbreakable: "Weyrhauser", "forspawn-",
  "salmonids." and "(40-120mm", which also cross it in the letter grid, and two crossing ids in
  parentheses and a second "salmonids", which cross only the narrower A4 block. A letter book needs
  a template of chef's own.
- **Its list of tables is empty for Quarto's tables.** With `lot: true` and no stand-in, orange-book
  prints a "List of Tables" page with nothing on it: its list collects figures of kind `table`, and
  Quarto's tables are figures of kind `quarto-float-tbl`. The stand-in, a raw Typst
  `#outline(target: figure.where(kind: "quarto-float-tbl"))`, lists the table with its number and
  page. So `lot: true` does reach the book format (its kept Typst source passes
  `list-of-table-title`); the list is empty because of what it collects. For a single Typst
  document Quarto ignores `lot:` before 1.11, which adds it; 1.11 was not tested.

### HTML tables and juice

For Typst, Quarto passes each raw HTML table through juice, a step that copies the table's CSS
into its cells, before parsing it. It fails one way on our machines and another way when it runs:

- **Under RStudio's bundled Quarto juice never runs.** Deno finds RStudio's own `package.json` above
  Quarto's script and tries to write `deno.lock` into the root-owned app: "Failed writing lockfile
  ... Operation not permitted". Quarto logs it and prints the table without its CSS, and the render
  reports success. Every gt and `kable_html` run in the grid logged it, and so did the four 1.8.25
  runs that timed out, so the 1.8.25 gt runs printed without their CSS too and the comparison is
  like for like. `kable_html` carries no CSS, so it prints the same; gt loses its styling.
- **When juice runs, it can cut a long table.** With `DENO_NO_PACKAGE_JSON=1` juice runs, but its
  output can come back short of its input, and Quarto then cannot parse the table and prints an
  empty figure with a warning. The grid's 9-column `kable_html` table vanished this way
  (`q_kable_html_c9_brk_keep_juice`: one page, all 120 rows missing), as did the book's in a first
  render. Run alone with its output written to a file (`probe_juice_cut.R`), juice returned the
  book's table 1,159 bytes short, the gap ending at byte 65,536, and cut a one-column table only
  where a 5,000-character cell crosses that byte; a 2,000-character cell there, the same cell
  ending before it, and 87 KB of short rows came through whole. Read through a pipe instead, every
  one of those lost about 40,000 bytes, so where juice's output is lost depends on how it is read,
  and the cause is not pinned down. gt kept its table but printed
  worse with its CSS than without: one row missing at 9 columns, and 10 words past the margin and
  10 overprinted against 4 and none; 316–362 words past the margin in the unbreakable runs against
  38.

The grid ran as our machines do, with juice failing; the `_juice` rows are the runs with it on.

**What chef would supply to print through Typst:**

- the breakable-figure rule;
- rows kept whole, with a row taller than a page split before it prints, as `chf_kable()` does on
  pagedown (#13);
- a list of tables of its own (the stand-in outline), until a Quarto with `lot:` for Typst is
  tested;
- a page template that keeps the reports on letter;
- a table path other than kableExtra: `kable_html`, since gt with its CSS printed worse than
  without it;
- widths, if it uses the pipe table.

So chef builds the pagedown renderer first, and Typst second, with the juice defects (#36) settled
before a Typst report ships.

## Fitting from the browser's layout (#47)

chef decides at knit time, in R, which tables are too wide and which rows too tall, from an
estimate (`chf_kable_width()`, `chf_kable_height()`): Helvetica's widths, pagedown's 1.3 line
height, the browser's cell padding, and a text block of 589 × 829 px unless the report sets
`chef.width_paged` and `chef.height_paged`. #47 asked whether a paged.js handler could measure the
same things in the browser before paged.js cuts the document into pages, whether a warning from
it can reach R, and where the browser and the estimate part.

### What was rendered

`probe_browser_fit.R` knits the tests' book (bookdown, `pagedown::html_paged`, a 10 pt body,
30 mm margins, chef from the source tree) with eight `chf_kable()` tables: rows 1–20 of the test
table, at 9 and 12 px, with 13 columns and with 9, and with row 5's comment as it is or replaced by
the longest comment twice. These are cases of `probe_row_height.R`. It appends a handler,
`probe_browser_fit.js`, to the book's copy of `chf_kable.js`, the place an implementation would
run from. In paged.js's `beforeParsed` hook, the handler reads the `@page` content box from the
variables paged.js writes for the page. It then clones each table into a hidden box in the
document's body and lays the clone out three ways: whole, in a 1 px box (its min-content width);
the header with each row alone, in a 1 px box; and the header with each row alone, at the text
block's width (the row's height). After layout it reads each row back from the pages. The book was
measured under five typographies, read back through chromote with page scripts on: `default`
(Helvetica, pagedown's line height, letter), `georgia`, `lh16` (`line-height: 1.6`), `a4` (with
chef's options set to A4's text block, as `?chf_kable` tells such a report to do) and `all3`
(Georgia, 1.6 and A4). Seven warning modes were each printed with `pagedown::chrome_print()`.
Runs 2026-11-20 UTC: the typographies 22:51–22:53, the `all3` isolation (`hang`) 23:08–23:10, the
warning modes 23:10–23:12. Results are in
`results_browser_fit.csv`, `results_browser_fit_warn.csv` and `results_browser_fit_hang.csv`;
the PDFs that answer a question are in `out/browser_fit/`.

### Can a beforeParsed handler measure a table before chunking?

**Yes, and it reads what #13 measured.** Laid out offscreen in `beforeParsed`, every row of the 160
under the default typography matched `probe_row_height.R`'s heights and header heights to 0 px.
That probe measured with page scripts off, in an unpaginated page. The clones carried the
document's stylesheets as paged.js had rewritten them: the cells reported the book's font
(`Georgia, Arial, sans-serif` under `georgia`) and its line height (14.4 px at 9 px under `lh16`).
The `@page` content box read 589.25 × 829.25 px on letter and 566.94 × 895.77 px on A4. The page
content area paged.js then laid out was 589.22 × 829.22 and 566.92 × 895.73, the same to 0.04 px.
Measuring eight tables of 20 rows took 41–44 ms.

**A row measured alone is not the row as printed.** On a printed page a table at the text block's
width shares its column widths with every other row on that page, while the measure lays the
header out with one row. On the rows paged.js did not split, the printed height matched the
measured one at the median, but 28 to 43 of 157 per typography printed more than 1 px taller, by
up to +78.0 px (default), +93.6 (georgia), +153.5 (lh16) and +62.4 (a4), about 8 lines at most.
In each typography the largest gap was on a page that also held part of a row paged.js split
across pages, which it lays out in overflow columns (the reason the width read-back skips such
pages), so the extremes may owe something to that. Others printed shorter, by down to −14.4 px.
Table 7's row 5, a row near the limit, printed one line taller than measured under default,
georgia and A4 (574.69 → 586.38 px under default). paged.js 0.1.43 checks a page for overflow only
after adding a budget of 1,500 characters, and from then on after every node until it finds a
break (the chunker keeps a running average per page, but hands it to the layout in a form the
layout does not read; `probe_page_layout.R` logs 1,500 on every page), so a row
is normally laid out beside the rows that follow it on its page. A handler that marks rows from the
measure alone therefore still needs a margin, or has to measure each row with the rows that share
its page. No printed rows exist for `all3`, whose layout never finished.

**A class set in `beforeParsed` takes effect:**
`chf-kable-split` added there to row 10 of the first table moved that row to the next page (row 9
on page 3, row 10 on page 4; both on page 3 in the control), and the PDF printed everything after
it.

### Can a warning from the handler reach R?

**Yes, as an exception the page does not catch, raised outside paged.js's own call.** pagedown 0.25's
`print_page()` (the same as 0.23's, read on 2026-11-20) turns `Runtime.exceptionThrown` into an R
warning and handles no console event:

| mode | R warnings naming a table | print |
|---|---|---|
| none (control) | 0 | ok, 23 pages, 8 captions |
| `console.warn()` in `beforeParsed` | 0 | ok, as the control |
| `throw` in `beforeParsed` | 1 | **hung**: timeout at 60 s, no PDF |
| `throw` from a `setTimeout(0)` set in `beforeParsed` | 8 of 8 | ok, as the control |
| the same, set in `afterRendered` | 8 of 8 | ok, as the control |
| an unhandled promise rejection in `beforeParsed` | 8 of 8 | ok, as the control |

A throw inside the hook reaches R but stops paged.js: pagedown's `PagedConfig.after` never runs,
and `chrome_print()` waits until its timeout. A throw deferred out of the hook, or a promise
rejected and left unhandled, arrives once per table, and the PDF is the same as the control's.
The warning reads `A runtime exception has occured while executing JavaScript` / `Runtime
exception message:` / `Error: <the handler's message>`, then a stack line when the throw comes
from inside a call. The handler's message can name the table by its caption, and bookdown's
number is part of the caption by then (`Table 1.1: …`). kableExtra's `kePrint.js` raises one
warning through the same channel in every print (`$ is not defined`, once per print in each of the
seven runs; the tests' render helper muffles it), so a report sees that one beside chef's.

**The warning comes from `chrome_print()`, not from the knit.** It is raised in the R session that
prints, after knitr has finished, so it cannot appear in the document as chef's knit-time warnings
do. A report that renders and prints in one call (`knit: pagedown::chrome_print`) sees it in that
call's output; one that prints in a separate step sees it there. So nothing in pagedown has to
change for a warning to reach R. What changes is where it shows: in the build's output, not in
the document.

### Do the browser and the estimate agree?

Browser minus estimate. The width is the header with the widest row, which is what chef warns on;
"whole table" is the table's min-content width:

| typography | width (header + widest row) | whole table | row height | header height |
|---|---|---|---|---|
| default | −0.1 to +1.3 px | −1.0 to −0.6 px | 157 of 160 rows within 1 px; −12.3 px (2.1 %) on a 575 px row, and −24.9 and +30.5 px on the two rows over 1,400 px (2 %) | +0.9 to +1.0 px |
| georgia | +18.4 to +42.7 px (4.8–6.0 %) | +17.5 to +40.3 px | 124 within 1 px; the other 36 taller, up to +594.5 px (42 %) on the long comment | up to +16.6 px |
| lh16 | as default | as default | none within 1 px; +22 % on a typical row (median +10.8 px), up to +436.6 px | +6.4 to +58.4 px |
| a4 | as default | as default | 159 within 1 px; −25.4 px on one 1,800 px row | as default |
| all3 | as georgia | as georgia | none within 1 px; +22 % typical, up to +1,057.6 px (52 %) on the long comment, and up to 101 % on a short row (+49.1 px) | up to +116.0 px |

The caption beside the first row was 20.8 px in the browser and in the estimate. Under a 1.6 line
height the browser read 25.6 px and the estimate stayed at 20.8.

**At chef's default typography the estimate holds**, on letter and on A4 once chef's options name
the page. In every case it agreed with the browser on which tables are too wide and which rows too
tall. **A font other than Helvetica moves the widths, and a taller line height moves the heights,**
and the estimate cannot see either. The estimate under-reads in every case here, so the errors are
misses, never false warnings:

- **A row too tall, unmarked, hung the layout.** Under `all3`, table 7's row 5 (9 px, 9 columns,
  the long comment twice) needs 905 px with its header against an 896 px text block. The estimate
  read 679 px, below the 861 px at which chef splits, so the row was kept whole. paged.js had not
  finished the layout after 120 s. Table 7 alone hung; the other seven tables together, and table 5
  alone, laid out. This is #13's hang, reached through typography the estimate does not read, and
  #45's case.
- **A table too wide, not marked.** Under `all3`, table 5 (9 px, 13 columns) needs 579 px for its
  header and widest row, against a 567 px text block. The estimate read 547 px, so chef let no word
  break. It laid out without hanging. No printed width was recorded for it: the `all3` run's layout did
  not finish, and the isolation run records only whether the layout finished. Whether it ran past
  the margin was not read.
- Under `georgia` and `lh16` alone, no table or row crossed a limit the estimate placed on the
  other side, but the margins shrank: under `georgia`, table 5 needs 579 of 589 px.

The rows chef split, row 5 of tables 5, 6 and 8 under every typography, were all too tall in the
browser too. Every one printed split across pages wherever the layout finished.

### The handler chef ships, and where it stops

The run record, wrong turns included, is `planning/archive/2026-11-issue-55-browser-fit/README.md`.

**The re-run after #46.** chef now sets the cells' line height itself, so `lh16` prints the same
as `default`, row for row. Under `all3` (in effect Georgia on A4) the layout finishes, but table 5
is still too wide in the browser (579 px against 567), where the estimate reads 547 px. Two new
typographies:
- `bs`, kableExtra's Bootstrap table stylesheet (#51). It **hangs**: 5 px of cell padding makes
  tables 1 and 5 too wide (605 and 624 px against 589), and the estimate (528 and 547 px) did not
  wrap them.
- `cellrule`, a report rule on the cells above chef's at a 1.6 line height. It lays out, but the
  estimate cannot read it.

The one row within ten lines of the page that chef did not split printed exactly as measured
alone, as in #47's run.

**What chef does now.** `chf_kable.js` adds a `beforeParsed` handler. paged.js awaits it before it
reads the content.
- It loads the document's fonts first: paged.js loads them only after this hook, so a web font,
  pagedown's own Old Standard TT among them, would otherwise be measured in its fallback.
- It reads the text block as the smallest of the first, left, right and named pages, less margins,
  padding and border.
- It lays copies of each table out inside copies of the table's ancestors.
- It adds what chf_kable()'s estimate missed. A table too wide gets `chf-kable-wrap`, and a 2.5 em
  floor under each cell, narrowed by bisection as `chf_kable_floor()` narrows it. R's floors, where
  they still do not fit, are narrowed the same way. A row within three lines of the page gets
  `chf-kable-split`.
- It never removes an R mark.
- It warns once per table changed, by a throw from a `setTimeout`, which `chrome_print()` raises
  in R.
- It took 55 ms for the 120-row table, and 96 ms when the table's width had to be bisected.

chef's stylesheet also sets the 1 px cell padding and the zero caption padding the estimate
assumes, above Bootstrap's rules, which ends the `bs` hang without the handler.

**A row and its page-mates** (`probe_late_word.R`, `probe_page_layout.R`, #66). Row 5 sits 3.9 or
7.9 lines under the threshold alone. A 50-letter word in row 6's narrow stream-name column narrows
row 5's column on the page they share, and both prints timed out at 120 s; without the word row 5
grew by one line and both printed. The timeout is a loop in paged.js, not a hang in Chrome: the
layout made hundreds of pages in 30 s. Read from the breaks paged.js made:
- row 5 starts a page, resumed from the one before, and fits (691.6 px of 829.2);
- row 6 is appended, row 5 no longer fits below the repeated header, and, kept whole, it leaves the
  page with its `tbody`;
- paged.js breaks at the source `tbody`, whose start is the table's first row, not row 5;
- the next page lays out rows 1 to 5 again and breaks at row 5, and so on.

The two breaks alternate, so paged.js's stop for a break that repeats never fires. On a table
that is the first thing on its page, that page is left with a caption and header pagedown hides,
the next page meets the same overflow, its break is the one it began at, and paged.js ends the
layout: the PDF stops at that table.

paged.js hands the overflow to its `onOverflow` handlers before it breaks. `chf_kable.js` acts
there only where paged.js's own break is known to fail: the overflow takes every body row of the
table on the page, and nothing at all stands before the table on that page. That is a table
resumed from an earlier page (the loop) and a table that is the first thing on its page (the
PDF's end). It does not ask why the first row is off the page. It asks what would print: with the
rows after the first hidden, does the first lie in the page's column, by paged.js's own test? If
so the overflow starts after that row. It keeps the page, whole, and the rows after it start the
next; nothing is marked and nothing warns. A table lower on its page moves whole first, crowded
row or not, and meets this step at the top of the next page.

Reading the reason from the row's box was tried and was wrong twice (code-check rounds 2 and
3). "Does not fit beside the others, fits with them hidden" also holds for a table a report keeps
whole, which was cut after its first row. A third measure, the row's height beside the others
against where it stands alone, refused a row that overshot its page by under half a pixel (the
loop came back, at a foot margin of 27.26 mm), and still cut a kept-whole table whose first row
grows beside the others. Acting only where the default fails needs none of them. In a table with
no header row nothing stands above a resumed row, so Chrome breaks it in place and it prints
across two pages; the step is not reached. "Nothing stands before the table" is read from the
page's own nodes, not from the #34 step's scan for text: run wherever that step declines, this one
cut a table a report keeps whole behind a box that holds no text (code-check round 4). And one
case prints badly rather than not at all: a report that keeps a `tbody` whole on a table longer
than a page gets one row to a page until the rest fits (120 rows on 123 pages, measured in round
4), where the handler before this work ended the PDF at the table with 103 rows lost. A measure
made before layout
was declined twice: each row inside the whole table also marks row 119 of the plain 120-row table,
which prints whole. The three-line margin stays, in R and in the browser's measure.

## Type scale (#46)

**Chef prints a `chf_kable()` table in the paged PDF at 9 px (6.75 pt) under a 9 pt bold caption,
with its lines 1.3 times its type size.** A larger table size reads better, but the 13-column
assessment table stops fitting the page above about 9.75 px, and then its words break mid-word.
The caption had printed at 12 pt, as large as a level-1 heading, because kableExtra 1.4.0 writes
`<caption style="font-size: initial !important;">` whenever it is given a type size, and that
inline `!important` beats every stylesheet rule.

`probe_type_scale.R` printed the bundled test table (120 rows, all 13 columns and a 9-column cut)
in a book with a 10 pt Helvetica body and 11 and 12 pt headings, under four scales. It read the
printed sizes from `pdftotext -bbox` word boxes, whose height is the point size (9.997, 12.000 and
6.750 for words set at 10 pt, 16 px and 9 px in Chrome's PDF; `pdftools::pdf_data()` rounds the same
heights to whole numbers, though its `font_info = TRUE` size is exact). Pages side by side are in
`out/type_scale/`.

| scale | table text | caption | line height | 13 columns | 9 columns |
|---|---|---|---|---|---|
| today | 6.75 pt (9 px) | 12 pt | 1.3 | fits, 14 pages | fits, 8 pages |
| A | 7.5 pt (10 px) | 9 pt bold | 1.2 | wraps, 9 pages | fits, 8 pages |
| B | 8.25 pt (11 px) | 9 pt bold | 1.25 | wraps, 12 pages | fits, 13 pages |
| C | 9 pt (12 px) | 10 pt | 1.3 | wraps, 14 pages | fits, 16 pages, a row split |

Every scale printed at exactly the sizes it set. chef's width estimate puts the 13-column table's
header and widest row at 545 px at 9 px, 572 at 9.5, 586 at 9.75, 600 at 10, 654 at 11 and 709 at
12, against the 589 px text block; the 9-column cut needs 395 to 514 px. A wrapped table breaks
words on every page ("Structur/e", "crossi/ng id"). Under B, the last pages of the 13-column table,
which hold a few rows with long comments, printed every column but the comment one or two
characters wide: `overflow-wrap: anywhere` makes each column's narrowest width one character, and
paged.js lays out each page's rows on their own. The probe's split marks come from chef's estimate
at a 1.3 line height and a 16 px caption, so under A and B they read a little high.

*Revised 2026-11-21 (#50, #54):* a table marked too wide now gives every cell a `min-width` of
2.5 em (the floor narrows only where the floors do not fit the text block), so no column narrows to a
letter.
- **The pages.** At 11 px the 13-column table prints 17 pages, against 14 when any column could
  narrow to one character, and its long-comment pages show every column four to five characters
  wide. The header's printed widths on the last page are 17–22 pt, against 5–10 pt before.
- **The estimate.** In Chrome at 12 px (`probe_row_height.R`) every other column lays out 32–34 px
  wide and the comment's column takes the rest. The header no longer grows with a tall cell (112 px,
  where it was 206–299), and the estimate matches Chrome to about a pixel.
- **The other way, dropped.** Breaking only the columns that must narrow, with the rest kept whole,
  was built first. Their minimum widths took 576 of the 589 px, so the long comment's column was left
  near its floor, and the table printed 44 pages with 10 rows taller than a page. Two columns broken by
  hand, with the header and widest row still too wide, hung `chrome_print()`. The owner chose the
  floor on every column.

The owner chose today's table size with a 9 pt bold caption and a line height of 1.3 set by chef.
chef removes kableExtra's inline caption size in the paged PDF and sets the caption from a rule
with no specificity (`:where(.chf-kable-paged > caption)`, the whole selector inside `:where()`;
`:where(.chf-kable-paged) > caption` would keep the element's own specificity and win over a report
rule loaded before it), so a report's own rule on `caption` wins wherever it loads. It sets the cells' line height at a specificity of (0,2,3), above kableExtra's Bootstrap table
rule (`.table>tbody>tr>td`, (0,1,3), added when a book's `index.Rmd` lists `bookdown::gitbook`
first; its cell and caption padding the estimate still does not allow for, #51), so neither that
rule nor a report's line height on the body reaches the table, and the height estimate reads the same numbers (`chf_kable_type()`). A table passed `format = "pipe"` or `"markdown"` is rebuilt by kableExtra without chef's class: it keeps kableExtra's caption, which the estimate allows for, and the report's line height, which it cannot know.
paged.js 0.1.43 rewrites rules whose selectors hold `+` or `-of-type`, raising their specificity,
so chef's rules use neither.

**The web book keeps kableExtra's caption.** bookdown's gitbook theme sets no caption size, so
without kableExtra's 16 px the caption inherits the table's own 11 px, below the 16 px body
(`results_type_scale_web.csv`).

## What the reports already do, which chef takes over

Reports switch between the web book and the PDF by hand. Each keeps a `gitbook_on` value: a
line in `index.Rmd` that a render script rewrites before the PDF build and restores after, or
a param. Every output-dependent choice then reads it. A grep of the organisation's local report
checkouts on 2026-11-12 (text matches, so the counts are approximate) found:

- about 250 `fpr_kable()` calls that set `scroll` by hand. About 190 turn it off (`scroll = F`
  or `FALSE`), and 56 pass `scroll = gitbook_on`.
- chunk headers that switch content per output: `eval = gitbook_on` and
  `eval = identical(gitbook_on, FALSE)` on photo, map and table chunks (over 200 headers),
  `results = "asis"` with `my_tab_caption()` for DT tables, and `eval = params$...` toggles.
- `font_set` assigned per output (9 for the PDF, 11 for the web) and passed as `font =`.

A function can tell the two outputs apart itself, which makes the switch unnecessary.
`knitr::pandoc_to()` reads `html` for both, but under `pagedown::html_paged` knitr's pandoc
arguments carry pagedown's own Lua filters, and under `bookdown::gitbook` they do not.
`probe_output.R` renders one chapter both ways through `bookdown::render_book`, as the reports
do, and reads `TRUE` and `FALSE`. This leans on how pagedown passes its filters, not on a
documented API, so chef tests it on every pagedown release it supports.

*Revised 2026-11-13 (#6):* there is a documented way after all. pagedown 0.21 and later sets
the `is.paged.js` knit option for every paged.js format, and its NEWS names
`isTRUE(knitr::opts_knit$get("is.paged.js"))` as the way to detect it. The Lua filters are
added by `html_paged()` but not by `html_resume()`, so they are the weaker signal.
`chf_output()` reads the option, and its tests render a book both ways through
`bookdown::render_book`, as `probe_output.R` does.

## The function names this leads to

This is a proposal for the user to settle; each function gets its own issue once its name is
agreed. chef keeps the reports' split, a static table for print and an interactive one for
the web, and puts both behind one entry point later. It keeps `fpr_kable()`'s argument names, so
the calls already in the reports keep working through the forwarder unchanged, and makes the
choices those calls now make by hand into defaults.

| proposed | replaces | engine | outputs |
|---|---|---|---|
| `chf_output()`: `"paged"`, `"web"` or `"shiny"` | the `gitbook_on` switch and the script that rewrites it | none | all |
| `chf_kable(dat, caption_text = "", font = chf_font(), footnote_text = NULL, scroll = NULL, scroll_box_height = "500px", col_width_min = NULL, width_min = "1.0in", ...)` | `fpr::fpr_kable()` | kableExtra | paged PDF, web book |
| `chf_dt(dat, cols_freeze_left = 3, page_length = 10, col_align = "dt-center", font_size = "11px", ...)` | `my_dt_table()` (staticimports) | DT | web book, Shiny |
| `chf_caption(caption_text, tip_flag = TRUE, tip_text = ..., label = knitr::opts_current$get("label"))`; `chf_dt(..., caption_text = NULL)` writes it from the table's own chunk (#9) | `my_tab_caption()` (staticimports) | raw HTML caption | web book |

What each one settles:

- **`chf_output()`** reads the output from the knit: `"paged"` when pagedown's `is.paged.js` knit
  option is set (revised from pagedown's filters, #6), `"shiny"` when `shiny::isRunning()`, and otherwise `"web"`. Chunk
  headers use it in place of the switch: `eval = chef::chf_output() == "paged"` for
  `eval = identical(gitbook_on, FALSE)`, and `eval = chef::chf_output() != "paged"` for
  `eval = gitbook_on`. With it, the render scripts no longer rewrite `index.Rmd`.
- **`chf_kable()`**
  - Arguments: `fpr_kable()`'s, by name and order, so `scroll = gitbook_on`, `scroll = F`,
    `scroll_box_height`, `col_width_min` and `width_min` in existing calls mean what they do now.
  - Caption and label: from `caption_text` and the chunk label, the way bookdown numbers them now.
  - Scroll box: `scroll = NULL`, the new default, means on in the web book and never in paged
    output. An explicit `scroll = TRUE` in paged output is the one case that has to differ
    from today, because there it silently drops rows (above). Whether chef ignores it with a
    message or obeys it is a decision for the user.
  - Page CSS: it carries the print rule that keeps rows whole, which in kableExtra stopped rows
    losing cells at a page break. paged.js still dropped a whole row under that rule in
    flextable, so the function's tests count rows in the rendered PDF.
  - Type size: `chf_font()` returns the report's size for the output it is rendering
    (`getOption("chef.font_paged")` or `getOption("chef.font_web")`, set once in the report's
    setup chunk), in place of the global `font_set` (fpr#129). kableExtra reads it as pixels.
  - Width: it should warn when a table is likely too wide for the page. No measure of "likely"
    was tested here, so that check gets its own issue. `overflow-wrap: anywhere` is the
    candidate fallback that keeps such a table from hanging the build, at the cost of words
    broken mid-letter.

    *Revised 2026-11-16 (#10):* measured in Chrome and settled.
    - **Chrome's narrowest width** (`probe_table_width.R`: each table rendered by
      `pagedown::html_paged` as `run_engines.R` does, opened in headless Chrome 157 with page
      scripts off, moved into a zero-width box). The tables that hung are 742–752 px at their
      narrowest, those that printed 547–577 px. A column is as wide as its widest run Chrome
      cannot break plus the browser's 1 px cell padding each side, with 2 px border-spacing
      between and around the columns. Three things set the runs: header cells are bold;
      Chrome's line breaking (below); and pandoc, which reads the text of every cell in the
      kable's raw HTML as Markdown. Its `smart` extension writes a non-breaking space after an
      abbreviation in its list (`Ltd.`, `e.g.`) where no letter or digit precedes it and spaces
      follow, so `Ltd. Electrofishing` and `(e.g. Ford)` are one run each, and turns `--`,
      `---` and `...` into dashes and an ellipsis. And a cell that starts with a list marker
      (`-`, `+`, `*`, `1.`, `2019.`, `a)`, `(1)`) becomes a list, which Chrome indents by 40 px:
      `- - -` is three lists, 120 px.

      *Revised 2026-11-17 (#26):* `chf_kable()` no longer lets a cell become a list, so the
      estimate has no 40 px term. `probe_markdown_cells.R` (`results_markdown_cells.csv`,
      pandoc 3.9.0.2 through `pagedown::html_paged`, each case in a document of its own with a
      paragraph after the table) knit 51 candidate cells. Raw, 32 became a list and lost their
      marker, among them `-`, `* * *`, `1.`, `2019.`, `iv.`, `(a)`, `#.`, `(@)`, `B.  Russell` and
      the letters that are also pandoc abbreviations (`c. 1950`, `n. 3`), though `p. 12` stays
      text; `| a` and `|` became a line block **and lost the cell's `</td>`**, so their row kept
      one cell of two; `[1]: Smith 2019` became a link reference and its text vanished; and
      `[^1]: note` became a footnote definition that took the rest of the table and the
      paragraph after it into the cell. The 14 controls stayed text (`B. Russell`, `-5`,
      `1.5 m`, `# of fish`, `***`, `a | b`, `Smith [1]: x`, `::: note`). Through
      `chf_pandoc_escape()`, which wrapped every one of the 37 candidates' text and spaces in a
      bare `<span>`, all 37 printed as text with the row whole
      and the paragraph in place, and Markdown inside still applied (`- *a* b` keeps its
      italics, `1. x -- y` its en dash, `p. 12` its non-breaking space). A span around the
      marker alone does not work for `*`: `<span>*</span> * *` makes pandoc write
      `<span><em></span> </em> *`. A spot check through pandoc 3.6.3 (RStudio's) matched. The
      span survives `kableExtra::row_spec()` and `column_spec()`, which re-parse the table and
      would turn an entity such as `&#46;` back into a live marker. The span holds the cell's
      spaces too, so it is the cell's only child: `column_spec(link = )` empties the cell's first
      text node and adds a link holding the text, and with a space before the span that node was
      the space, so the text printed twice; now it empties the span and prints once.
      `header_separate()` splits a header cell's markup as a string, so on a wrapped header it
      cuts the span tag (`1. Site` became six header rows, two printing `span`); that is a
      documented limit, since leaving header cells unwrapped would print them as lists. A `>` cannot start a blockquote, because kableExtra writes
      it back as `&gt;`. A pipe or markdown kable becomes HTML in `kable_styling()`, so the
      escape runs after it. The cases share no document because a footnote definition takes
      everything after it, and a link reference defined in one cell makes a `[1]` in another a
      link.
    - **Where Chrome breaks** (`probe_breaks.R`, `results_breaks.csv`: every printable ASCII
      punctuation mark and 16 common non-ASCII ones, each between letters, between digits, mixed,
      and beside a space, 288 strings). Chrome breaks at every space, even before a `)` or `,`
      or after a `(`, where Unicode's rules would not. Inside a word it breaks as ICU's line
      breaker does, but four ways: not after `/`, `+`, `!`, `|` or `}` (`culvert/bridge`, `C++`);
      not after an en dash that starts the word; after a hyphen between letters or digits
      (`Chuchinka-` / `Colbourne`, `2019-` / `07-` / `09`); and after a hyphen that starts a word
      before a letter (`-` / `efgh`, but `-5` whole). A soft hyphen ends a run and prints as a
      hyphen.
    - **chef's estimate** (`chf_kable_width()`) reads the kable's HTML, joins pandoc's 80
      abbreviations, splits each cell at spaces and then with ICU's line breaker (stringi),
      corrected the four ways above, and measures with the Helvetica metrics R's PDF device
      carries. Its runs match Chrome's in all 288 strings of `results_breaks.csv`, to within
      0.5 px (kerning across a curly apostrophe moves 0.3 px). Its widths are 0.5–1.0 px over
      Chrome in all 18 rows of `results_table_width.csv`. Two things in R's device had to be
      worked around: it rounds a size to a whole point, through `ps` or `cex` alike, so words are
      measured at 12 pt and scaled; and its Latin-1 encoding gives `-` the minus sign's width
      (0.584 em, not the hyphen's 0.333), so a hyphen is measured as the soft hyphen's glyph.
    - **What has to fit.** Three tables just over the text width, printed through `run_engines.R`
      (`ncol=10` at 12 px, `font=11 ncol=11`, `font=10 ncol=12`, 587–600 px in Chrome), all printed
      in 4–5 s, every word inside the margins: each page holds only some rows. `probe_wide_row.R`
      gave one row of a 9-column, 12 px table an unbreakable word, so the header with that row
      needs 598 or 658 px. It printed, rows whole or not, with 5–12 words past the margin. So:

      | the table | needs (header + widest row) | outcome |
      |---|---|---|
      | 13 columns, 12 px (header alone 656 px) | 707–709 px | hangs |
      | one row too wide, header fits | 598–658 px | prints past the margin |
      | every table that printed cleanly (14 runs) | 512–560 px | prints |

    - **The check.** In paged output `chf_kable()` warns when the header and the widest row need
      more than the text block (589 px, or `options(chef.width_paged = )`), naming the table, and
      adds `chf-kable-wrap` to the table, whose rule is `overflow-wrap: anywhere`. The owner chose
      warning and wrapping over warning alone (2026-11-15), so the PDF builds and the broken words
      show. #1's table at 12 px now prints. The nearest table that printed cleanly is 29 px under
      the limit.

  *Revised 2026-11-13 (#7):* what `chf_kable()` ships, where it differs from the list above.
  - **Caption and label.** The table is written as HTML with knitr's chunk label.
    `fpr_kable()`'s `label = NA` never numbered anything. With no `format`, `kable()` in a knit
    writes a pipe table, and `kable_styling()` rebuilds it with the chunk label. That rebuild
    also drops `table.attr`.
  - **The rule is scoped.** It reads `.chf-kable tr { break-inside: avoid; }`, not a bare `tr`,
    and it reaches the page as a stylesheet registered with the knit. Through
    `bookdown::render_book` and `pagedown::html_paged`, the 120-row table printed with 0 ids
    missing and 0 rows split. Without the stylesheet the same render printed every id and split
    9 rows, so the test counts split rows as well as ids.
  - **Scroll box.** An explicit `scroll = TRUE` in paged output is ignored, with a message. The
    owner decided this.

  *Revised 2026-11-15 (#18):* the type size, read from kableExtra 1.4.0's source and probed.
  - kableExtra writes a numeric `font_size` with `paste0()`: `"<n>px"` in HTML, and
    `\fontsize{<n>}{<n + 2>}` in LaTeX, where it adds to the number. `paste0()` follows the
    session's `OutDec` and `scipen`, not `digits`, so under `OutDec = ","` 10.5 reached the CSS
    as `10,5px`, which a browser drops.
  - Which of the two it writes is decided inside `kable_styling()`: a pipe or markdown kable is
    re-parsed and rebuilt with `kbl()`, which picks LaTeX in a LaTeX knit. So a fix that
    formats the size before the call has to guess the renderer. Two did, and both broke a case.
    `chf_kable()` instead passes the number unchanged and sets `OutDec = "."` and `scipen = 0`
    only while `kable_styling()` runs. No cell is re-formatted in that window: `kable()` wrote
    them before it.
  - *Revised 2026-11-15 (#22):* `scipen` is pinned too. Under `scipen = -5` kableExtra wrote
    `\fontsize{1.05e+01}{1.25e+01}` in LaTeX, which LaTeX cannot read, and `1.05e+01px` in HTML.
- **`chf_dt()`** keeps `my_dt_table()`'s arguments (less `style_input`, which its body never
  reads), filter, Buttons (Excel and CSV) and frozen columns.

  *Revised 2026-11-13 (#8):* `font_size` defaults to `chf_font()`, not `"11px"`, so one option
  sets the web type size for both tables; a number reads as pixels. The owner decided this at the
  gate. Otherwise the widget is `identical()` to `my_dt_table()`'s on the calls the reports make,
  in a session whose `OutDec` is `"."`.

  *Revised 2026-11-15 (#19):* the filter sliders under a comma `OutDec`, measured with
  `table-engine/probe_dt_outdec.R` (DT 0.34.0, Chrome 157 through chromote 0.5.1;
  `results_dt_outdec.csv`).
  - DT writes each numeric column's slider bounds into the filter row's HTML through htmltools,
    which formats them with `as.character()`, and that follows `OutDec`. Under `OutDec = ","` a
    fractional column's bounds read `1,25`, `datatables.js` reads them with unary `+` as `NaN`,
    and noUiSlider throws `'range' value isn't numeric`. The throw stops the filter row, so **no**
    column gets its slider, whole-number and Date columns included; the rows still show. With a
    negative `scipen` the whole-number and Date bounds take the comma too (`1,5e+05`). DT's
    `main` (0.34.1.9000) writes them the same way.
  - `scipen` alone breaks nothing: the browser reads `1.25e+00`. So `chf_dt()` sets
    `OutDec = "."`, and only that, while `DT::datatable()` runs. The data, the options and every
    argument in `...` are evaluated before it, in the caller's settings, and the cells are written
    at print time, outside it. Of a plain widget, the comma changes only `filterHTML`, so the pin
    changes the bounds, plus a number in `colnames`, `caption` or a `container`, which DT itself
    formats and which is now written with a point. Probe: unfixed, 3 / 0 / 0 sliders for `.` / `,` /
    `,` with `scipen = -5`; pinned, 3 / 3 / 3, nothing thrown.
  - The pin goes when DT writes the bounds itself. Reported upstream as `rstudio/DT#1184`
    (2026-11-15), with the tested fix inline; the fix and a test are on our fork
    (`NewGraphEnvironment/DT`, branch `slider-bounds-outdec`).
- **`chf_caption()`** keeps `my_tab_caption()`'s arguments and writes the `(#tab:label)`
  caption that bookdown needs to number a widget. It takes the label as an argument and
  defaults to the current chunk's label.

  *Revised 2026-11-14 (#9):* measured with `table-engine/probe_caption.R` (bookdown 0.47,
  DT 0.34.0, htmlwidgets 1.6.4) in a gitbook:
  - bookdown numbers a table caption only on an HTML line starting `<caption` (or the line
    after one). A tag printed in its own chunk, raw HTML `cat()` under `results = "asis"`, and
    a tag put in front of the widget with `htmlwidgets::prependContent()` were all numbered,
    with references before and after resolved.
  - DT's own `caption =` is not numbered: the label stays literal in the widget's JSON while
    references to it still get the number.
  - A label with `_` numbers nothing and leaves `@ref()` literal. References resolve by
    `[-:[:alnum:]]`, so a label with `/` or a non-ASCII letter gets a number no reference
    reaches; chef accepts ASCII letters, digits and `-` only.
  - Quarto does not read `(#tab:)`; it numbers a chunk with `#| label: tbl-` and `#| tbl-cap:`.
    A Quarto knit sets knitr's `quarto.version` option, which `chf_caption()` reads to stop.
  - A Shiny render drops prepended content, and outside bookdown nothing numbers `(#tab:)`
    (knitr writes a label only when bookdown sets `bookdown.internal.label`), so in a plain
    R Markdown knit, a Shiny app or at the console `chf_dt()` uses DT's caption, unnumbered.
    In a Quarto knit it stops, as `chf_caption()` does.

  So `chf_caption()` returns an HTML tag (no `results = "asis"`), and `chf_dt()` takes
  `caption_text`, after `...` because before it R would partially match `caption =` to it, and
  writes the numbered caption in front of the widget. The owner set backwards compatibility
  aside as a constraint: the reports keep their own copies, and the forwarder (#17) adapts.
- **Forwarders.**
  - fpr keeps `fpr_kable()`, which warns once and passes its arguments to `chef::chf_kable()`.
  - staticimports copies its functions into each report when the report calls
    `staticimports::import()`, so its copies become calls to `chf_dt()` and `chf_caption()`.
    The once-per-session warning lives in the copy.
- **Imports.** `knitr`, `kableExtra` and `DT` in `Imports`, plus `htmltools` for the page CSS
  and `htmlwidgets` for `chf_dt()`'s caption; `shiny` in `Suggests`, for `chf_output()`.
- **fpr issues.** The move closes fpr#96 and fpr#129. fpr#71 (the List of Tables) moves to chef
  as a known limit.

**The alternative** is one function, `chf_table(dat, caption_text, interactive = NULL)`, that
picks kableExtra in print and DT on the web through `chf_output()`. It is the "define once"
promise in a single call, but it bundles two argument sets that barely overlap (column
freezing means nothing in print). I recommend the three table functions and `chf_output()`
first, and `chf_table()` on top of them once they settle, so a report can move one helper at
a time.

## Limits

- One machine, one Chrome and one page size (letter, 30 mm margins). The hang threshold
  depends on the text width, so a narrower page fails sooner.
- Why kableExtra with a fixed layout plus `break-inside: avoid` hangs was not isolated. It hung
  with comments whole and cut to 300 characters. The same rule with `overflow-wrap: anywhere`
  and the browser's own layout printed, in kableExtra and in flextable, with the
  1,495-character comment.
- **A very tall row hung the print under the rule chef ships** (#13, `probe_tall_row.R`). The
  probe printed 20 rows the way `chf_kable()` does, with row 5's comment set to the 1,495-character
  comment repeated:

  | comment | without the rule | with the rule |
  |---|---|---|
  | 1,506 characters | ok, 3 pages, but row 5's id is missing | ok, row 5's id printed |
  | 3,002 characters | ok, 4 pages | timeout at 90 s |
  | 8,986 characters | ok, 7 pages | timeout at 90 s |

  The control, a short comment, printed both ways. So the rule is needed, and it hangs once a row
  is too tall to keep whole. That the threshold is the page's height is inferred: no run measured
  row height.

  *Revised 2026-11-17 (#13): measured, and chef now splits such a row.*
  - **Row heights** (`probe_row_height.R`, `results_row_height.csv`): each body row laid out alone
    with the header in a 589 px box, page scripts off, as paged.js lays a row out on a fresh page.
    A row is its lines times pagedown's line height (1.3 times the type size) plus 2 px of
    padding; the table is as wide as its content, up to the text width (pagedown loads nothing
    that stretches kableExtra's `full_width = TRUE`). The caption, beside the first row, is set
    in the browser's initial 16 px by kableExtra (`font-size: initial`), 20.8 px a line, and
    wraps within the table's width; chef's estimate reads it exactly for one line and high for
    a long caption on a narrow table, which Chrome widens to fit the caption. The pieces of a
    caption of several pieces sit in tables the browser lifts out empty, each as wide as its
    caption's longest word: a 78-character piece took 9 lines (Chrome 225 px for two pieces,
    chef 229 px). The 1,495-character row is 726 px at 9 px with 13
    columns and 891 px at 12 px with 9; twice that comment is 1,404 px.
  - **The threshold** (`probe_tall_row_threshold.R`, `results_tall_row_threshold.csv`): with rows
    kept whole, row + header of 811 px printed and 835 px hung, against a text block 829 px tall.
    As the table's first row, sharing the page with the caption, a too-tall row did not hang: it
    printed with its end cut off.
  - **What a split row prints**: given `break-inside: auto` alone, and with no rule at all, a
    1,900-character row broken partway down a page lost its first part (its id, the short cells
    and the start of its comment). Started on a fresh page (`break-before: page`) it printed
    whole across two pages, at every length tried. That is chef's `chf-kable-split` class. The
    first row is the exception: given a new page it left the caption and header behind on a page
    paged.js hides (pagedown's `hideEmptyTables()`), and the PDF printed no caption; broken in
    place, below the caption and header, it printed whole with the caption (code-check round 3,
    one print each). So the class's rule is `break-before: auto` on the first body row.
  - **chef's estimate** (`chf_kable_height()`): most rows within 1 px of Chrome's; near a page
    tall the worst was 12 px short (one line at 9 px), and very tall rows up to 3.5 % short. A row
    is split when row + header + 8 px (and, for the first row, the caption) is within three
    lines of the text block's height, since a
    row split that would have fit costs only a page break. A word wider than its column in a
    table marked too wide is filled a character at a time, and the header is laid out with each
    row: there a tall cell grew the header from 65 to 299 px.
- **A table starting low on a page lost its caption under the rule that keeps rows whole** (#34,
  `probe_caption_low.R`). The tests' book, rows 1-20 of the test table, row 1's comment cut to
  about 1,050 characters (too tall to fit low on a page, too short for chef to mark), 0 to 13
  paragraphs of prose before it. With chef's stylesheet alone the PDF printed no "Table 1.1:" at
  3 to 7 and 13 paragraphs; at 0 to 2 and 8 to 12 it printed (the windows depend on the prose
  and the fonts). Row 1 moved to the next page whole, and the part left behind held the caption
  and header with no row: pagedown 0.24's `hideEmptyTables()` (`hooks.js`, the same on its `main`
  on 2026-11-18) hides such a part, caption included, and `repeatTHead()` repeats only the header.
  Candidates, each printed at 0, 3, 5, 7, 10 and 13 paragraphs:

  | candidate | caption | other effect |
  |---|---|---|
  | `break-before: avoid` on row 1 (alone, or with `thead { break-after: avoid }`) | lost at 3, 5, 7, 13 | none: paged.js takes break-before/after out of the CSS, steps back one node to the thead, and pagedown moves a break in a thead past it again |
  | `break-inside: auto` on row 1 | kept | row 1 split at 3, 5, 7; its id lost at 13 |
  | `.chf-kable { break-inside: avoid }` | kept | tables that fit start a page later (at 0 and 10, and a short-row table), leaving a gap |
  | a paged.js handler that moves the table whole (chef's `inst/chf_kable/chf_kable.js`) | kept, once, on row 1's page | page count unchanged |
  | pagedown's `hooks.js` moving the table instead of hiding it | as the handler | as the handler |

  chef ships the handler. It acts while paged.js finds where a page overflows (its `onOverflow`
  hook): when the overflow would take every body row of a chef table off the page, it starts the
  overflow before the table instead, so paged.js cuts the whole table from the page before any
  other handler reads it. A first version moved the table afterwards, in `afterPageLayout`, after
  paged.js's own handlers had read the page: a heading that moved with the table then kept its old
  page in the table of contents and the running heads (code-check round 3, measured), and a
  section opened by the moved heading left an empty copy of itself, holding the id bookdown gives
  the section, on the old page, where the contents resolved it. So the handler moves a heading
  right before the table (paged.js records the heading's `break-after: avoid` on the heading as
  `data-break-after`, not on the table, which it marks undisplayed), the section it opens, and the
  caption-only tables a caption of several pieces leaves in front; a section's heading moves with
  a subsection opening straight below it (code-check round 4 found the outer heading left alone
  when the two steps ran once each). It moves only when something prints before what moves, and
  never a part resumed from an earlier page. The first of these is load-bearing: without it the
  next page would start where this one did, and paged.js then ends the whole layout, silently
  dropping everything after the table (round 4: a table straight after its chapter heading, row 1
  about 690 px, printed 9 pages with the check and 3 without, nothing after the table). Re-run on #13's cases, the handler printed the same pages, ids and
  splits as the stylesheet alone for a tall row 1 and a tall row 5, and kept the caption the
  stylesheet lost with a footnote, with a caption of two pieces, with a heading before the table
  and in the 120-row table (no row printed twice). A row 1 too tall for any page that chef's estimate does
  not mark (here the text block set far too tall) lost the caption, and the report printed nothing
  after that row with or without the handler; since #48 the browser's measure marks it, and it
  breaks in place below the caption (#40). The same fix in `hooks.js` is on a branch of our fork of pagedown
  (`move-empty-table-fragment`), also in `onOverflow`: with it the prints are the same, and chef's
  handler, which runs after pagedown's, makes the same move.
- The width check (#10) does not allow for inline formatting pandoc renders in a cell (a code
  span is monospace: `` `code_value_long` `` reads 6.9 px narrow at 12 px), for HTML under
  `escape = FALSE`, or for kableExtra styling added after `chf_kable()` returns (bold, indent).
  Each of these can print wider than estimated (#26 keeps pandoc's inline Markdown and escapes
  only what makes a cell a block: a leading list marker, `|`, `[1]:` or `[^1]:`). The break rule was measured with stringi's ICU
  71.1 (Unicode 14); a stringi built with a newer ICU may break differently, which the
  break-rule tests would show. The abbreviation list is pandoc 3.9.0.2's.
- The width check (#10) assumes what the probes used: Helvetica (Arial's widths are close), the
  browser's own cell padding and spacing, and no hyphenation. pagedown's CSS sets
  `hyphens: auto`, which applies only with a `lang`; with `lang="en"` Chrome hyphenated
  `boulder-dominated` to a 27 px run, so a table narrows and the check warns early. A report with
  its own cell padding or font moves the estimate the other way or this one. One machine, one
  Chrome (157, macOS).
- 9 columns at 12 px with rows kept whole and the full comments hung `chrome_print()` even
  without a wide row (`probe_wide_row.R`): the 1,495-character comment in the narrow comment column
  makes a row too tall to keep whole, the hang of #13. Cut to 300 characters, it printed.
- `font_px` in `results.csv` is the size set for the engines under test. `fpr_kable` ignores
  it and renders at 9 px.
- The Typst runs used two Quartos, 1.8.25 and 1.10.19, each with the Typst and Pandoc it ships, so
  the hang, the column layout and the book support moved with the version and can move again.
  1.11, the first to honour `lot:` in a single Typst document, was not tested. The 7 pt hang was not reduced to a
  minimal example; it is gone on Typst 0.15.1.
- The grid ran under RStudio's bundled Quarto, where juice fails, so the gt runs print without
  their CSS; the `_juice` runs are the exception. The book ran on A4, the book format's page.
- The Typst checks count words past the margin, below the page and overprinted, which flag text in
  the wrong place, and `probe_tall_rows.R` looks for a lost ending only in the row at the foot of a
  page with text below the margin; they cannot tell a comment that wraps badly but stays readable from one that does
  not. The page images were read for the base runs and the 9-column runs on 1.8.25, and for the
  book on 1.10.19.
- The runs come from eleven invocations of `run_engines.R`, each row with its own `run_utc`:
  with no arguments (the base set), then `gt gt_visible flextable_flat kableExtra ncol=9`, the
  same four with `font=9`, `kableExtra font=9 avoid=1`, `kableExtra flextable_flat avoid=1
  fixed=1`, `kableExtra fixed=1`, `kableExtra wrap=1` and `kableExtra wrap=1 avoid=1`. #10 added
  three on 2026-11-16: `kableExtra font=11 ncol=11`, `kableExtra ncol=10` and
  `kableExtra font=10 ncol=12`.
- The browser-fit probe (#47, re-run for #55) ran on one machine, one Chrome (headless, macOS), one
  paged.js (0.1.43) and one font other than Helvetica (Georgia), with the eight tables of
  `probe_row_height.R` only. A layout that had not finished after 120 s is recorded as hung; one run
  each. The probe's offscreen boxes sit straight in the document's body and read a right-hand page.
  chef's shipped handler (#48) measures inside copies of the table's ancestors and reads the first,
  left, right and named pages. What it does not see:
  - rules paged.js sets aside while it reads the stylesheets (selectors with `+` or `-of-type`,
    re-inserted after the hook);
  - rules for a page box;
  - a rule on an ancestor's id, or on the table's place among its siblings (`:first-child`).
- **A table printed twice after a heading (#38)** was paged.js's, in two steps
  (`probe_page_layout.R`; `planning/archive/` holds the run). paged.js 0.1.43 sets aside, as not
  displayed, every element with an inline style that names no `display` (`UndisplayedFilter`), the
  table kableExtra styles among them, and gives a heading's `break-after: avoid` to the next
  element it has not set aside: the paragraph after the table. When that paragraph is the first
  node past a page's end, paged.js starts the overflow at the node before it, the table; resumed
  from an earlier page, the table starts again from its caption, after a blank page. A plain
  `knitr::kable()` table with an inline style did the same with no chef in the page, and without
  the style it did not. `chf_kable.js` takes the rule off the first element not set aside after
  each table, once paged.js has written it (`afterParsed`), unless an element straight before that
  element asks for it itself. Giving the table tag a `display` instead, so paged.js stops setting
  it aside, was tried first and dropped: the table then takes the heading's rule, paged.js starts
  the overflow at the heading whenever the table tag is the first thing past a page's end, and
  chef's `onOverflow` step, finding no table at the overflow's start, does nothing. A heading with
  no room for the caption below it then kept the page before its own in the table of contents,
  and a table a report keeps whole ended the PDF (code-check round 1). Only `avoid` is taken off: a forced break (`break-after: page`)
  on the element before a table skips the table the same way, so the break falls after the table
  (code-check round 2, measured on this handler; the table was set aside before this work too, so
  it is not new); nothing in chef corrects that. paged.js changed this on its `main` branch in January 2026, in no release yet; a stub
  on our pagedown fork queues it for upstream. Where headings open the page and row 1 does not fit
  below them, nothing moved and pagedown hid the caption with the part of the table that held no
  row; the table now moves alone and the headings stay. The page-layout probe ran on one machine,
  one Chrome (headless, macOS) and paged.js 0.1.43; its page numbers count pages as each event
  fires.
