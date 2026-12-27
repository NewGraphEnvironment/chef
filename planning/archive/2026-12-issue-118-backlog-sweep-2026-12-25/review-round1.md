# Code check, round 1: backlog sweep 2026-12-25 (#118)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness" under `## Rules that stand alone`; its other standalone, Security and Spreadsheets headings not read (none names a tool or shape this diff uses).
- code-check-r.md: no heading read; the diff adds no R code (planning Markdown only).
- code-check-shell.md: no heading read; the diff adds no shell (the Resume block in `progress.md` is copied prompt text, not a script this diff runs).
- code-check-spatial.md: no heading read; nothing spatial.
- index, diff and changed files read from file.

## What was checked against HEAD (004c725, now c07e7ca after a rewording of the branch history)

- Every backticked path in the two new Touches lines exists: `inst/chf_lt/chf_lt.css`, `inst/chf_lt/chf_lt.js`, `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `tests/testthat/helper-render.R`, `research/table-functions.md`, `NEWS.md`, `DESCRIPTION`.
- Table shape: the new Moves row has 7 cells, its batches cell opens `20, 21:`; both new `## Order` rows have 7 cells and no `|` inside a cell; both sections open with `- [ ] Carried by move 16, #120` and a `**Touches:**` line. A Touches line ending in prose after its paths (batch 21) has precedent in batches 16 and 18.
- Code claims, each against the line it describes:
  - `chf_lt.css`: every rule selects on `.lt-wrap.chf-frozen`; it sets colours, the popovers' `z-index` and the header colour; no `display` or `overflow`.
  - `R/chf_lt.R`: every `lt_css()` call (lines 169, 248-259, 273-275) sets font size, position, z-index, left, font weight or borders; no `display` or `overflow`. Lines 171-173 call `chf_lt_freeze()` for every table under the comment quoted. Lines 31, 93 and 129 document `lt::lt_html()`. `filter = "auto"` and `download = list(formats = "csv")` are passed to lt as is.
  - `chf_lt.js` line 96 reads "k may be 0"; `markAll()` adds `chf-frozen` (line 208) with no return on k = 0.
  - `test-chf_lt.R` lines 54-55 assert `data-chf-freeze` is `0L` with nothing frozen.
  - `helper-render.R`: `render_bs5_page()` renders a plain bslib Bootstrap 5 page; no `main table` rule.
  - `NEWS.md` opens with `# chef 0.4.4`, a released heading.
  - `vignettes/chef.Rmd` prints a `chf_lt()` table; `_pkgdown.yml` sets `bootstrap: 5`.
  - pkgdown 2.2.0 installed; `BS5/assets/pkgdown.scss` lines 300-303 are `main table { display: block; overflow: auto; }`.
- Issue numbers: #12, #36, #115, #116, #118 and #120 all open, and each title matches the work the text gives it. #116's body carries the 293 px / 129 px figures and the `.lt-wrap.chf-frozen > table` selector as quoted; #115's body carries the `<a href='https://example.com'>b</a>` example.
- Upstream lt (3 calls): development `DESCRIPTION` reads `Version: 1.0.3`, NEWS headed 1.1 with the CSV/RTF raw-HTML item and a footnote-markers item; the pull request merged 2026-12-24 that fixes exports changes `inst/www/lt-export.js` and no filter script.
- Line numbers cited in `findings.md` and `review-plan.md` (read at e57c6bd) still hold at HEAD.
- Private text: the added lines searched for home paths, host names, tunnel and port forms, and private repository names; none found.

## Clean

No issues found.
