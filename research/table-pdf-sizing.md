# How big a table prints in the paged PDF: width, cell text, type scale

**Verified:** 2026-11-25 (read against the code as of #70) · **Issues:** #10, #18, #22, #26, #46, #50, #51, #54 · **Produced by:** `research/table-engine/probe_table_width.R`, `probe_wide_row.R`, `probe_breaks.R` (runs 2026-11-16, `results_table_width.csv`, `results_wide_row.csv`, `results_breaks.csv`); `probe_markdown_cells.R` (2026-11-17, `results_markdown_cells.csv`, pandoc 3.9.0.2); `probe_row_height.R` (re-run 2026-11-21, `results_row_height.csv`); `probe_type_scale.R` (2026-11-21, `results_type_scale.csv`, `results_type_scale_web.csv`, pictures in `out/type_scale/`, poppler pdftotext 26.08.0); pagedown 0.24 and 0.25 with paged.js 0.1.43, kableExtra 1.4.0, headless Chrome 157 and 158 on macOS. The engine choice is in [table-engine.md](table-engine.md), page breaks in [table-pdf-page-breaks.md](table-pdf-page-breaks.md), the browser-side check in [table-browser-measure.md](table-browser-measure.md).

## What has to fit

**The header with the widest row has to fit the text block.** paged.js lays a table out a page at a time, so each page holds only the rows that fit beside the header. A header too wide for the text block hung `chrome_print()` until it timed out; one row too wide under a header that fits printed with 5 to 12 words past the margin on its page.

| the table | needs (header + widest row) | outcome |
|---|---|---|
| 13 columns at 12 px (header alone 656 px) | 707–709 px | hangs |
| one row too wide, header fits | 598–658 px | prints past the margin |
| every table that printed cleanly (14 runs) | 512–560 px | prints |

The text block is 589 px wide on letter with 30 mm margins. Three tables of 587–600 px as a whole (`ncol=10` at 12 px, `font=11 ncol=11`, `font=10 ncol=12`) printed in 4–5 s with every word inside the margins, since each page held only some rows. By header and widest row, the nearest table that printed cleanly was 29 px under the limit.

**chef's check** (`chf_kable()`): in paged output it warns when the header and the widest row need more than the text block (`options(chef.width_paged = )`), naming the table, and adds `chf-kable-wrap` (`overflow-wrap: anywhere`) so the PDF builds. The decision to warn and wrap, rather than warn alone, was the owner's, 2026-11-15. Wrapping breaks ids, stream names and roads mid-word, so it is a fallback, not a fix. Each cell keeps a floor of `min-width: 2.5 em`, narrowed only where the floors themselves do not fit the text block (#50, #54): without it any column could narrow to one character, and at 11 px the 13-column table printed 14 pages (scale B in the type-scale run below counted 12 pages at a line height of 1.25, where chef sets 1.3, so the two counts are not comparable), with the header's printed widths on its last page 5–10 pt; with it, 17 pages, every column four to five characters wide on the long-comment pages, and 17–22 pt. Breaking only the columns that must narrow was built first and dropped: the other columns' minimum widths took 576 of the 589 px, the table printed 44 pages with 10 rows taller than a page, and two columns broken by hand with the header still too wide hung the print.

A long cell was not the cause of the hang. The longest word in the comments is 17 characters, a comment cut to 300 characters hung the same table, and the 1,495-character comment printed once the columns fit.

## Chrome's width, and the estimate that reads it

`probe_table_width.R` measured each table in headless Chrome with page scripts off, moved into a zero-width box. The tables that hung measured 742–752 px at their narrowest, those that printed 547–600 px. A column is as wide as its widest unbreakable run plus the browser's 1 px cell padding each side, with 2 px border-spacing between and around columns. Header cells are bold, and pandoc reads each cell of the kable's raw HTML as Markdown: its `smart` extension writes a non-breaking space after an abbreviation in its list (`Ltd.`, `e.g.`) so `Ltd. Electrofishing` is one run, and turns `--`, `---` and `...` into dashes and an ellipsis.

**Where Chrome breaks** (`probe_breaks.R`: every printable ASCII punctuation mark and 16 common non-ASCII ones, each between letters, between digits, mixed and beside a space; 288 strings). Chrome breaks at every space, even before `)` or `,` or after `(`. Inside a word it follows ICU's line breaker except four ways: not after `/`, `+`, `!`, `|` or `}`; not after an en dash that starts the word; after a hyphen between letters or digits; and after a hyphen that starts a word before a letter (`-` / `efgh`, but `-5` whole). A soft hyphen ends a run and prints as a hyphen.

**chef's estimate** (`chf_kable_width()`) reads the kable's HTML, joins pandoc's 80 abbreviations, splits each cell at spaces and then with ICU's line breaker (stringi) corrected the four ways, and measures with the Helvetica metrics R's PDF device carries. It matched Chrome in all 288 strings of `results_breaks.csv` within 0.5 px, and ran 0.5–1.0 px over Chrome in all 18 rows of `results_table_width.csv`. R's device rounds a size to a whole point, so words are measured at 12 pt and scaled, and its Latin-1 encoding gives `-` the minus sign's width (0.584 em, not 0.333), so a hyphen is measured as the soft hyphen's glyph.

What the estimate does not allow for: inline formatting pandoc renders in a cell (a code span is monospace: `` `code_value_long` `` reads 6.9 px narrow at 12 px), HTML under `escape = FALSE`, kableExtra styling added after `chf_kable()` returns, a report's own cell padding or font, and hyphenation (pagedown's CSS sets `hyphens: auto`, which applies only with a `lang`; with `lang="en"` Chrome hyphenated `boulder-dominated` to a 27 px run, so the check warns early). The break rule was measured with stringi's ICU 71.1 (Unicode 14); a stringi built with a newer ICU may break differently, which the break-rule tests would show. The abbreviation list is pandoc 3.9.0.2's, and the probes ran on one machine with one Chrome (157, macOS). The browser-side measure in [table-browser-measure.md](table-browser-measure.md) reads the font and line height the page actually uses, though not every rule (it lists those it cannot see).

## Cell text pandoc turns into a block

A cell starting with a list marker becomes a list, which Chrome indents by 40 px (`- - -` is three lists, 120 px), and some text becomes other blocks. `probe_markdown_cells.R` knit 51 candidate cells, each in a document of its own with a paragraph after the table. Raw, 32 became a list and lost their marker (`-`, `* * *`, `1.`, `2019.`, `iv.`, `(a)`, `#.`, `(@)`, `B.  Russell`, and letters that are also pandoc abbreviations such as `c. 1950` and `n. 3`; `p. 12` stays text). `| a` and `|` became a line block and lost the cell's `</td>`, so the row kept one cell of two. `[1]: Smith 2019` became a link reference and its text vanished. `[^1]: note` became a footnote definition that took the rest of the table and the paragraph after it into the cell. The 14 controls stayed text (`B. Russell`, `-5`, `1.5 m`, `# of fish`, `***`, `a | b`, `Smith [1]: x`, `::: note`).

`chf_pandoc_escape()` wraps the text and spaces of every candidate cell in a bare `<span>`: all 37 candidates printed as text with the row whole and the paragraph in place, and Markdown inside still applied (`- *a* b` keeps its italics, `1. x -- y` its en dash, `p. 12` its non-breaking space). So the estimate has no 40 px term. Constraints found on the way:
- A span around the marker alone does not work for `*` (`<span>*</span> * *` becomes `<span><em></span> </em> *`), so the span holds the cell's spaces too and is the cell's only child. `column_spec(link = )` empties the cell's first text node and adds a link, which printed the text twice when a space came first.
- The span survives `kableExtra::row_spec()` and `column_spec()`, which re-parse the table and would turn an entity such as `&#46;` back into a live marker.
- `header_separate()` splits a header cell's markup as a string, so on a wrapped header it cuts the span tag (`1. Site` became six header rows). That is a limit: unwrapped header cells would print as lists.
- A `>` cannot start a blockquote, since kableExtra writes it back as `&gt;`. A pipe or markdown kable becomes HTML in `kable_styling()`, so the escape runs after it. A spot check through pandoc 3.6.3 (RStudio's) matched.

## Row height

`probe_row_height.R` laid each body row out alone with the header in a 589 px box, page scripts off, as paged.js lays a row out on a fresh page. A row is its lines times pagedown's line height (1.3 times the type size) plus 2 px of padding; the table is as wide as its content up to the text width (pagedown loads nothing that stretches kableExtra's `full_width = TRUE`). When this was measured (before #46) the caption beside the first row was set by kableExtra in the browser's initial 16 px (20.8 px a line) and wrapped within the table's width; chef now sets it at 9 pt bold (15.6 px in the browser and in the estimate in the re-run). The 1,495-character comment is 726 px high at 9 px with 13 columns and 891 px at 12 px with 9 columns; twice that comment is 1,404 px.

`chf_kable_height()` matches Chrome within 1 px for most rows; near a page tall the worst was 12 px short (one line at 9 px), and very tall rows up to 3.5 % short. In a table marked too wide, the floor above keeps the header from growing with a tall cell (112 px, where it was 206–299), and the estimate matches Chrome to about a pixel. A caption of several pieces sits in tables the browser lifts out empty, each as wide as its caption's longest word, so the estimate reads a long caption on a narrow table high. When a row is too tall for a page chef splits it ([table-pdf-page-breaks.md](table-pdf-page-breaks.md)).

## Type scale

**chef prints a `chf_kable()` table in the paged PDF at 9 px (6.75 pt) under a 9 pt bold caption, with lines 1.3 times the type size** (the owner's choice, 2026-11-21). A larger table reads better, but the 13-column assessment table stops fitting the page above about 9.75 px (header and widest row: 545 px at 9 px, 572 at 9.5, 586 at 9.75, 600 at 10, 654 at 11, 709 at 12, against 589), and then its words break mid-word ("Structur/e", "crossi/ng id"); the 9-column cut needs 395 to 514 px. Under scale B, the last pages of the 13-column table, which hold a few rows with long comments, printed every column but the comment one or two characters wide, because `overflow-wrap: anywhere` makes each column's narrowest width one character and paged.js lays out each page's rows on their own: that is the evidence behind the 2.5 em floor.

The caption had printed at 12 pt, as large as a level-1 heading, because kableExtra 1.4.0 writes `<caption style="font-size: initial !important;">` whenever it is given a type size. `probe_type_scale.R` printed the 120-row table (13 and 9 columns) in a book with a 10 pt Helvetica body, under four scales, reading sizes from `pdftotext -bbox` word boxes (height is the point size: 9.997, 12.000 and 6.750 for words set at 10 pt, 16 px and 9 px):

| scale | table text | caption | line height | 13 columns | 9 columns |
|---|---|---|---|---|---|
| today | 6.75 pt (9 px) | 12 pt | 1.3 | fits, 14 pages | fits, 8 pages |
| A | 7.5 pt (10 px) | 9 pt bold | 1.2 | wraps, 9 pages | fits, 8 pages |
| B | 8.25 pt (11 px) | 9 pt bold | 1.25 | wraps, 12 pages | fits, 13 pages |
| C | 9 pt (12 px) | 10 pt | 1.3 | wraps, 14 pages | fits, 16 pages, a row split |

Every scale printed at exactly the sizes it set. The probe's split marks come from chef's estimate at a 1.3 line height and a 16 px caption, so under A and B they read a little high.

How chef sets it:
- It removes kableExtra's inline caption size in the paged PDF and sets the caption from a rule with no specificity, `:where(.chf-kable-paged > caption)`, the whole selector inside `:where()`. (`:where(.chf-kable-paged) > caption` would keep the element's own specificity and win over a report rule loaded before it.) A report's own rule on `caption` wins wherever it loads.
- It sets the cells' line height at a specificity of (0,2,3), above kableExtra's Bootstrap table rule `.table>tbody>tr>td` (0,1,3), which a book's `index.Rmd` brings in when it lists `bookdown::gitbook` first. Neither that rule nor a report's line height on the body reaches the table, and the height estimate reads the same numbers (`chf_kable_type()`).
- Bootstrap's cell and caption padding is overridden by chef's stylesheet (1 px cell padding, zero caption padding), the numbers the estimate assumes (#51); that alone ends the hang under kableExtra's Bootstrap table stylesheet, without the browser-side handler. Left alone, 5 px of padding made two tables too wide and hung the print.
- A table passed `format = "pipe"` or `"markdown"` is rebuilt by kableExtra without chef's class: it keeps kableExtra's caption, which the estimate allows for, and the report's line height, which it cannot know.
- paged.js 0.1.43 rewrites rules whose selectors hold `+` or `-of-type`, raising their specificity, so chef's rules use neither.

**The web book keeps kableExtra's caption.** bookdown's gitbook theme sets no caption size, so without kableExtra's 16 px the caption would inherit the table's own 11 px, below the 16 px body (`results_type_scale_web.csv`).

### The size number under a comma locale

kableExtra writes a numeric `font_size` with `paste0()`: `"<n>px"` in HTML, `\fontsize{<n>}{<n + 2>}` in LaTeX. `paste0()` follows the session's `OutDec` and `scipen`, so under `OutDec = ","` 10.5 reached the CSS as `10,5px`, which a browser drops, and under `scipen = -5` it became `1.05e+01px`, and `\fontsize{1.05e+01}{1.25e+01}` in LaTeX. Which of HTML and LaTeX it writes is decided inside `kable_styling()` (a pipe or markdown kable is rebuilt with `kbl()`, which picks LaTeX in a LaTeX knit), so formatting the size before the call has to guess the renderer; two such fixes each broke a case. `chf_kable()` passes the number unchanged and sets `OutDec = "."` and `scipen = 0` only while `kable_styling()` runs: no cell is re-formatted in that window, since `kable()` wrote them before it.
