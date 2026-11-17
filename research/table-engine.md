# Which table engine prints a long table cleanly in the paged PDF

**Verified:** 2026-11-12 (pagedown), 2026-11-13 (Typst; the tall row under "Limits"), 2026-11-14
(widget captions), 2026-11-15 (kableExtra type size; DT filter sliders), 2026-11-16 (table width),
2026-11-17 (Markdown in a cell; row height)
· **Issues:** #1, #3, #6, #7, #9, #10, #13, #18, #19, #22, #26 · **Produced by:**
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
`run_quarto.R`, `run_book.R`, `check_outputs.R`, `probe_typst_columns.R` and `probe_typst_hang.R`
(runs 2026-11-13 05:14–06:04 UTC, the probes after, `results_quarto.csv`, `checks_quarto.csv`, PDFs in
`research/table-engine/out/typst/`) · gt 1.3.0,
flextable 0.10.4, kableExtra 1.4.0, knitr 1.52, pagedown 0.24, bookdown 0.47, DT 0.34.0, Chrome on
macOS; Quarto 1.8.25 with Typst 0.13.0 and Pandoc 3.6.3 (the copy bundled with RStudio).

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

DT stays the web book and Shiny path whatever the print engine is. Its caption is numbered and
cross-referenced in the web book the same way the reports do it now.

**chef builds the pagedown renderer first; Typst is not ready for the reports yet.** Quarto 1.8.25
will not render a book to Typst, and the reports are books. On a single page Typst never hung at
9 pt and lost no row once its table could break, but none of its runs printed the full 13-column
table cleanly. It needed three settings Quarto does not make, and it hung with rows kept whole
at 7 pt. Details are under [Quarto with Typst](#quarto-with-typst). Quarto 1.9 renders books to
Typst, so the book case is worth running again on it.

## What was rendered

The test table is 120 PSCIS stream crossing assessments since 2019 (BC Data Catalogue,
`WHSE_FISH.PSCIS_ASSESSMENT_SVW`, Open Government Licence – British Columbia, retrieved
2026-11-12 by `make_table.R`). It has 13 columns and 114 non-empty free-text comments, three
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

Typst lays the table out itself, with no browser in the print path, so the question (#3) was
whether it removes the pagedown failures rather than guarding against them. The same test table
went through one Quarto page (`table-engine.qmd`: letter, 30 mm margins, 10 pt body, the table at
9 pt, the same prose with Quarto cross-references) to Typst and to HTML. Each render ran as its own
`quarto render` with a 300 s limit. A clean grid render took 2.2–4.3 s to Typst and 3.5–4.7 s to HTML,
and the control render of a trivial page succeeded.

Four switches made the grid. All 110 of its Typst runs are in `results_quarto.csv`, with the book
case's two renders.

- **Table path.** `kable_md` is a knitr pipe table. `kable_html` is knitr's HTML table, which Quarto
  parses into a table of its own. `gt` reaches Typst the same way, as HTML. kableExtra could not
  run: `kable_styling()` declares an HTML dependency, and Quarto refuses those in a Typst document.
  The `prefer-html: true` its error message offers applies only to markdown outputs
  (`share/rmd/execute.R`, `is_html_prefered()`).
- **Figure breakable or not.** Quarto puts a captioned table inside a Typst `figure`, which is one
  unbreakable block by default. The breakable runs add
  `#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)`.
- **Rows kept whole** (`#set table.cell(breakable: false)`), the counterpart of #1's
  `break-inside: avoid`.
- **Column widths.** Quarto's default, or `tbl-colwidths: false`.

Each combination ran with comments in full and cut to 300 characters, at 13 columns and 9 pt,
9 columns and 9 pt, and 13 columns and 7 pt.

Two more columns in `checks_quarto.csv` catch a way Typst fails that #1's checks cannot see.
**Rows stacked** counts ids printed on the same line as another id. **Words overprinted** counts
words whose boxes overlap another word on their line. Typst draws text it cannot place, so a lost
row's text is still in the PDF and "rows missing" stays at 0. The table below shows full comments.

| configuration | render | pages | rows missing | rows stacked | header on every table page | rows split | words past margin | words overprinted |
|---|---|---|---|---|---|---|---|---|
| Quarto's defaults (unbreakable figure), any path, 13 columns, 9 pt | ok, 3.1–3.7 s | 3 | 0 | **112–114** | yes (1 page) | 0 | 38–124 | 1,018–2,134 |
| gt, breakable, 13 columns | ok, 3.9 s | 51 | 0 | 0 | yes | 37 | 134 | 50 |
| gt, breakable, rows whole, 13 columns | ok, 3.7 s | 37 | 0 | 0 | yes | 0 | 93 | 50 |
| `kable_html`, breakable, rows whole, 13 columns | ok, 3.7 s | 37 | 0 | 0 | yes | 0 | 177 | 266 |
| `kable_md`, breakable, 13 columns | ok, 3.2 s | 18 | 0 | 0 | printed, but overprinted | 2 | 192 | 2,820 |
| gt, breakable, 13 columns, 7 pt | ok, 4.2 s | 35 | 0 | 0 | yes | 24 | 19 | 10 |
| breakable, rows whole, 13 columns, 7 pt | **timeout** in 5 of 6 | | | | | | | |
| **gt or `kable_html`, breakable, rows whole, 9 columns** | ok, 3.3–3.5 s | 29 | **0** | **0** | **yes** | **0** | 4 | **0** |
| `kable_md` with `tbl-colwidths: false`, breakable, rows whole, 9 columns | ok, 3.0 s | 29 | 0 | 0 | yes | 0 | 4 | 0 |

In all 103 Typst PDFs the caption was numbered ("Table 1:"), both cross-references resolved, and
the table was listed in the List of Tables. In all 9 HTML pages (8 from the grid, and the book's
chapter) the caption was numbered and both cross-references resolved.

What the runs show:

- **Quarto's defaults lose the table.** In all 36 unbreakable runs, the rows that do not fit on
  the table's page are drawn on top of each other at its foot. The pipe table's page image shows
  rows 197380 to 197387 on lines of their own, then a black band; for gt and `kable_html` it is
  rows 197380 to 197385.
- **A breakable figure fixes that, with nothing lost.** All 67 breakable runs that printed read
  0 rows missing, and none stacks a row. Typst repeats the header on every table page in every gt
  and `kable_html` run. It splits rows across pages unless they are kept whole (up to 37 rows). On
  the page images, a split row's cells carry on in place under the repeated header. Kept whole,
  none of the 31 runs that printed split a row.
- **13 columns at 9 pt does not fit the text block, in Typst either.** Pandoc writes 13 automatic
  columns. Typst narrows them to share the text width, and words that do not fit a narrowed column
  run into the next one and past the right margin. In the breakable gt and `kable_html` runs,
  92–246 words were past the margin and 50–266 overprinted.

  Giving the comment column the remaining width does not help (`probe_typst_columns.R`). The
  other 12 columns at their natural widths already take more than the text block, so Typst
  narrows them and gives the comment no width at all. Its 1,853 word fragments then print past the
  margin.

  #1 inferred that a table wider than the page caused the pagedown hang, and this fits that, though
  neither run measures the table's narrowest layout directly. Typst prints such a table overprinted
  instead of hanging.

  **9 columns fit for gt, `kable_html`, and the pipe table with `tbl-colwidths: false`.** A few
  words that cannot be broken ("Weyrhauser", "(40-120mm") still run past the margin in the narrow
  comment column:

  - with rows kept whole, 3 or 4 words, up to 12 pt (gt) or 32 pt (`kable_html`) past;
  - with rows allowed to split and comments in full, 5 words, the fifth up to 16 pt and 38 pt past.

  The pipe table at its default widths does not fit even at 9 columns: in its breakable runs
  152–188 words are past the margin and 666–1,852 overprinted.
- **Column widths matter only for the pipe table.** gt and `kable_html` carry no widths in their
  HTML, so `tbl-colwidths` changed nothing for them. The pipe table takes its widths from its dash
  counts: the 1,495-character comment gets 85% of the width, and the other columns overprint.
  With `tbl-colwidths: false` it prints like the other two.
- **Typst hung with rows kept whole at 7 pt.** 5 of the 6 full-comment runs hung, and none of the
  runs with comments cut to 300. `probe_typst_hang.R` compiled one hung run's kept `.typ` with
  `quarto typst compile` alone: it ran past 120 s. The same file without the
  `table.cell(breakable: false)` line compiled in 0.6 s. So the hang is in Typst, on that rule, not
  in Quarto or knitr. At 9 pt, rows kept whole never hung.
- **No book.** A Quarto book with the same chapter rendered to HTML, but Quarto 1.8.25 refuses
  Typst for a book project: "The typst format is not supported by book projects". Quarto 1.9
  (2026-03-24) renders books to Typst through its bundled orange-book extension. Posit's post on Typst books
  (2026-03-31) says a List of Tables there is "coming soon".

**What chef would have to supply to use Typst:**

- the breakable-figure rule;
- a List of Tables of its own: Quarto ignores `lot:` for Typst, and these runs used a raw Typst
  `#outline(target: figure.where(kind: "quarto-float-tbl"))`;
- rows kept whole, with the 7 pt hang in mind;
- a table path other than kableExtra;
- widths, if it uses the pipe table.

The page-width limit is the same as on pagedown. **So chef builds the pagedown renderer first.**
Typst stays the candidate for the second, to test again once the reports can be built on Quarto
1.9 or later.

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
- The Typst runs used one Quarto (1.8.25, with Typst 0.13.0 and Pandoc 3.6.3). Each Quarto
  release ships its own Typst and Pandoc, so the hang, the column layout and the book support can
  all move with the version. The 7 pt hang was not reduced to a minimal example.
- The Typst checks count words past the margin and overprinted words, which flag text in the
  wrong place; they cannot tell a comment that wraps badly but stays readable from one that does
  not. The page images were read for the base runs and the 9-column runs.
- The runs come from eleven invocations of `run_engines.R`, each row with its own `run_utc`:
  with no arguments (the base set), then `gt gt_visible flextable_flat kableExtra ncol=9`, the
  same four with `font=9`, `kableExtra font=9 avoid=1`, `kableExtra flextable_flat avoid=1
  fixed=1`, `kableExtra fixed=1`, `kableExtra wrap=1` and `kableExtra wrap=1 avoid=1`. #10 added
  three on 2026-11-16: `kableExtra font=11 ncol=11`, `kableExtra ncol=10` and
  `kableExtra font=10 ncol=12`.
