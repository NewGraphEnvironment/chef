## Outcome

The backlog pass of 2026-12-29. It places #122, the one issue filed since the last pass, as move 17 (batch 22), waiting on a CRAN release of lt after 1.0, and lists #115, #116 and #120 as closed. Move 16 merged between the plan and the build, so the plan's wait on it was dropped at the go. After this pass no move can start until lt releases; #12 and #36 stay singles. Two things were learned about the wait. lt's change takes the tags out of the CSV of an HTML column and leaves character references such as `&amp;` as written, so part of the help page's limit may remain. And R CMD check does not have to wait for Posit Package Manager to list a new release, since it reads CRAN too: an earlier sweep had found that, and this plan had it wrong again.

`research/table-functions.md` passed the length line with move 16 (3,458 words). No issue is filed for it here, since the plan did not propose one: the next pass does.

## Measurement

- Open issues: 7 at the freeze, 4 at the go. All 7 placed.
- lt on CRAN on 2026-12-29: 1.0, published 2026-12-19. lt's development version: 1.0.3.
- lt's export script run on an HTML column (review round 3): `<code>a</code>` gives the source with lt 1.0 and `a` with 1.0.3; `Smith &amp; Sons` gives `Smith &amp; Sons` with both. This changed what batch 22 and #122 ask for.
- Review: four rounds, one finding each in rounds 1 and 3, both fixed; rounds 2 and 4 clean.

Closed by: the pull request for branch 124-backlog-sweep-2026-12-29
