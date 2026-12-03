# Plan review for #88 (Plan agent, 2026-12-03), with verdicts

| finding | verdict |
|---|---|
| B1 `rows_split()` hard-codes PSCIS text columns (helper-render.R:224) and vignette_paged.R:58 reads `stream crossing id` | Confirmed. `ids_missing()`, `rows_split()` and `ids_printed()` gain `id` and `cols_text` arguments with PSCIS defaults; vignette_paged.R passes FISS's |
| B2 `render_chf_kable()` hard-codes the PSCIS caption and intro sentence, so the figures would print "PSCIS stream crossing assessments" | Confirmed. `caption` and `intro_text` arguments with the PSCIS defaults the tests match |
| B3 chef.Rmd `stopifnot(n_pages == 14)` is the PSCIS page count | Confirmed; set from the new provenance, committed with the PNGs |
| G1 nothing checks the FISS rows fit a page at 9 px | Taken: test-testdata.R checks `chf_kable()` in paged output is quiet at 9 px and warns at 12 |
| G2 chf_caption.R examples say "Stream crossings assessed in 2019." | Declined: they read no data; the caption is an illustration, not the bundled table |
| O1 examples broken between Phase 1 and 3 | Holds; nothing is pushed until the PR |
| O2 the `pscis` grep cannot be empty (NEWS, data-raw comments) | Taken: the grep runs with an allowlist (NEWS.md, data-raw/testdata_fiss.R, tests/, research/, planning/) |
| O3 vignette_paged.R needs a clean tree | Holds; Phase 4 commits first |
| O4 no baseline recorded | Disproved: the baseline ran on 4a5064f before any edit to a file the tests read: `[ FAIL 0 \| WARN 13 \| SKIP 1 \| PASS 925 ]`; Phase 1 ran in a worktree of its commit |
| A4 `system.file()` from vignette_paged.R works only through pkgload's shim | Taken: vignette_paged.R reads `inst/testdata/fiss_sample_sites.csv` by path, and `read_fiss()` lives there, not in the helper |
| A6 the test must measure as the build does | Already so (lower-case names, `[["page"]]`) |
| AC1 the note's "about 11 px" is wrong (605 px at 11 px) | Disproved for the measure the note uses: the 9.75 px it replaces is the header with the widest row (research/table-pdf-sizing.md, "Type scale"), which for FISS is 582.8 px at 11 px and crosses 589 at 11.13 px; the 605 is the whole table. Taken: the test pins the bound, fits at 11 px and not at 11.5 |
| AC2 provenance cannot tell PSCIS figures from FISS ones (both 120 rows) | Taken: provenance records the column count, and chef.Rmd checks it |
| AC3 grep `pscis\|crossing\|assessment` | Taken, with the allowlist above |
| AC4 read the caption in the PNG | Taken in Phase 4's check |
