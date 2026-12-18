# Plan review for #94

Blockers raised: 3
Owner forks: 0

A Plan agent read the plan against #94, #89, section 14 of `planning/backlog.md` and the code on
2026-12-17, before the baseline commit. Each finding was probed by the planning session before it was folded in, bar those marked "read", which the code or the plan's own text settles.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | Stopping on one missing id turns a real split into an error | Confirmed: ids 18535 and 19283 are missing from the example table's print with rows allowed to break. Folded: stop only when no id prints. |
| 2 | Blocker | The caption probe needs more than a comment | Confirmed: `two_piece` has 20 of 20 ids missing and `row1_tall_unmarked` at 0 paragraphs has no closing sentence, in both committed result files. Folded: a `tryCatch()` in the probe. |
| 3 | Blocker | The prototype errors on a table that fits one page | Confirmed: "result would be too long a vector". Folded: the loop's condition, the cut on the first page, a test. |
| 4 | Gap | pandoc's quotes and dashes would flag a whole table | Confirmed: NFKC leaves them, and neither test table holds one. Folded: a folding function and its test. |
| 5 | Gap | NFKC must come before white space is removed | Confirmed on "e.g." with a no-break space. Folded. |
| 6 | Gap | `row.names = FALSE` is not `chf_kable()`'s call | Read. Folded: the default. |
| 7 | Gap | A failure on CI would say only "1 is not 0" | Read. Folded: a `message()` with the pages and characters. |
| 8 | Gap | The doctored tests are loosely worded | Read: the header word and digit were added, not moved, in the measurement. Folded: each case defined, at every boundary. |
| 9 | Acceptance | The stops have no test | Read. Folded: two `expect_error()` cases. |
| 10 | Acceptance | Running the example table's build overwrites the committed CSV | Read. Folded: do not run it; three checks instead. |
| 11 | Gap | Option a leaves defaults and comments behind | Read. Folded: each named. |
| 12 | Ordering | Phase 1 would leave the figures' script broken | Read. Folded: that edit moved into Phase 1; commit before the run. |
| 13 | Assumption | What an unbalanced first page adds to the count | Read. Folded: plus 1. |
| 14 | Acceptance | The CI check was not concrete | Read. Folded: the new tests are not among the skips. |

Found sound by the review: the balance at all 24 boundaries, the split prints, the first page's
single height, the planted lines, the band above the first id, NA cells and numbers, and the
figures (the scratch print's pages gave the committed PNGs' bytes). Not checked by either of us: a
real Linux print, and a print whose table ends exactly at a page's foot.

The open decision was in the plan before the review, which agreed it belongs at the gate and with
its recommended answer.

## Files the plan names

tests/testthat/helper-render.R
tests/testthat/test-chf_kable.R
data-raw/testdata_fiss.R
data-raw/vignette_paged.R
research/table-engine/probe_caption_low.R
R/chf_kable.R
planning/backlog.md
inst/testdata/fiss_sample_sites.csv
inst/testdata/README.md
vignettes/chef.Rmd
vignettes/figures/paged-1.png
vignettes/figures/paged-2.png
vignettes/figures/paged-provenance.dcf
man/figures/README-paged.png
