# Code review, round 2: branch `7-chf-kable-the-print-table-on-kableextra` (base 032bd3c, HEAD 83f72fe)

## Checklist read

- **code-check.md**: the prose (not the `|` rows) of all 14 H3s under `## Mechanisms`: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Not read: 24 (Rules that stand alone, Security, Spreadsheets and PDFs; none names a tool or shape this diff uses).
- **code-check-r.md**: read 15 in full: Tests that silently do not run; A `skip_if_not()` skips only its own `test_that()` block; `nzchar(NA)` is TRUE; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; `expect_message(expr, regexp)` checks only the FIRST condition; testthat 3e `expect_message()` returns the condition, not the expression's value; `expect_message(regexp = "...$")` never matches; A `data-raw/` script must load the source tree, not the installed package; Inserting a helper between a roxygen block and its function rebinds `@export`; `tryCatch(warning = )` DISCARDS the value the expression produced; A `function(...)` mock hides arguments the real callee no longer accepts; A duplicate knitr chunk label fails the build; `source()`ing a config into the render environment leaks it into the next render; One very long table cell hangs paged.js, and it presents as a Chrome timeout. Not read: 104.
- **code-check-shell.md**: read 0 (no shell in the diff). Not read: 71.
- **code-check-spatial.md**: read 0 (no spatial code). Not read: 94.

## Clean

No issues found.

## Probes run (all against the source tree via `load_all()`, nothing in the repo edited)

- **Round-1 fix 1 (caption message).** `isTRUE(nzchar(.)) && !anyNA(.)` handles NULL, "", NA and length-0/length>1 captions without erroring. The new test would go red on the old line: NULL errors in `if()`, and NA gives `"NA"` in the message, which does not match `for a table in`.
- **Same assumption one axis over, captions.** knitr 1.52 `kable_caption()`: in a bookdown knit an empty caption becomes `(\#tab:<label>)` (an empty numbered caption) in both `chf_kable()` and an fpr-style pipe call. Byte-identical captions in both for `""` and NULL. For `NA`, `chf_kable()` prints the caption `NA` with no label and fpr prints label + `NA`. Neither is a usable input, and no report call passes it.
- **HTML escaping parity.** A caption and a cell holding `<i>`, `&` and `\@ref()` come out escaped identically in `chf_kable()` and the fpr pipe-plus-`kable_styling()` path. NEWS's claim that `escape = FALSE` now passes HTML through holds (chf TRUE, fpr-style FALSE).
- **A caller's `format` in `...`.** `format = "pipe"` and `"latex"` both still run with the merged `table.attr`; `"simple"`/`"rst"` warn from kableExtra, as they would in fpr. No report repo passes `format`, `table.attr`, `label` or `caption` through `fpr_kable()` (grep across the local report checkouts).
- **`opts_knit` restore in the bookdown-label unit test.** `opts_knit$get(c(a, b))` for unset options returns a named list of NULLs and `set()` of it restores them. Nothing leaks into later tests.
- **bookdown `new_session: yes`.** bookdown 0.47's `render_new_session()` collects each chapter's `knit_meta` and passes it to the final render, so the stylesheet still arrives when chapters are knit in separate sessions.
- **`ids_missing()` masking.** No stream crossing id in the bundled table appears as a word in another row's cells, so another row's text cannot satisfy a missing id.
- **Suite.** `NOT_CRAN=true devtools::test(filter = "chf_kable|chf_font")`: 53 expectations, 0 failed, 0 errors, 1 skip (#13), with the print render running (2026-11-13 18:27 UTC).

## Notes (not failures)

- `table.attr = "class='mine'"` (single-quoted) loses `mine`, and a `table.attr` containing `data-class="..."` takes the `chf-kable` prefix into the wrong attribute, so the rows-whole rule would not apply. Both are contrived inputs that no report passes, and fpr dropped `table.attr` in a knit anyway.
