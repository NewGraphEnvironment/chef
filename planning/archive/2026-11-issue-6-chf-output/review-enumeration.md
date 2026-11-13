# Code-check enumeration — #6 chf_output()

Round 3 found two defects inside round 1's fix (no test exercised the real version reader;
none reached the `!is.null(old)` arm), so the loop ends on an enumeration, not a quiet round.

**Candidate set:** every condition in `R/chf_output.R`, both functions (10). Each mutated on
the code lines only (roxygen excluded), loaded over both the namespace and `package:chef`,
then `tests/testthat/test-chf_output.R` run with `NOT_CRAN=true`. Baseline 14 of 14 pass.
Produced by `planning/archive/2026-11-issue-6-chf-output/mutate_all.R`, 2026-11-13.

| Mutation | Red tests |
|---|---|
| M1 `is.paged.js` check → `FALSE` | html_paged render; option reads paged; paged before shiny |
| M2 `isTRUE()` → `!is.null()` | option FALSE is not paged |
| M3 drop `knitr.in.progress` | both stop tests (unit and real knit) |
| M4 drop `!is.null(old)` | web knit with no pagedown loaded |
| M5 floor `< "0.20"` | both stop tests |
| M6 floor `<= "0.21"` | current pagedown in a web knit |
| M7 reader returns `NULL` | version reader |
| M8 reader skips `isNamespaceLoaded()` | version reader |
| M9 shiny never | running Shiny app reads shiny |
| M10 final `"web"` → `"shiny"` | 7 tests that expect web |

No condition survives its mutation. A first harness run reported M1 and M2 uncaught: it
mutated the first textual match, which was in the roxygen, not the code. Fixed by mutating
non-roxygen lines only.

Round 3's third finding (a `before_chapter_script` under `new_session: yes` reads "web") is
documented in the roxygen as "call it from a chunk", keeping the issue's "web otherwise".
