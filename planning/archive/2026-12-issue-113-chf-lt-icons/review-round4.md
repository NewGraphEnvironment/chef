## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Percent-encode a URL at construction, not at consumption", "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it". The other 21 headings were read from the index only.
- `code-check-r.md`: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`nzchar(NA)` is TRUE", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "chromote waits on a private event loop", "`stats::aggregate()` has three separate silent behaviours", "Long non-ASCII text makes base R extraction crawl", "A `pkg::` call in a test", "`utils::URLencode()` returns its input unchanged", "knitr and pandoc rewrite a caption". The other 126 were read from the index only.
- `code-check-shell.md`: none of 77 (the diff changes nothing that runs in a shell).
- `code-check-spatial.md`: none of 103.
- index, diff and changed files read from file

## Clean

No issues found.

Checked in this round (lt 1.0):

- `tests/testthat/test-chf_lt.R` on a copy of the tree: 37 tests, 0 failed, 0 errors, 0 skipped, the browser test included.
- The regex limits written in `findings.md`, the code comment and the test comment reproduce: the unrolled pattern matches 1e7 plain characters and 1e5 escaped quotes and errors at 5e5; the alternation form errors on long plain text; the fully possessive form errors at 1e6 plain characters.
- lt's stylesheet holds five icon URLs (search, column menu, download, funnel, funnel-off).
- `stringi` is in `Imports`.
- Added lines searched for home paths, host names and private repository references: none found.

Noted, not raised: the "Limits" sentence in `research/table-functions.md` names only the `lt::lt_interactive()` table as keeping broken icons. The roxygen bullet says the icons stay broken, which covers the `chf_lt()` tables after it too. The research sentence is true, only narrower.
