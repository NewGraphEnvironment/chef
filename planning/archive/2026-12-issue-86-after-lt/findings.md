# Findings — Backlog move 10: after lt: caption tip, pkgdown as_is, table-engine research (#86)

## Issue context

The move's umbrella, #86 (batches 11–13, issues #81, #82, #84); each issue's own body is the spec for its batch. No comments on #81, #82 or #84; #86 carries only the dispatch claim.

- **#81:** `chf_caption()`'s default `tip_text` ("To view all columns in the table - please click on one of the sort arrows within column headers before scrolling to the right.") was a DT workaround. `research/table-engine/probe_lt_gaps.R` scrolled a 13-column lt table fully right in a 700 px box with no click, last column in view (`results_lt_gaps.csv`). Either a tip true for lt, or `tip_flag = FALSE` by default; `tip_text` and `tip_flag` pass through the staticimports forwarder (#17).
- **#82:** `pkgdown: as_is: true` numbers the site's captions but dropped every htmlwidget's script, so DT's table drew nothing (#44). `chf_lt()` is not an htmlwidget (lt's `knit_print()` writes HTML, CSS and script into the page; chef's frozen-column script rides as `knit_meta`). Done when: built with `as_is: true`, checked on the built page (table draws, filters, frozen columns, numbered captions); if it works `_pkgdown.yml` and the `CLAUDE.md` paragraph change, if not the issue records why.
- **#84:** `research/table-engine.md` is 3,023 words by `research_check.sh` (limit 3,000), grown from move 7's consolidation by #75 and #79. Done when it states the engine choice as it stands, revised in place, `research_check.sh` reads `OK` or the length is explained, and every path citing a section still resolves.

## Measured while planning (2026-12-15)

- `research_check.sh` over `research/`: only `table-engine.md` flagged (`words=3023 sections=0 verified=2026-12-01 FLAG words`); every other research file is under 2,400 words.
- Where the file is cited: `CLAUDE.md` (line ~21), `research/README.md`, `research/table-pdf-sizing.md`, `research/table-functions.md`, `research/table-quarto-typst.md` and `planning/backlog.md`; the sections cited by name are "The web engine after DT" (`table-functions.md`) and `#lt-as-the-engine` (within the file).
- `chf_caption()`'s tip default appears in `R/chf_caption.R`, `man/chf_caption.Rd`, `tests/testthat/test-chf_caption.R` (line 1–12 asserts the default text), `vignettes/chef.Rmd` (line ~100) and `research/table-engine.md` (line ~120); `research/table-engine/probe_lt_gaps.R` states the question it answered.
- #17's body writes the `my_tab_caption()` forwarder as `cat(as.character(chef::chf_caption(caption_text = my_caption, tip_flag = tip_flag, tip_text = tip_text)))`: the forwarder takes the staticimports copy's own defaults, so chef's default would not reach a report that calls it with none.
- **Exploratory as_is build** (scratch copy of the package at `origin/main`, the package installed into a scratch library, `pkgdown::build_article("chef", new_process = FALSE)` with `pkgdown: as_is: true` added to the vignette's YAML, pkgdown 2.2.0, bookdown 0.48, lt 0.5.32, chromote 0.5.1): the build exited 0 and wrote `articles/chef.html` through pkgdown's own template (`--template pkgdown-rmd-template…`), so the site navbar is kept. In headless Chrome (6 s wait): `nav.navbar` present; captions "Table 1: Stream inventory sample sites." and "Table 2: Stream inventory sample sites, …"; 3 `<table>` elements, bodies of 120 and 10 rows; 11 `position: sticky` cells; `chf_lt-0.3.1` and `chef-kable-0.3.1` dependency directories beside the page. **Not measured:** that filters work (my selector found 0 controls and is not a measurement), which cells are frozen (11 sticky cells is one column of 1 header and 10 body rows, so the page's width may freeze one column, not three), and a control page. The 0 for `.chf-frozen` came from a selector that may not match where the script puts the class. Phase 2 measures these. The article has two captioned tables (the `chf_kable()` chunk and the `chf_lt()` chunk), not three lt tables as first written; the `sites` chunk at `vignettes/chef.Rmd:111` is inside a markdown fence.
- The shared R library holds chef 0.1.0 (stale): a pkgdown build from it would render the article with the wrong chef. The exploratory build used a scratch library.

## Phase 2 measurements (#82, 2026-12-15)

`research/table-engine/probe_pkgdown_as_is.R` → `results_pkgdown_as_is.csv`.

- **Verdict: drop `as_is`.** It numbers both captions and lt still draws and filters, but no column freezes: the page loads none of chef's or kableExtra's CSS and scripts (0 tags against 6).
- **Why:** pkgdown 2.2.0's `BS5/templates/content-article.html` wraps `$header-includes$` in `{{^as_is}}`, and pandoc puts every `knit_meta` dependency's tags there. `?build_articles` documents the limit ("must work without any additional CSS or JSS files"), so no upstream report.
- **The parked reading of "11 sticky cells" was wrong:** they are the `chf_kable()` table's 11 header cells, made sticky inline by kableExtra's `scroll_box()`, not a frozen column. lt sticks its own header on the `thead`, so only chef's script makes sticky cells in the lt table (counted by table on both built pages).
- **On the site the table is its own scroll box**, not lt's wrapper (pkgdown's CSS), and at 1200 px it fits, so the probe reads each page at 700 px too and scrolls whichever element overflows.

## Phase 3 measurements (#84, 2026-12-15)

`research_check.sh` on `research/table-engine.md`: 3,023 words (`FLAG words`) before, 2,672 (`OK`) after, under the 2,900 target.

| section | before | after |
|---|---|---|
| title and Verified line | 138 | 131 |
| The answer | 281 | 266 |
| What was rendered | 290 | 251 |
| Results (prose) | 227 | 209 |
| Why each engine | 263 | 259 |
| lt as the engine, with its subsections | 1,492 | 1,282 |
| Limits | 285 | 227 |

Rows exclude heading words, which add 47 to each side of the checker's totals. The results table and every heading are byte-identical. The invocation lists left "Limits" because each row of `results.csv` carries its configuration and `run_utc`.

**Review enumeration (the merged-sentence mechanism).** Rounds 3 and 4 each found a qualifier (who, where measured, which version) that came to cover more, or was lost, where the rewrite merged sentences. After round 4 every sentence of the file that differs from `origin/main`'s (66) was compared with its source, and every old sentence mostly absent from the new file was accounted for; four more were found and fixed beyond the round's three and the lt intro it noted.

## Errors Encountered

| Error | Resolution |
|-------|------------|
