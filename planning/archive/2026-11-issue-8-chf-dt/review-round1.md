# Code review, round 1: branch 8-chf-dt-the-interactive-table-on-dt-repla against origin/scaffold

## Checklist read

- **code-check.md**: I read the prose of all 14 H3s under `## Mechanisms`, skipping the table rows. I did not read the other 24 headings (Rules that stand alone, Security, Spreadsheets and PDFs); I checked their index lines and none applies to this diff.
- **code-check-r.md**: I read 7 headings: "A library call that dispatches on a global option is not a pure function"; "Tests that silently do not run"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`expect_gt()` and friends take no `info` argument"; "A `glue()` named argument shadows caller variables in the arguments after it"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA". I did not read the other 114.
- **code-check-shell.md**: I read the index only, 0 headings in full. I did not read 71: the diff has no shell code.
- **code-check-spatial.md**: I read the index only, 0 headings in full. I did not read 94: the diff has no spatial code.

## Findings

- **[severity: fragile]** R/chf_dt.R:93 (`chf_css_size()`, `paste0(format(x, scientific = FALSE, trim = TRUE), "px")`): this line turns a number into the CSS size. `format()` follows the session's `OutDec` and `digits` options, so for a fractional size the CSS written into the widget depends on the caller's settings. I ran it on R with DT 0.34.0:
  - `options(OutDec = ",")`: `chf_css_size(10.5)` gives `"10,5px"`. That is not valid CSS, so the browser silently drops the `font-size` rule and the table falls back to the inherited size.
  - `options(digits = 1)`: `10.5` gives `"10px"` and `12.75` gives `"13px"`, so the table gets the wrong size with no warning.
  - Whole-number sizes are unaffected, so the defaults (11 for the web, 9 for the paged PDF) come out right. The risk is a report that sets `chef.font_web = 10.5`, or passes `font_size = 10.5`, in a session that changed one of those options. The test `js(font_size = 10.5)` would turn red only in such a session.
  - `as.character()` is not a fix: under `OutDec = ","` it also gives `"10,5"`. `sprintf("%.15g", x)` gave `"10.5"` under both options.
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

These suspicions turned out not to be problems:

- **A sixth positional argument.** `chf_dt(d, 0, 20, "dt-center", "11px", "bootstrap")` goes to DT's `callback` and stops with "The 'callback' argument only accept a value returned from JS()".
- **`style_input` by name.** It stops with "unused argument". Both fail loudly, not silently.
- **The `font_size` regex.** In en_US.UTF-8 it refuses accented letters and U+2028, so nothing passed it can close the quoted JavaScript string.
- **`info =` on `expect_error()`.** testthat's `expect_error()` takes `info`.
- **Packages the tests call.** `withr` and `bookdown` are in Suggests, and DT is in Imports.
- **Planning files.** `planning/` and `research/` are in `.Rbuildignore`, so they stay out of the built package.
