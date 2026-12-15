# Plan review of #92 (backlog sweep 2026-12-15), 2026-12-15

Blockers raised: 0
Owner forks: 1

A Plan-type reviewer read the plan, `findings.md`, `planning/backlog.md`, #68, #89, #56 and the files batch 14 names. Each finding was probed before it was folded in or declined.

## Findings and verdicts

1. **Gap, batch 14 Touches.** Dropping `rows_split_blind()` re-picks the example table: `data-raw/testdata_fiss.R` reads the catalogue live (`bcdata::bcdc_query_geodata()`), so the bundled CSV, `inst/testdata/README.md` (its retrieval date) and the four figures `data-raw/vignette_paged.R` writes change too. Probed: reproduced. Folded: the Touches line names each, "only if the example table's pick changes", the figures by file and not `vignettes/`, which would clash with batch 12. `lanes` re-run: every pair FREE.
2. **Scope.** `research/table-engine/check_outputs.R` holds the rule `rows_split()` was ported from (#78's file). Probed: the same `only_prev`/`above` test sits there. Folded: batch 14 keeps that copy, and the plan says so.
3. **Gap.** Where the band measurement is recorded was unnamed; `research/table-engine.md` would clash with move 10. Folded: move 11's own findings.
4. **Gap, #68.** "Tick the boxes ... and close by hand" was marked done, but the body still holds unticked boxes and no step edits it. Probed: the body read at step 2 shows them. Folded: the build ticks them before posting the comment, and the ask now reads open.
5. **Gap, #68's comment.** It said "every ask holds" while the revisions are not verifiable, and "confirmed at this sweep's go" also covered "you will delete them". Folded: the comment says "the old revisions aside", and the decision is three-way (deleted / will delete / keep open), each with its last sentence. Counted as the one owner fork.
6. **Wording.** "the README and the pkgdown site served from `gh-pages`". Folded: reworded.
7. **Assumption, #56.** Has a dispatch comment from 19:04 UTC today. Probed: the comment is there, but the `in-flight` label is not, so the claim reader returns no claim. Folded: the plan states both and leaves the move's state to the coordinator.
8. **Gap, edits 4 and 5.** Edit 5 was described, not given; edit 4 lacked the exact header and invited an eighth cell in row 9. Folded: both given word for word, row 9 left unchanged.
9. **Acceptance.** Nothing checked the `## Order` table's width. Folded: a cell count with code spans masked; on the draft it prints 7 for all 16 rows.
10. **Ordering.** The closure comment precedes the merge. Declined as intended: the sweep skill posts the reason at step 7 and the PR closes the issue; the plan says #68 carries the comment while the PR is open.
11. Placed count, umbrella body (members table read by `members_check.sh --list`, no private names or other repos' issue numbers), and edits 1 to 3: no finding. With decision 1 at c, the Sweep line reads 0 closures: the plan now says so.

## Files the plan names

planning/backlog.md
tests/testthat/helper-render.R
tests/testthat/test-chf_kable.R
data-raw/testdata_fiss.R
data-raw/vignette_paged.R
research/table-engine/probe_caption_low.R
research/table-engine/check_outputs.R
inst/testdata/fiss_sample_sites.csv
inst/testdata/README.md
vignettes/figures/paged-1.png
vignettes/figures/paged-2.png
vignettes/figures/paged-provenance.dcf
man/figures/README-paged.png
vignettes/chef.Rmd
