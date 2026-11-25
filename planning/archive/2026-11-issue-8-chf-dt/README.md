## Outcome

Added `chf_dt()`, the interactive table on DT for the web book and Shiny. It replaces
`my_dt_table()` from staticimports and takes its arguments, by name and in order, less
`style_input`, which the body never read. At the gate the owner set `font_size` to default to
`chf_font()`, not `"11px"`, so the `chef.font_web` option sizes both tables. A number reads as
pixels. The size is checked before it goes into the `initComplete` JavaScript string, so
nothing a caller passes can close the quote. The plan review found no blocker; its
gate-relevant point was that #8's body still showed `"11px"`, so the body was edited.

Five `/code-check` rounds found two mechanisms:

- **A number turned into text reads session options.** `format()` read `OutDec` and `digits`,
  so 10.5 could reach the CSS as `"10,5px"`; the size is now written with `sprintf()`. The
  rows-per-page labels `c(5, ..., "All")` coerced through `as.character()`, which reads
  `scipen`, so a session could label the menu `"1e+01"`. Both were fixed, each with a test
  shown to fail on the old line. The same defect in `chf_kable()`, through kableExtra, is #18.
  DT's own filter-slider bounds have it too; that is #19, surfaced and not worked around.
- **A claim stated without its scope.** The roxygen promised that the buttons export the
  filtered rows and pointed Shiny at `renderDT()`. Under `renderDT()`'s default server-side
  processing they export only the page on screen, so the doc now gives `server = FALSE`.

The staticimports forwarders wait for chef to go public (staticimports is public), in #17,
which also covers `chf_caption()` (#9).

## Measurement

- **Parity:** `my_dt_table()` from staticimports' `inst/staticexports/ng_reporting.R` against
  `chf_dt()` on the 120-row `inst/testdata/pscis_assessments.csv` (DT 0.34.0, glue 1.8.1,
  `chef.font_web` unset). `$x` and `$dependencies` are `identical()` on 4 calls: the defaults;
  `cols_freeze_left = 0, page_length = 20`; `cols_freeze_left = 1, escape = FALSE`;
  `caption = "Cap"`.
- **Session options:** `format(10.5)` under `OutDec = ","` gave `"10,5"`, and
  `format(12.75)` under `digits = 1` gave `"13"`; `sprintf("%.15g")` gave `"10.5"` and
  `"12.75"`. `c(5, 10, 25, 50, "All")` under `scipen = -5` gave
  `"5e+00" "1e+01" "25" "5e+01" "All"`. `chf_kable(font = 10.5)` under `OutDec = ","` wrote
  `font-size: 10,5px` (#18). DT wrote `data-min="1,25" data-max="10,5"` (#19).
- **Tests:** 134 pass, with 1 skip (`chf_kable()`'s tall row, #13); 0 lints.
  `devtools::check()`: 0 errors, 0 warnings, 1 NOTE ("No news entries found"), which
  `origin/scaffold`'s NEWS.md raises too.
- **Visual:** a gitbook page captured by headless Chrome shows the filter row, the
  rows-per-page menu and three frozen columns.

## Evidence

`planning/archive/2026-11-issue-8-chf-dt/review-*.md`: the plan review and five code-check
rounds, each opening with the checklist headings it read.

Closed by: PR into `scaffold` (see #8)
