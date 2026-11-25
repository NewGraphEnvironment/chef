# How a table breaks across pages in the paged PDF

**Verified:** 2026-11-25 (read against the code as of #70) · **Issues:** #1, #7, #13, #34, #38, #40, #48, #66, #70 · **Produced by:** `research/table-engine/probe_tall_row.R` (2026-11-13, `results_tall_row.csv`); `probe_row_height.R` and `probe_tall_row_threshold.R` (2026-11-17, `results_row_height.csv`, `results_tall_row_threshold.csv`); `probe_caption_low.R` (2026-11-18, `results_caption_low.csv`, `results_caption_low_cases.csv`, `results_caption_low_fork.csv`); `probe_late_word.R` (2026-11-22) and `probe_page_layout.R` (2026-11-24, `results_page_layout.csv`, and `results_page_layout_464956b.csv` for the handler before #70); pagedown 0.24 with paged.js 0.1.43, headless Chrome on macOS, kableExtra 1.4.0. Run records: `planning/archive/2026-11-issue-13-tall-row/`, `…-issue-34-caption-low/`, `…-issue-55-browser-fit/`, `…-issue-70-page-layout/`. Sizes are in [table-paged-size.md](table-paged-size.md), the browser-side measure in [table-browser-fit.md](table-browser-fit.md).

## Rows stay whole, and no scroll box

**Never put a scroll box in print.** `fpr_kable()` adds `scroll_box()` by default, and in the PDF that box clips the table to its first 10 rows: the other 110 rows are missing and nothing warns. `chf_kable()` ignores an explicit `scroll = TRUE` in paged output, with a message (the owner's decision), and `scroll = NULL` means on in the web book and never in print.

**Keep rows whole.** A row pagedown splits across a page loses cells: its continuation prints shifted, without the id, stream, road and date, and the end of the row before it can vanish too. In 5 of the 8 kableExtra and `fpr_kable` runs that split rows and whose ids could be read, at least one crossing id went missing. `tr { break-inside: avoid; }` printed every row whole with none missing, with comments whole and cut. The rule is not a guarantee: in both flextable runs that used it, row 197446 was missing (page 13 ends at 197445), so chef's tests count the rows in the PDF.

chef scopes the rule (`.chf-kable tr { break-inside: avoid; }`, not a bare `tr`) and registers it as a stylesheet with the knit. Through `bookdown::render_book` and `pagedown::html_paged`, the 120-row table printed with 0 ids missing and 0 rows split; without the stylesheet the same render printed every id and split 9 rows, so the tests count split rows as well as ids.

## A row taller than a page

**Kept whole, a row too tall for a page hangs the print.** `probe_tall_row.R` printed 20 rows the way `chf_kable()` does, with row 5's comment set to the 1,495-character comment repeated:

| comment | without the rule | with the rule |
|---|---|---|
| 1,506 characters | ok, 3 pages, but row 5's id is missing | ok, row 5's id printed |
| 3,002 characters | ok, 4 pages | timeout at 90 s |
| 8,986 characters | ok, 7 pages | timeout at 90 s |

The control, a short comment, printed both ways. `probe_tall_row_threshold.R` placed the threshold at the page's height: with rows kept whole, a row plus its header of 811 px printed and 835 px hung, against a text block 829 px tall. As the table's first row, sharing the page with the caption, a too-tall row did not hang: it printed with its end cut off. 9 columns at 12 px with the full comments hung the same way without any wide row, for the same reason (the 1,495-character comment in a narrow comment column); cut to 300 characters it printed.

**What a split row prints.** Given `break-inside: auto` alone, or no rule at all, a 1,900-character row broken partway down a page lost its first part (its id, the short cells and the start of its comment). Started on a fresh page (`break-before: page`) it printed whole across two pages at every length tried. That is chef's `chf-kable-split` class. The first row is the exception: given a new page it left the caption and header on a page paged.js hides (pagedown's `hideEmptyTables()`) and the PDF printed no caption; broken in place below the caption and header it printed whole with the caption. So the class's rule is `break-before: auto` on the first body row.

**When chef splits.** A row is marked when row + header + 8 px (and, for the first row, the caption) is within three lines of the text block's height, since a row split that would have fit costs only a page break. R marks it from `chf_kable_height()`, and the browser's measure adds what R missed (under a font or line height the estimate does not read, a row it missed hung the layout: [table-browser-fit.md](table-browser-fit.md)). A first row too tall for any page, which chef's estimate does not mark (the run set the text block far too tall), lost the caption and printed nothing after it, with or without the table-moving handler; since #48 the browser's measure marks it, and it breaks in place below the caption (#40).

## A table that starts low on a page

**Under the whole-row rule, a table starting low on a page lost its caption** (#34). In the tests' book, rows 1–20 of the test table with row 1's comment cut to about 1,050 characters (too tall to fit low on a page, too short for chef to mark) and 0 to 13 paragraphs of prose before it, the PDF printed no "Table 1.1:" at 3, 5, 7 and 13 paragraphs and printed it at 0 and 10 (only those six counts were sampled, and the windows depend on the prose and the fonts). Row 1 moved to the next page whole, and the part left behind held the caption and header with no row: pagedown 0.24's `hideEmptyTables()` (`hooks.js`, the same on its `main` on 2026-11-18) hides such a part, caption included, and `repeatTHead()` repeats only the header. Candidates, each printed at 0, 3, 5, 7, 10 and 13 paragraphs:

| candidate | caption | other effect |
|---|---|---|
| `break-before: avoid` on row 1 (alone, or with `thead { break-after: avoid }`) | lost at 3, 5, 7, 13 | none: paged.js takes break-before/after out of the CSS, steps back one node to the thead, and pagedown moves a break in a thead past it again |
| `break-inside: auto` on row 1 | kept | row 1 split at 3, 5, 7; its id lost at 13 |
| `.chf-kable { break-inside: avoid }` | kept | tables that fit start a page later, leaving a gap |
| a paged.js handler that moves the table whole (chef's `inst/chf_kable/chf_kable.js`) | kept, once, on row 1's page | page count unchanged |
| pagedown's `hooks.js` moving the table instead of hiding it | as the handler | as the handler |

chef ships the handler. It acts while paged.js finds where a page overflows (its `onOverflow` hook): when the overflow would take every body row of a chef table off the page, it starts the overflow before the table, so paged.js cuts the whole table from the page before any other handler reads it. Moving the table afterwards, in `afterPageLayout`, was the first version and failed: a heading that moved with the table kept its old page in the table of contents and the running heads, and a section opened by the moved heading left an empty copy of itself, holding the id bookdown gives the section, on the old page. So the handler moves, together with the table, a heading right before it (paged.js records the heading's `break-after: avoid` on the heading as `data-break-after`, not on the table), the section the heading opens, a subsection opening straight below a section heading, and the caption-only tables a caption of several pieces leaves in front. It moves only when something prints before what moves, and never a part resumed from an earlier page; without the first, the next page would start where this one did and paged.js ends the whole layout, dropping everything after the table (a table straight after its chapter heading, row 1 about 690 px, printed 9 pages with the check and 3 without). Re-run on the #13 cases, the handler printed the same pages, ids and splits as the stylesheet alone, and kept the caption the stylesheet lost with a footnote, with a caption of two pieces, with a heading before the table and in the 120-row table (no row printed twice).

The same fix in pagedown's `hooks.js` is on a branch of our fork (`move-empty-table-fragment`), also in `onOverflow`, and chef's handler, which runs after pagedown's, makes the same move.

## A table printed twice, and a PDF that ends at a table

paged.js 0.1.43 sets aside, as not displayed, every element with an inline style that names no `display` (`UndisplayedFilter`), which includes the table kableExtra styles, and gives a heading's `break-after: avoid` to the next element it has not set aside: the paragraph after the table. When that paragraph is the first node past a page's end, paged.js starts the overflow at the node before it, the table; resumed from an earlier page, the table starts again from its caption, after a blank page (#38). A plain `knitr::kable()` table with an inline style did the same with no chef in the page; without the style it did not.

`chf_kable.js` takes the rule off the first element not set aside after each table, once paged.js has written it (`afterParsed`), unless an element straight before that element asks for it itself. Giving the table tag a `display`, so paged.js stops setting it aside, was tried first and dropped: the table then takes the heading's rule, paged.js starts the overflow at the heading whenever the table tag is first past a page's end, and chef's `onOverflow` step finds no table at the overflow's start and does nothing; a heading with no room for the caption below it then kept the page before its own in the table of contents, and a table a report keeps whole ended the PDF. Only `avoid` is taken off: a forced break (`break-after: page`) on the element before a table skips the table the same way, so the break falls after the table, and nothing in chef corrects that. paged.js changed this on its `main` branch in January 2026, in no release yet, and a stub on our pagedown fork queues it for upstream. Where headings open the page and row 1 does not fit below them, nothing moved and pagedown hid the caption with the part of the table that held no row; the table now moves alone and the headings stay.

**A row and its page-mates** (#66). Row 5 sits 3.9 or 7.9 lines under the threshold alone. A 50-letter word in row 6's narrow stream-name column narrows row 5's column on the page they share, and both prints timed out at 120 s; without the word row 5 grew by one line and both printed. The timeout is a loop in paged.js, not a hang in Chrome: the layout made hundreds of pages in 30 s. From the breaks paged.js made:
- row 5 starts a page, resumed from the one before, and fits (691.6 px of 829.2);
- row 6 is appended, row 5 no longer fits below the repeated header and, kept whole, leaves the page with its `tbody`;
- paged.js breaks at the source `tbody`, whose start is the table's first row, not row 5;
- the next page lays out rows 1 to 5 again and breaks at row 5, and so on.

The two breaks alternate, so paged.js's stop for a break that repeats never fires. On a table that is the first thing on its page, that page is left with a caption and header pagedown hides, the next page meets the same overflow, its break is the one it began at, and paged.js ends the layout: the PDF stops at that table.

paged.js hands the overflow to its `onOverflow` handlers before it breaks, and `chf_kable.js` acts there only where paged.js's own break is known to fail: the overflow takes every body row of the table on the page, and nothing at all stands before the table on that page (a table resumed from an earlier page, which loops, and a table that is the first thing on its page, which ends the PDF). It does not ask why the first row is off the page; it asks what would print. With the rows after the first hidden, does the first lie in the page's column, by paged.js's own test? If so the overflow starts after that row: the page is kept, whole, the rows after it start the next, and nothing is marked and nothing warns. A table lower on its page moves whole first, crowded row or not, and meets this step at the top of the next page.

Why it is built this way:
- Reading the reason from the row's box was wrong three times. "Does not fit beside the others, fits with them hidden" also holds for a table a report keeps whole, which was cut after its first row; the row's height beside the others against where it stands alone refused a row that overshot its page by under half a pixel (the loop came back, at a foot margin of 27.26 mm) and still cut a kept-whole table whose first row grows beside the others. Acting only where paged.js's default fails needs none of them.
- "Nothing stands before the table" is read from the page's own nodes, not from the #34 step's scan for text: run wherever that step declines, this step cut a table a report keeps whole behind a box that holds no text.
- A measure made before layout was declined twice: each row measured inside the whole table also marks row 119 of the plain 120-row table, which prints whole. The three-line margin stays, in R and in the browser's measure.
- In a table with no header row nothing stands above a resumed row, so Chrome breaks it in place and it prints across two pages; the step is not reached.
- One case prints badly rather than not at all: a report that keeps a `tbody` whole on a table longer than a page gets one row to a page until the rest fits (120 rows on 123 pages), where the handler before #70 ended the PDF at the table with 103 rows lost.

## Limits

One machine, one Chrome (headless, macOS), paged.js 0.1.43, letter with 30 mm margins; the hang threshold depends on the text height and width. Why kableExtra with a fixed layout plus `break-inside: avoid` hangs was not isolated: it hung with comments whole and cut to 300 characters, where the same rule with `overflow-wrap: anywhere` and the browser's own layout printed, in kableExtra and in flextable. The page-layout probe's page numbers count pages as each event fires.
