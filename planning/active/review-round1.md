## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Percent-encode a URL at construction, not at consumption", "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it" (first part). The other 21 headings were not read.
- `code-check-r.md`: 19 headings, some only in their first part: tests that silently do not run; testthat error vs failed; `skip_if_not()` scope; `expect_gt()` and `info`; undeclared `pkg::` in a test; tests against the installed package; chromote event loop; helper between roxygen and function; long non-ASCII extraction; `\<` `\>`; lintr against the installed package; regenerated binaries; `vapply(USE.NAMES = FALSE)`; zero-length `paste()`; global-option dispatch; `source()` leak; `modifyList()`; `function(...)` mock; `cli` styles. The other 118 were not read.
- `code-check-shell.md`: none of 77 (the diff changes nothing that runs in a shell).
- `code-check-spatial.md`: none of 103.
- index, diff and changed files read from file

## Clean

No issues found.

Run on a copy of the tree (lt 1.0, knitr 1.52, rmarkdown 2.32, pandoc 3.9.0.2):

- Suite: 198 tests, 0 failed, 0 errors, 1 skipped. `lintr::lint_package()`: no lints on the branch.
- With chef 0.4.3 installed (no rewrite), `html_document`, `bookdown::html_document2` and `bookdown::html_vignette2` mangle all five URLs, and `bookdown::gitbook` leaves all five intact, as the research note says.
- lt's assets hold five SVG data URLs, all in `lt-interactive.css`, with no raw `%`, `#` or `'`.
- The alternation pattern overflows on the test's long URL and the unrolled one does not. The unrolled limits in `findings.md` reproduce.
- A table cell holding the same `url("data:image/svg+xml,` text is left alone, because the JSON spec escapes its quote.
- A custom CSS file given by absolute path is inlined and encoded. One given by relative path is linked, and pandoc embeds it whole without rewriting its quotes.
- Added lines searched for home paths, host names and private repository references: none found.

Noted, not raised: `findings.md` says lt's icons hold "about 20" escapes each; they hold 6, 14, 14, 18 and 18. The conclusion drawn from it (far below the limit) holds.
