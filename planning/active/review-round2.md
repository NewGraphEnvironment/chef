# Code-check round 2: #55 branch (`git diff 7c7f4c1...HEAD`, excluding planning/ and the results CSV)

## Checklist read

- **code-check.md:** read the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), plus "An assertion that matches an interpolated value cannot see the claim around it". 23 of 38 not read.
- **code-check-r.md:** read "One very long table cell hangs paged.js, and it presents as a Chrome timeout"; "Tests that silently do not run"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`tryCatch(warning = )` DISCARDS the value the expression produced". 125 of 130 not read.
- **code-check-shell.md:** none read (the diff has no shell). 73 of 73 not read.
- **code-check-spatial.md:** none read (nothing spatial). 96 of 96 not read.

## Findings

- **[severity: bug]** inst/chf_kable/chf_kable.js:246-257 (`floorCells`): the JS finds R's floor by reading the min-width of the **first cell of the first header row** (`rFloor`). Two kinds of table have no R floor there:
  - a table with no header row (`chf_kable(..., col.names = NULL)`; knitr writes no `<thead>`);
  - a table piped into `kableExtra::add_header_above()` after `chf_kable()`, whose new top row R never floored.

  In both, `rFloor` is `""`. So when R wrapped the table and its floor does not fit in the browser, the body cells carrying R's floor are never narrowed: they are skipped in the measuring copies and again in `apply()`. The bisection then ends at a floor of 0 that changed nothing. The browser still throws its warning, which claims the words "may break mid-word to fit". But the table keeps R's floors and prints past the right margin.

  Measured on a copy of HEAD with the test helper: the 13-column table, first 20 rows at 9 px, `options(chef.width_paged = 350)` (so R wraps), and `@page { size: 4in 11in; margin: 10mm; }` (a 308 px block). The right edge printed at 259 pt with the plain header (limit 259.7). It printed at **266 pt** both with `col.names = NULL` and with `|> kableExtra::add_header_above(c(' ' = 1, 'Group' = 12))`, and each print raised the "may break mid-word to fit" warning.

  This is exactly the case the handler exists for: R's floor fits R's estimate and not the browser. A row too wide printing past the margin is one of the two failures CLAUDE.md names. Identify R's floor some other way than the first header cell, or have it stand for every cell R floored: for example, a marker attribute written beside R's min-width, or the min-width most header and body cells share.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: fragile]** inst/chf_kable/chf_kable.js:397-399 and 407-409: when the browser check fails, it reports only through `console.warn`. A throw in `textBlock()` (for example, "no text block from paged.js" or a missing `--pagedjs-margin-*`) or in `fitOf()` for one table goes there. `pagedown::chrome_print()` never relays console messages: `print_page()` handles `Runtime.exceptionThrown`, not `Runtime.consoleAPICalled` (checked in pagedown's `print_page` source).

  So in R, "the check could not run" looks exactly like "the check found nothing". The print goes ahead on R's estimate alone, which is the state #40 and #48 exist to stop: a header too wide or a row too tall kept whole hangs the print. The channel that reaches R already exists (`setTimeout(() => { throw ... })`, used in `apply()`). Sending the failure through it would still not stop paged.js.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked and not findings (for the record)

- paged.js 0.1.43 awaits `beforeParsed`: `Hook.trigger` returns `Promise.all` and `Chunker.flow` awaits it. Its own `loadFonts()` runs after `afterParsed`, so loading the fonts first is needed. pagedown's own `beforeParsed` handlers (hooks.js) are all synchronous, so they run before the handler's first `await`.
- Page variables: `--pagedjs-pagebox-width/height` are written per page rule by `addDimensions`, without bleed and swapped for landscape. Margin and padding variables are written per page rule (`.pagedjs_page`, then `_left`, `_right`, `_first`, and named rules, inserted in that order). Named selectors are `.pagedjs_page.pagedjs_named_page.pagedjs_<n>_page[.pagedjs_<n>_first_page]`, which the `namedPages()` regex matches. `area.style.columnWidth = Math.round(width)` gives one column as wide as the area, so the rounding does not narrow the block.
- The round-1 fixes hold:
  - widths and floors use every tbody (`everyRow`) on the source and on the copies;
  - each copy sits straight in the ancestor copies;
  - an `@page` padding is subtracted and a border is not, and the test pins that decision.
- A measured difference, not filed as a finding: paged.js's `.pagedjs_pagebox * { box-sizing: border-box }` reaches every printed cell, but not the offscreen copies, which are content-box. Measured in a print: a floored cell (`min-width: 19.62px`) is `border-box` in the page and `content-box` offscreen, with a minimum of 21.6 px offscreen against 20.4 px in the page. So the browser check over-counts each cell with an explicit min-width by its padding (2 px). For width that errs toward marking: a table within about 2 px per min-width column of fitting can be marked too wide. For height, a min-width column holding the row's tallest cell is slightly narrower in print than measured. The 3-line margin covers that at these sizes.

/Users/airvine/Projects/repo/chef/planning/active/review-round2.md

## Triage (session)

- Bug (R's floor found from the first header cell): real. Not inside a round 1 fix; inside the plan review's G1 fix. R now writes its floor on every table tag (`data-chf-floor`) and the handler reads it there; a test prints round 2's case (no header, R wrapped for 350 px, a 308 px page).
- Fragile (a failed check only in the console): real. A failure now warns in R through the same `setTimeout` throw, saying the table prints as chf_kable() marked it.
- Not filed (border-box vs content-box min-width): errs toward marking; accepted, noted.
- Verified by mutation, 2026-11-23: the header-based floor lookup restored turns the new test red (1 failed); a throw in the measure now arrives in R as `chef: chf_kable.js could not measure "Table 1.1: …", which prints as chf_kable() marked it: Error: mutation …`, and every id prints.
