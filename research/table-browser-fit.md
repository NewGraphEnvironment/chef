# Fitting a table from the browser's own layout

**Verified:** 2026-11-25 (read against the code as of #70) · **Issues:** #47, #48, #51, #55, #66 · **Produced by:** `research/table-engine/probe_browser_fit.R` with its handler `probe_browser_fit.js` (runs 2026-11-20 22:51–23:12 UTC, `results_browser_fit.csv`, `results_browser_fit_warn.csv`, `results_browser_fit_hang.csv`, PDFs in `out/browser_fit/`; pagedown 0.25 with paged.js 0.1.43, bookdown 0.48, rmarkdown 2.32, chromote 0.5.1, headless Chrome 158 on macOS); the re-run of 2026-11-22 with two more typographies (`results_browser_fit.csv`; pagedown 0.24, bookdown 0.47; the first run is that file at commit 9d2085a) and `probe_late_word.R` (2026-11-22 22:04 UTC). The run record, wrong turns included, is `planning/archive/2026-11-issue-55-browser-fit/README.md`. Sizes and the estimate are in [table-paged-size.md](table-paged-size.md), page breaks in [table-paged-breaks.md](table-paged-breaks.md).

chef decides at knit time, in R, which tables are too wide and which rows too tall, from an estimate (`chf_kable_width()`, `chf_kable_height()`): Helvetica's widths, pagedown's 1.3 line height, the browser's cell padding, and a text block of 589 × 829 px unless the report sets `chef.width_paged` and `chef.height_paged`. The questions were whether a paged.js handler can measure the same things in the browser before paged.js cuts the document into pages, whether a warning from it can reach R, and where the browser and the estimate part.

## A `beforeParsed` handler can measure a table, and a warning from it reaches R

**It reads what the row-height probe measured.** `probe_browser_fit.R` knits the tests' book (bookdown, `pagedown::html_paged`, 10 pt body, 30 mm margins) with eight `chf_kable()` tables: rows 1–20 of the test table at 9 and 12 px, with 13 columns and with 9, and with row 5's comment as it is or replaced by the longest comment twice. The handler runs in paged.js's `beforeParsed` hook, reads the `@page` content box from the variables paged.js writes, clones each table into a hidden box and lays the clone out three ways: whole in a 1 px box (its min-content width); the header with each row alone in a 1 px box; and the header with each row alone at the text block's width (the row's height). In the first run (commit 9d2085a, before #46; the tables and timings below are from it), under the default typography every row of the 160 matched `probe_row_height.R`'s heights and header heights to 0 px. The clones carried the document's stylesheets as paged.js had rewritten them, so the cells reported the book's font and line height. The `@page` content box read 589.25 × 829.25 px on letter and 566.94 × 895.77 px on A4, against the 589.22 × 829.22 and 566.92 × 895.73 paged.js then laid out, the same to 0.04 px. Eight tables of 20 rows took 41–44 ms. A class set in `beforeParsed` takes effect: `chf-kable-split` added to row 10 of the first table moved that row to the next page and the PDF printed everything after it.

**A row measured alone is not the row as printed.** On a printed page a table at the text block's width shares its column widths with every other row on that page, while the measure lays the header out with one row. On the rows paged.js did not split, the printed height matched the measured one at the median, but 28 to 43 of 157 per typography printed more than 1 px taller, by up to +62 to +154 px (about 8 lines at most), the largest gap on a page that also held part of a row paged.js split across pages, which it lays out in overflow columns. Others printed shorter, by down to −14.4 px. Table 7's row 5, a row near the limit, printed one line taller than measured under default, georgia and A4 (574.69 → 586.38 px under default). paged.js 0.1.43 checks a page for overflow only after adding a budget of 1,500 characters, and from then on after every node until it finds a break, so a row is normally laid out beside the rows that follow it on its page. A handler that marks rows from the measure alone needs a margin, or has to measure each row with the rows that share its page; chef keeps the three-line margin.

**A warning reaches R as an exception the page does not catch, raised outside paged.js's own call.** pagedown's `print_page()` (0.23 and 0.25) turns `Runtime.exceptionThrown` into an R warning and handles no console event:

| mode | R warnings naming a table | print |
|---|---|---|
| none (control) | 0 | ok, 23 pages, 8 captions |
| `console.warn()` in `beforeParsed` | 0 | ok, as the control |
| `throw` in `beforeParsed` | 1 | **hung**: timeout at 60 s, no PDF |
| `throw` from a `setTimeout(0)` set in `beforeParsed` | 8 of 8 | ok, as the control |
| the same, set in `afterRendered` | 8 of 8 | ok, as the control |
| an unhandled promise rejection in `beforeParsed` | 8 of 8 | ok, as the control |

A throw inside the hook reaches R but stops paged.js, so `chrome_print()` waits until its timeout. The warning reads `A runtime exception has occured while executing JavaScript` / `Runtime exception message:` / `Error: <the handler's message>`, and the message can name the table by its caption (bookdown's number is part of it by then). kableExtra's `kePrint.js` raises one warning through the same channel in every print (`$ is not defined`), so a report sees that one beside chef's; the tests' render helper muffles it. The warning comes from `chrome_print()`, not from the knit: it cannot appear in the document as chef's knit-time warnings do, and shows in the output of whatever call prints. Nothing in pagedown has to change for it to reach R.

## Where the browser and the estimate agree

Browser minus estimate, from the first run (before #46: chef then left the cells' line height to the report, which is why `lh16` and `all3` read so far off; the re-run in `results_browser_fit.csv` has `lh16` within 1 px on 157 of 160 rows). The width is the header with the widest row, which is what chef warns on; "whole table" is the table's min-content width. Typographies: `default` (Helvetica, pagedown's line height, letter), `georgia`, `lh16` (`line-height: 1.6`), `a4` (with `chef.width_paged` and `chef.height_paged` set to A4's text block), `all3` (Georgia, 1.6 and A4).

| typography | width (header + widest row) | whole table | row height | header height |
|---|---|---|---|---|
| default | −0.1 to +1.3 px | −1.0 to −0.6 px | 157 of 160 rows within 1 px; −12.3 px (2.1 %) on a 575 px row, and −24.9 and +30.5 px on the two rows over 1,400 px (2 %) | +0.9 to +1.0 px |
| georgia | +18.4 to +42.7 px (4.8–6.0 %) | +17.5 to +40.3 px | 124 within 1 px; the other 36 taller, up to +594.5 px (42 %) on the long comment | up to +16.6 px |
| lh16 | as default | as default | none within 1 px; +22 % on a typical row (median +10.8 px), up to +436.6 px | +6.4 to +58.4 px |
| a4 | as default | as default | 159 within 1 px; −25.4 px on one 1,800 px row | as default |
| all3 | as georgia | as georgia | none within 1 px; +22 % typical, up to +1,057.6 px (52 %) on the long comment, up to 101 % on a short row (+49.1 px) | up to +116.0 px |

**At chef's default typography the estimate holds**, on letter and on A4 once the options name the page: it agreed with the browser on which tables are too wide and which rows too tall. **A font other than Helvetica moves the widths, and a taller line height moves the heights,** and the estimate cannot see either. It under-reads in every case here, so its errors are misses, never false warnings:
- Under `all3`, table 7's row 5 (9 px, 9 columns, the long comment twice) needs 905 px with its header against an 896 px text block. The estimate read 679 px, below the 861 px at which chef splits, so the row was kept whole and in the first run paged.js had not finished the layout after 120 s (after #46, below, the `all3` layout finishes).
- Under `all3`, table 5 (9 px, 13 columns) needs 579 px against a 567 px text block; the estimate read 547 px, so chef let no word break. It laid out without hanging, and whether it ran past the margin was not read.
- Under `georgia` and `lh16` alone no table or row crossed a limit the estimate placed on the other side, but the margins shrank (table 5 needs 579 of 589 px under `georgia`).

The rows chef split, row 5 of tables 5, 6 and 8 under every typography, were all too tall in the browser too, and every one printed split across pages wherever the layout finished. The caption beside the first row was 20.8 px in the browser and in the estimate; under a 1.6 line height the browser read 25.6 px.

## The handler chef ships, and where it stops

`chf_kable.js` adds a `beforeParsed` handler, which paged.js awaits before it reads the content.
- It loads the document's fonts first: paged.js loads them only after this hook, so a web font (pagedown's own Old Standard TT among them) would otherwise be measured in its fallback.
- It reads the text block as the smallest of the first, left, right and named pages, less margins, padding and border, and lays copies of each table out inside copies of the table's ancestors.
- It adds what the estimate missed and never removes an R mark. A table too wide gets `chf-kable-wrap` and a 2.5 em floor under each cell, narrowed by bisection as `chf_kable_floor()` narrows it (R's floors, where they still do not fit, are narrowed the same way). A row within three lines of the page gets `chf-kable-split`.
- It warns once per table changed, by a throw from a `setTimeout`. It took 55 ms for the 120-row table, and 96 ms when the table's width had to be bisected.

chef also sets, in its stylesheet, the 1 px cell padding and zero caption padding the estimate assumes, above Bootstrap's rules (#51). Without them, kableExtra's Bootstrap table stylesheet (`bs`: 5 px of cell padding) made tables 1 and 5 too wide (605 and 624 px against 589) where the estimate read 528 and 547 px, and the print hung. After #46 chef sets the cells' line height itself, so `lh16` prints the same as `default`, row for row. Under `all3` the layout finishes, but table 5 is still too wide in the browser (579 px against 567). A report rule on the cells above chef's, at a 1.6 line height (`cellrule`), lays out but the estimate cannot read it. The one row within ten lines of the page that chef did not split printed exactly as measured alone.

What the handler does not see: rules paged.js sets aside while it reads the stylesheets (selectors with `+` or `-of-type`, re-inserted after the hook), rules for a page box, and a rule on an ancestor's id or on the table's place among its siblings (`:first-child`). The probes ran on one machine, one Chrome and one paged.js, with one font other than Helvetica (Georgia) and the eight tables of `probe_row_height.R`; a layout not finished after 120 s is recorded as hung, one run each, and `all3` has no printed rows.

The handler's two other steps, moving a table whole and starting a resumed or first-on-page overflow after a row that fits alone, are in [table-paged-breaks.md](table-paged-breaks.md).
