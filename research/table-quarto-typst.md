# Quarto with Typst: does it print a long table, as a page and as a book

**Verified:** 2026-11-25 (the Typst runs are of 2026-11-18; Quarto 1.11, the first to honour `lot:` in a single Typst document, was not tested) · **Issues:** #3, #4, #13, #36 · **Produced by:** `research/table-engine/run_quarto.R`, `run_book.R`, `check_outputs.R`, `compare_quarto.R`, `probe_tall_rows.R`, `probe_juice_cut.R`, `probe_typst_hang.R` on Quarto 1.10.19 (Typst 0.15.1, Pandoc 3.10, bundled with RStudio 2026.11.0; grid 2026-11-18 00:00–00:08 UTC, the book, juice runs and probes to 00:12; `results_quarto.csv`, `checks_quarto.csv`, PDFs and the book's Typst source in `research/table-engine/out/typst/`); the same scripts and `probe_typst_columns.R` on Quarto 1.8.25 (Typst 0.13.0, Pandoc 3.6.3; 2026-11-13 05:14–06:04 UTC, files at commit 638d1d7). Run records: `planning/archive/2026-11-issue-4-quarto-typst-book/`. The pagedown renderer is covered in [table-engine.md](table-engine.md) and [table-pdf-page-breaks.md](table-pdf-page-breaks.md).

**Typst prints the long table at 9 columns as a book, so it becomes chef's second print renderer, built after pagedown.** On Quarto 1.10.19 a Quarto book printed the 9-column table with no row missing or stacked, the header repeated on every table page, a numbered caption, both cross-references resolved, and the list of tables chef supplies. The hang with rows kept whole at 7 pt that Quarto 1.8.25 showed (#3) is gone. With rows kept whole, six rows taller than a page lost their end. Five things stand between that and a report:

- **chef supplies the list of tables.** The book format's own list comes out titled but empty.
- **chef supplies the page.** The book format prints on A4 whatever the document asks for.
- **chef handles a row taller than a page.** With rows kept whole, Typst runs such a row off the foot of the page and never prints the rest of it; with rows allowed to split, nothing is lost. On pagedown the same row hung the print until chef split it (#13).
- **The table path is not kableExtra**, which Quarto refuses for Typst, but `kable_html` (gt with its CSS printed worse, below).
- **HTML tables depend on a Quarto step that is broken both ways** (juice, below). Under RStudio's bundled Quarto a gt table loses its styling; if that step is repaired, a long table can vanish. #36 carries the three defects found here to their projects.

The page-width limit is the same as on pagedown: 13 columns do not fit the text block in Typst either.

## What was rendered

Typst lays the table out itself, with no browser in the print path. The test table (120 rows, 13 columns, 114 non-empty comments; see [table-engine.md](table-engine.md)) went through one Quarto page (letter, 30 mm margins, 10 pt body, the table at 9 pt, the same prose with Quarto cross-references) to Typst and to HTML, and through a two-chapter Quarto book to Typst and to the web book. Each render ran as its own `quarto render` with a 300 s limit; a grid render that printed took 2.5–4.8 s to Typst and 3.6–4.3 s to HTML, and a control render of a trivial page 0.9–1 s.

Four switches made the grid. All runs are in `results_quarto.csv`.
- **Table path.** `kable_md` is a knitr pipe table; `kable_html` is knitr's HTML table, which Quarto parses into a table of its own; `gt` reaches Typst the same way, as HTML. kableExtra could not run: `kable_styling()` declares an HTML dependency, and Quarto refuses those in a Typst document. The `prefer-html: true` its error message offers applies only to markdown outputs (`share/rmd/execute.R`, `is_html_prefered()`, the same in 1.8.25 and 1.10.19).
- **Figure breakable or not.** Quarto puts a captioned table inside a Typst `figure`, one unbreakable block by default. The breakable runs add `#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)`.
- **Rows kept whole** (`#set table.cell(breakable: false)`), the counterpart of `break-inside: avoid`.
- **Column widths.** Quarto's default, or `tbl-colwidths: false`.

Each combination ran with comments in full and cut to 300 characters, at 13 columns and 9 pt, 9 columns and 9 pt, and 13 columns and 7 pt. The book ran the grid's best case: `kable_html`, 9 columns at 9 pt, breakable figure, rows kept whole.

Two checks beyond the pagedown ones catch how Typst fails. It draws text it cannot place, so a lost row's text is still in the PDF and "rows missing" stays 0. **Rows stacked** counts ids printed on the same line as another id. **Words overprinted** counts words whose boxes overlap another word on their line. **Words below the page** counts words printed below the bottom margin, page numbers aside: a kept-whole row taller than a page runs off the page's foot while its id still prints. `probe_tall_rows.R` tells those apart by looking, for the row at the foot of each such page, for the end of its comment anywhere in the PDF.

## Results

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

The header check reads the header words of the columns printed, not of all 13, and passes when a page carries at least 60 % of them (`check_outputs.R`). Every PDF with the stand-in outline listed the table, and in every PDF and in every HTML page the caption was numbered ("Table 1:", "Table 1.1:" in the book) and both cross-references resolved.

What the runs show:
- **Quarto's defaults lose the table.** In all 36 unbreakable runs, the rows that do not fit on the table's page are drawn on top of each other at its foot (109–114 ids stacked).
- **A breakable figure fixes that.** None of the 72 breakable runs misses or stacks a row. Typst repeats the header on every table page in every gt and `kable_html` run. It splits rows across pages unless they are kept whole (up to 37 rows); kept whole, none of the 36 runs splits a row. On the 1.8.25 page images, a split row's cells carried on in place under the repeated header.
- **Kept whole, a row taller than a page loses its end.** Typst places it on a fresh page, runs it past the foot and prints the rest nowhere. With full comments in a narrow comment column, 6 rows lose their end at 9 columns, 7 at 7 pt and 13 at 13 columns, three of those with comments of only 329–350 characters; cut to 300 characters, 9 rows still lose theirs at 13 columns. Words below the page read 79–104 in the full-comment runs and 95 in the 13-column runs cut to 300. Allowed to split, no run prints a word below the page; cut to 300 at 9 columns or at 7 pt, no row is that tall.
- **13 columns at 9 pt does not fit the text block.** Pandoc writes 13 automatic columns, Typst narrows them to share the text width, and words that do not fit run into the next column and past the right margin: 92–246 words past it and 50–266 overprinted in the breakable gt and `kable_html` runs. Giving the comment column the remaining width does not help (`probe_typst_columns.R`, on 1.8.25): the other 12 columns at natural widths already take more than the text block. Typst prints such a table overprinted, where pagedown hung.
- **9 columns fit for gt, `kable_html`, and the pipe table with `tbl-colwidths: false`.** A few unbreakable words ("Weyrhauser", "(40-120mm") still run past the margin in the narrow comment column: with full comments, 4 words with rows kept whole (up to 12 pt for gt, 32 pt for `kable_html`), a fifth with rows allowed to split (up to 16 and 38 pt); 3 words either way with comments cut to 300. The pipe table at its default widths does not fit even at 9 columns (152–188 words past the margin, 666–1,852 overprinted).
- **Column widths matter only for the pipe table.** gt and `kable_html` carry no widths in their HTML, so `tbl-colwidths` changed nothing for them. The pipe table takes its widths from its dash counts: the 1,495-character comment gets 85 % of the width and the other columns overprint. With `tbl-colwidths: false` it prints like the other two.
- **No hang with rows kept whole at 7 pt.** On 1.8.25, 5 of the 6 full-comment runs hung, and `probe_typst_hang.R` placed the hang in Typst 0.13.0, on the `table.cell(breakable: false)` rule. On 1.10.19 all six print in 30 pages (15 for the pipe table at default widths), the five with a narrow comment column losing the ends of 7 rows as above; the same probe renders the once-hung configuration in 4.1 s and compiles its Typst in 0.5 s.

Against the 1.8.25 run (`compare_quarto.R 638d1d7`): the five 7 pt rows-kept-whole runs that hung now print with every row present and none split; with rows allowed to split Typst 0.15.1 splits a few more (at 9 columns 23 rows where 1.8.25 split 19 for gt and `kable_html`); nothing else moved but words overprinted by one word in 20 runs. The rows cut off at the page foot are not new: the 1.8.25 PDFs have the same 79 and 104 words below the page, and #3 had read the kept-whole runs as losing no row.

## The book

Quarto 1.9 and later render a book to Typst through the bundled orange-book format. The book printed the table in 35 pages with every row present, a header on all 26 table pages, no row split and no word overprinted, and like the kept-whole grid runs it ran 6 long rows past the page foot and lost their ends (49 words below its 2.5 cm bottom margin): row 199278 stops at "Roughly 150m down-" on page 33, and row 125179 at "Abundant large woody" on page 24. Three things about the format decide what chef supplies:
- **A book with no author does not compile** (`expected content, found array`, orange-book 0.7.1, `lib.typ:584`): the format defaults the author to an empty array. The test book carries one, as the reports do.
- **It prints on A4 with 3 cm side margins and 10 pt type, whatever the document sets.** Quarto's template sets the page from `papersize` and `margin`, then orange-book's `book()` sets it again from its own defaults, which the template does not pass on. The text block is 17 pt narrower than letter's, which is why two crossing ids in parentheses and a second "salmonids" cross the margin in the book and not in the letter grid. A letter book needs a template of chef's own.
- **Its list of tables is empty for Quarto's tables.** With `lot: true` and no stand-in, orange-book prints a "List of Tables" page with nothing on it: it collects figures of kind `table`, and Quarto's tables are figures of kind `quarto-float-tbl`. The stand-in, a raw Typst `#outline(target: figure.where(kind: "quarto-float-tbl"))`, lists the table with its number and page. So `lot: true` does reach the book format (its kept Typst source passes `list-of-table-title`); the list is empty because of what it collects. For a single Typst document Quarto ignores `lot:` before 1.11.

## HTML tables and juice

For Typst, Quarto passes each raw HTML table through juice, a step that copies the table's CSS into its cells, before parsing it. It fails one way under RStudio's bundled Quarto and another way when it runs:
- **Under RStudio's bundled Quarto juice never runs.** Deno finds RStudio's own `package.json` above Quarto's script and tries to write `deno.lock` into the root-owned app ("Failed writing lockfile ... Operation not permitted"). Quarto logs it and prints the table without its CSS, and the render reports success. Every gt and `kable_html` run in the grid logged it, and so did the four 1.8.25 runs that timed out (two of them gt), so the comparison is like for like. `kable_html` carries no CSS and prints the same; gt loses its styling.
- **When juice runs, it can cut a long table.** With `DENO_NO_PACKAGE_JSON=1` juice runs, but its output can come back short of its input, and Quarto then cannot parse the table and prints an empty figure with a warning. The grid's 9-column `kable_html` table vanished this way (`q_kable_html_c9_brk_keep_juice`: one page, all 120 rows missing), as did the book's in a first render. Run alone with its output written to a file (`probe_juice_cut.R`), juice returned the book's table 1,159 bytes short, the gap ending at byte 65,536, and cut a one-column table only where a 5,000-character cell crosses that byte; a 2,000-character cell there, the same cell ending before it, and 87 KB of short rows came through whole. Read through a pipe instead, every one of those lost about 40,000 bytes, so where the output is lost depends on how it is read, and the cause is not pinned down. gt kept its table but printed worse with its CSS than without: one row missing at 9 columns, and 10 words past the margin and 10 overprinted against 4 and none (316–362 words past the margin in the unbreakable runs, against 38).

## What chef would supply to print through Typst

- the breakable-figure rule;
- rows kept whole, with a row taller than a page split before it prints, as `chf_kable()` does on pagedown;
- a list of tables of its own (the stand-in outline), until a Quarto with `lot:` for Typst is tested;
- a page template that keeps the reports on letter;
- a table path other than kableExtra: `kable_html`, since gt with its CSS printed worse than without it;
- widths, if it uses the pipe table.

The juice defects (#36) are settled before a Typst report ships.

## Limits

The runs used two Quartos, 1.8.25 and 1.10.19, each with the Typst and Pandoc it ships, so the hang, the column layout and the book support moved with the version and can move again. The 7 pt hang was not reduced to a minimal example; it is gone on Typst 0.15.1. The grid ran under RStudio's bundled Quarto, where juice fails, so the gt runs print without their CSS (the `_juice` runs are the exception), and the book ran on A4. The checks count words past the margin, below the page and overprinted, which flag text in the wrong place; they cannot tell a comment that wraps badly but stays readable from one that does not. The page images were read for the base runs and the 9-column runs on 1.8.25, and for the book on 1.10.19.
