# Findings: Probe: can chf_kable() fit tables from the browser's layout in the paged PDF, and warn in the knit? (#47)

## Issue context

**If we do this:** we learn whether chef can fit a table in the paged PDF from the layout the browser really prints, instead of an estimate in R, and we get a harness that renders a test book under any typography and compares the two. **If we never do:** chef's fit stays an estimate that assumes Helvetica, a 1.3 line height and a letter page. A report that restyles any of these can warn for a table that fits, miss one that does not, or hang the print on a row taller than a page (#40). The type scale (#46) and the line-height option (#45) are then judged by eye alone.

This issue is the **probe only**. It touches no package code. The implementation is filed as its own issue once the probe reports, so it starts from the answers below rather than guessing them.

## Background

chef decides at knit time, in R, which tables are too wide and which rows are too tall (`chf_kable_fit()`). It measures words with Helvetica's metrics on a PDF device (`chf_text_px()`) and assumes the line height, the browser's cell padding and the text block's size. chef already ships a paged.js handler (#34). A `beforeParsed` hook runs before paged.js cuts anything into pages, so a handler could lay each `chf_kable()` table out offscreen at the text block's width, under the document's own stylesheets, read its real minimum width and row heights, and set `chf-kable-split` and the word-break class from those numbers.

## Questions

- Can a `beforeParsed` handler lay out a table offscreen under the document's stylesheets, and read the width and height of the `@page` content box, before chunking?
- Can a warning from the handler still name the table in the knit? Read from `pagedown:::print_page()` (pagedown 0.24, 2026-11-20): `chrome_print()` turns an uncaught exception in the page (`Runtime.exceptionThrown`) into an R warning and handles no console event, so a `console.warn()` never reaches R. Left to test: an exception thrown after layout, from a deferred callback, arriving as an R warning without breaking the print. If it cannot, a warning path needs a change to pagedown, described on our fork first.
- Do the browser's measurements match the R estimate on the test table at chef's default typography? Where do they part when a test book sets another font, a 1.6 line height and A4?

## Done when

- [ ] `research/table-engine/probe_browser_fit.R` (with its handler script) renders a test book under a given font, line height and page size, and writes the browser's table widths and row heights beside chef's estimate for each table and row.
- [ ] Each question above has a measured answer in `research/table-engine.md`, with the versions it was measured on.
- [ ] The implementation issue is filed from those answers, and it says whether #45 is still needed. If no warning can reach R, it carries the plan-gate choice between accuracy in the PDF and a warning in the knit.

## Order

First. It touches no package code, so it runs beside #41, #43 and #44. After it: #45 if the answers still call for it, then #46, then the implementation issue. The harness is how #46 judges candidate scales on fit as well as looks.

## Probe findings (2026-11-20)

- chromote waits on a private event loop, so a `servr` server in the same R process never answers
  it: the probe serves the book from a separate `Rscript` (processx). `chrome_print()` is fine with
  its in-process server because it runs on the global loop.
- `Paged.version` is undefined in paged.js 0.1.43; the version is read from the licence line.
- In the pages, every table lays out at the text block's width, and a row split across pages is laid
  out in paged.js's overflow columns side by side, which widens the table's box there (1,405 px for
  table 5 in a superseded run, before the read-back skipped such pages; not in the committed CSV):
  the printed width is read only from pages with no split piece.
- `all3` hang isolated: table 7 alone hangs; tables 1–6 and 8 together, and table 5 alone, lay out.
- Every print of a chef table already raises kePrint's `$ is not defined` once, through the same
  `Runtime.exceptionThrown` channel the handler's warnings use (counted after code-check round 1:
  one per print in each of the seven warn runs).
- Filed #48 (implementation); commented on #47 and #45.
