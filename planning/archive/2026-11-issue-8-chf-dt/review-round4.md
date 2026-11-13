# Code-check round 4 (#8)

Reviewed 2026-11-13 against `branch4.diff` (branch `8-chf-dt-the-interactive-table-on-dt-repla`
vs merge-base with `origin/scaffold`, HEAD `973053a`). R 4.5.2, DT 0.34.0. All probes ran with
`pkgload::load_all()` in a detached scratch worktree of HEAD, removed afterwards. The checkout was
not edited apart from this file.

## Checklist read

- `code-check.md`: the prose of all 14 Mechanisms H3s (A guard that fails toward pass; A fixture
  that cannot reach the failure mode; A proxy is not the property; Verification that reads its own
  output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that
  share a harness; Restore the bug and prove the guard fires; A shared working tree, and what
  generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three
  different things; The probe is broken before the world is; Written data outlives the fix;
  Serialization loses meaning silently; One fact derived twice), plus "An assertion that matches an
  interpolated value cannot see the claim around it". 23 of 38 headings not read (the other
  stand-alone, security and spreadsheet rules: their index lines do not touch this diff).
- `code-check-r.md`: A library call that dispatches on a global option is not a pure function;
  Tests that silently do not run; Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if
  `pkg` is undeclared; Verify a float-formatting fix in its consumer, not through `as.numeric()`;
  testthat counts an uncaught error under `error`, not `failed`; `expect_gt()` and friends take no
  `info` argument; One very long table cell hangs paged.js, and it presents as a Chrome timeout;
  `$` on a list partial-matches, so a longer sibling key answers for a missing one. 112 of 121 not
  read.
- `code-check-shell.md`: index only; 71 of 71 full sections not read (the diff has no shell).
- `code-check-spatial.md`: index only; 94 of 94 full sections not read (no spatial code).

## The last commit's fix (lengthMenu labels)

- **The premise holds.** In R 4.5.2, `c(5, 10, 25, 50, "All")` gives `5 10 25 50 All` at
  `scipen = 0` and `-3`, `5 1e+01 25 5e+01 All` at `-4`, and `5e+00 1e+01 25 5e+01 All` at `-5`.
  The code comment is accurate.
- **The new test can fail.** With the exact `HEAD~1` line restored in the scratch worktree,
  `test-chf_dt.R` reported one failure, in "the rows-per-page menu reads the same whatever scipen
  says", and no errors. At HEAD it reported 11 blocks with 0 failed, 0 errors and 0 skipped
  (`NOT_CRAN=true`).
- **Parity with `my_dt_table()` is unchanged under default options.** At `scipen = 0` the old
  coercion gives exactly `c("5", "10", "25", "50", "All")`, so the research note's claim that the
  widget is `identical()` to `my_dt_table()`'s on the reports' calls still holds.

## Outside the mechanism

- Tests: each one asserts what its name says. The refusal loop, the font-size tests and the knit
  test can all fail (the knit test reads the `dt-ext-*` library paths from the rendered page). The
  `"font_size"` and `"options"` regexps match the only errors those calls can raise.
- DESCRIPTION/NAMESPACE: `DT` is in Imports and `chf_dt` is exported.
  `tools:::.check_packages_used_in_tests()` on the tree finds nothing undeclared (`withr` and
  `bookdown` are in Suggests).
- NEWS and research text match the code (the `chf_font()` default, a number read as pixels, the
  arguments less `style_input`).

## Findings

- **[severity: fragile]** R/chf_dt.R:9 and :20 (roxygen; man/chf_dt.Rd) — the docs say the
  buttons "export the rows the filters leave" and tell a Shiny app to "return the table from
  [DT::renderDT()]". `renderDT()` defaults to `server = TRUE`. DT's own help for that argument
  says the browser then "requests a page at a time". The Buttons extension exports only rows the
  browser holds: its `exportData` takes `rows({search: "applied", order: "applied"})`, read from
  DT 0.34.0's bundled `dataTables.buttons.min.js`. So in a Shiny app that follows the doc as
  written, Excel and CSV export only the page on screen (10 rows by default), not the filtered
  set, and nothing tells the reader the file is short. In the web book (client-side) the sentence
  is true. `my_dt_table()` behaves the same, so this is not a regression, but the new roxygen
  states the opposite for Shiny. Either say `DT::renderDT(..., server = FALSE)` for a Shiny table
  whose export must be complete, or say that with server-side processing the buttons export only
  the current page. Not run in a browser: this rests on DT's documented server-side model and the
  bundled Buttons source.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (its rule that
    terminating means enumerating every claim a diff makes about the behaviour of a second
    function or an external system, and executing each).

No other issues found. The last commit's fix is correct and its test is proven to fire.
