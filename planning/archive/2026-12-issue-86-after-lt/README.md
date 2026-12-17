## Outcome

Backlog move 10 settled the three follow-ups `chf_lt()` left (#81, #82, #84). `chf_caption()` now adds no tip by default and supplies no tip text (`tip_text = NULL`), at the owner's call after review: the old note answered a DT defect that `chf_lt()` does not have. `pkgdown: as_is: true` was tried and dropped: it numbers the site's captions, but pkgdown's article template leaves out `header-includes` under it, so chef's CSS and scripts never load and no column freezes. `research/table-engine.md` was consolidated. The lesson from the consolidation is that merging two sentences moves a qualifier (who, where measured, which version) onto a claim it never covered, and a diff read for what was added does not show it: code-check rounds 3 and 4 found it, and comparing every changed sentence with its source found four more. Current statements are in [`research/table-functions.md`](../../../research/table-functions.md) and [`research/table-engine.md`](../../../research/table-engine.md).

## Measurement

- The Get started article built both ways, read at 700 px: `as_is: true` numbers both captions and lt's table still draws and filters (98 of 98 rows), but the page loads none of chef's or kableExtra's CSS and scripts (0 tags against 6) and freezes no column, where today's page holds the first three. The captions stay unnumbered.
- `research/table-engine.md`: 3,023 words to 2,672 (`research_check.sh`, `FLAG words` to `OK`).
- Wrong turns: the "11 sticky cells" of the planning-time build were read first as one frozen column, then as lt's header cells; counted by table they are the `chf_kable()` table's header, made sticky by kableExtra's `scroll_box()`. On the site the table is its own scroll box, not lt's wrapper, and at 1200 px it does not scroll at all, so a first "did not move" reading proved nothing.

- CI after the PR opened: one `chf_lt()` browser test failed that the branch had not touched. `yihui/lt` had moved from `35b7bc1` to `c7f300d`, whose standalone page has no body padding, so the box is 32 px wider (overflow 209 to 177 px on macOS) and on Linux scrolled under the 100 px the test demanded. `main` passed on the old commit and would have failed on its next run. The test now compares each cell's move with the box's `scrollLeft`.

## Evidence

`research/table-engine/probe_pkgdown_as_is.R` and `results_pkgdown_as_is.csv`.

## Owed

- Mark move 10 done by hand in `planning/backlog.md` if the merge does not tick it.

Closed by: the pull request for branch 86-backlog-move-10-after-lt-caption-tip-pkg
