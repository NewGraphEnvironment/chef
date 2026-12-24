## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Percent-encode a URL at construction, not at consumption" and "Documentation Staleness". The other headings under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs` were read from the index only.
- `code-check-r.md`: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "Long non-ASCII text makes base R extraction crawl" (first part). The rest were read from the index only.
- `code-check-shell.md`: none (the diff changes nothing that runs in a shell).
- `code-check-spatial.md`: none.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `NEWS.md:3` (also `R/chf_lt.R:54` and `:209`, `man/chf_lt.Rd:96`, `research/table-functions.md:34` twice, `planning/active/task_plan.md:5` and `:71`): the text says the broken icons, the search icon among them, show as grey squares. The search icon does not: it is missing.
  - Measured with chef 0.4.3 installed (no rewrite), rendered self-contained and opened in headless Chrome: the download button and each funnel draw as grey squares, but `input.lti-search` has computed `background-image: none` and no mask, and its box shows only the placeholder text, with no square. The same page rendered from the branch shows a magnifier there.
  - Why: the funnel is a `mask` over a filled button, so losing the URL leaves the fill. The search icon is the `background` of a text input, so losing the URL leaves nothing.
  - Effect: the NEWS line ("its filter, search and download icons, which showed as grey squares") tells a reader something that did not happen, and a report author looking for a grey square in the search box finds none. Wording such as "filter and download icons showed as grey squares and the search icon was missing" matches the measurement; the roxygen bullet, the code comment and the research note need the same change.
  - **Rule:** none

Looked at and not raised:

- `planning/active/task_plan.md` test (2) says the second table "still holds `lt-wrap`"; the test asserts `data-chf-freeze`, and `findings.md` records why.

Checked on a clone (lt 1.0), with nothing further found:

- Locales (UTF-8, C, ISO8859-1): for UTF-8, unmarked, latin1-marked and invalid bytes in a cell, the output with the rewrite holds the same cell bytes, or raises the same error, as with the rewrite replaced by identity.
- A URL holding CRLF is encoded and keeps its line break. lt reads its CSS with `xfun::read_utf8()`.
- `lt::render_lt()` does not call chef's `knit_print()` and runs no pandoc step.
- lt's five URLs hold 6 to 18 escaped quotes each, as `findings.md` says.
- The pkgdown, knit cache and child document paths were not rendered in this round.
- Added lines searched for home paths, host names and private repository names: none found.
