# Code-check review, round 3 (#8, chf_dt)

Reviewed 2026-11-13 against `branch3.diff` (branch `8-chf-dt-the-interactive-table-on-dt-repla`
vs merge-base with `origin/scaffold`, HEAD `c96c7f5`). R 4.5.2, DT 0.34.0, htmlwidgets 1.6.4,
htmltools 0.5.9, jsonlite 2.0.0. All probes ran with `pkgload::load_all()` on a detached scratch
worktree of HEAD, removed afterwards; the checkout was not edited.

## Checklist read

- `code-check.md`: the prose of all 14 Mechanisms H3s (A guard that fails toward pass; A fixture
  that cannot reach the failure mode; A proxy is not the property; Verification that reads its own
  output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that
  share a harness; Restore the bug and prove the guard fires; A shared working tree, and what
  generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three
  different things; The probe is broken before the world is; Written data outlives the fix;
  Serialization loses meaning silently; One fact derived twice). 24 of 38 headings not read
  (stand-alone, security and spreadsheet rules: none touch this diff).
- `code-check-r.md`: A library call that dispatches on a global option is not a pure function;
  Verify a float-formatting fix in its consumer, not through `as.numeric()`; `sprintf("%g", x)`
  writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names; jsonlite
  writes an empty name as the element's position; Tests that silently do not run; Under `R CMD
  check`, tests run from a temp dir against the INSTALLED package; A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; Base name shadowing in formal
  args; One very long table cell hangs paged.js, and it presents as a Chrome timeout. 112 of 121
  not read.
- `code-check-shell.md`: index only; 71 of 71 full sections not read (the diff has no shell).
- `code-check-spatial.md`: index only; 94 of 94 full sections not read (no spatial code).

## The mechanism

Both earlier defects share one assumption: **that turning an R number into text is a pure
function.** It is not. Every route through R's printing machinery, `format()`, `as.character()`,
`paste0()`, `c()` coercing a double into a character vector, and htmltools rendering a numeric tag
attribute (it calls `as.character()`), reads the session's `OutDec`, and `as.character()` /
`paste0()` also read `scipen` (`format()` reads `digits` too). `sprintf()` and jsonlite's C
serializer read none of them. So any number that reaches the page through R's printing path, rather
than through `sprintf()` or the widget's JSON, changes with whatever the caller set. This is
code-check-r.md "A library call that dispatches on a global option is not a pure function", whose
body already names `paste0("B", r)` under `scipen = -5` and `OutDec`.

## Every place in this diff the mechanism reaches

Measured by building the widget under each option and diffing `htmlwidgets:::toJSON(w$x)` against
the default session (options tried: `OutDec = ","`; `digits = 3`; `scipen = 999`; `scipen = -5`;
`shiny.json.digits = 3`; `OutDec = ",", digits = 2`), on a frame with a fractional double, an
integer, a factor, a Date and a POSIXct column.

| # | value written | route | verdict |
|---|---|---|---|
| 1 | `font_size` number -> `"<n>px"` | `sprintf("%.15g")` | safe: reads no option (only `LC_NUMERIC`, unsupported) |
| 2 | `font_size` string | verbatim after `trimws()` and the `^[A-Za-z0-9.%-]+$` check | safe; cannot close the JS quote (newline and non-ASCII also refused) |
| 3 | `initComplete` JS text | `paste0()` of strings only | safe |
| 4 | **`lengthMenu` labels `c(5, 10, 25, 50, "All")`** | **`c()` coerces the doubles with `as.character()`** | **not safe: `scipen <= -4` gives `"1e+01"`, `"5e+01"` (finding 1)** |
| 5 | `lengthMenu` values, `pageLength`, `fixedColumns$leftColumns`, `scrollX`, `colReorder` | widget JSON (jsonlite) | safe: no diff under any option tried |
| 6 | `col_align`, `class`, `filter`, `extensions`, `dom`, `buttons` | strings into JSON / container HTML | safe |
| 7 | data cells | widget JSON (jsonlite) | safe: `1.25`, `10.5` unchanged under `OutDec = ","` |
| 8 | **filter row `data-min` / `data-max` on numeric columns** | **DT `columnFilterRow()` -> htmltools tag attribute -> `as.character()`** | **not safe: `OutDec = ","` writes `data-min="1,25"` (finding 2)** |
| 9 | filter row `data-min` / `data-max` on Date / POSIXct | same route; values are whole milliseconds | safe for `OutDec`; `scipen` gives `1.5778368e+12`, which JS `+` parses |
| 10 | filter row `opacity: 1` | DT `paste0()` | `scipen <= -5` gives `1e+00`, a valid CSS number; safe |
| 11 | factor / logical filter options | DT `jsonlite::toJSON(as.character(levels))` | safe (strings) |
| 12 | `caption` and other `...` strings | DT | safe |
| 13 | default `font_size` | `chf_font()` -> `getOption("chef.font_*")`, `chf_output()` -> knitr option, `shiny::isRunning()` | session-dependent by design and documented; not a defect |

`shiny.json.digits` (read by htmlwidgets' `toJSON2()`) is also a session option on rows 5 and 7; it
changed nothing at 3 digits on these values and is something a caller sets on purpose.

## Findings

- **[severity: fragile]** R/chf_dt.R:77 (`lengthMenu = list(c(5, 10, 25, 50, -1), c(5, 10, 25, 50, "All"))`)
  — the second vector is built by `c()` coercing doubles to character, which goes through
  `as.character()` and so reads `scipen`. Measured: `scipen = -4` gives labels
  `5 1e+01 25 5e+01 All`; `scipen = -5` gives `5e+00 1e+01 25 5e+01 All` (with `OutDec = ","`
  as well, `2,5e+01`). These are the labels a reader sees in the rows-per-page menu. The values
  vector is numeric and goes through jsonlite, so paging still works; the damage is display only,
  and negative `scipen` is rare. This is chef's own code, inherited verbatim from `my_dt_table()`,
  and it is the one place in the diff's own lines the mechanism still reaches. Fix: write the
  labels as literals, `c("5", "10", "25", "50", "All")`; the existing test already expects exactly
  that.
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

- **[severity: fragile]** R/chf_dt.R:67 (`filter = "top"`), defect in DT 0.34.0 `columnFilterRow()`
  — for every non-integer numeric column, DT writes the range slider's bounds as tag attributes
  (`tags$div(\`data-min\` = p$min, \`data-max\` = p$max)`), which htmltools renders with
  `as.character()`. Measured under `options(OutDec = ",")`: `data-min="1,25" data-max="10,5"`
  (default session: `"1.25"`, `"10.5"`). DT's `datatables.js` reads them with
  `var r1 = +$x.data('min')`, and `+"1,25"` is `NaN` in JavaScript; the bundled
  `jquery.nouislider.min.js` then throws `"noUiSlider: 'range' value isn't numeric."`. That throw
  is inside the widget's filter set-up loop, so it is expected to abort the rest of the filter
  initialisation for the table (inferred from the source; not run in a browser). Integer, Date and
  POSIXct columns are unaffected under `OutDec`. The code is DT's, but `chf_dt()` hardwires
  `filter = "top"`, so every `chf_dt()` table with a fractional column reaches it, and it is the same
  shape as #18 (a dependency printing a number with `as.character()`). Two ways to handle it, for
  the caller to choose: (a) per the rule's own remedy, pin the option where chef calls the library,
  `op <- options(OutDec = ".", scipen = 0); on.exit(options(op), add = TRUE)` before
  `DT::datatable()` in `chf_dt()` (verified: under an outer `OutDec = ","`, the pinned call writes
  `data-min="1.25"`; it would also cover finding 1, since `options = list(...)` is evaluated inside
  that call); or (b) treat it as an upstream defect per agent-operations §4 ("Surface upstream
  defects and gaps; do not work around them"): a fork issue labelled `upstream-draft` with the
  reprex `options(OutDec = ","); DT::datatable(data.frame(a = c(1.25, 10.5)), filter = "top")$x$filterHTML`,
  and a note in #18. `OutDec = ","` is unusual for this package's users, so neither blocks #8.
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

## Checked and not findings

- `tools:::.check_packages_used_in_tests(".", testdir = "tests/testthat")` on the worktree: empty
  (`withr`, `bookdown` are in Suggests; `DT` is in Imports).
- research/table-engine.md's "`identical()` to `my_dt_table()`'s": `$x` is identical on the
  bundled table (`identical(a$x, b$x)` TRUE, widget JSON identical); the whole widgets differ only
  in `preRenderHook`, a closure that differs between any two calls. The claim as scoped in
  findings.md (`$x` and `$dependencies`) holds.
- The round-2 fix (`sprintf("%.15g")`) holds under `OutDec`, `digits` and `scipen`; its test cannot
  see `scipen`, but `sprintf()` does not read it, so there is nothing for it to miss.
