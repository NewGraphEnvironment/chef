## Outcome

The backlog pass of 2026-12-25, planned and parked for the coordinator's plan gate and built on 2026-12-27. It places the two issues filed since the last pass, #116 (a `chf_lt()` filter box clipped on a pkgdown page) and #115 (a column shown as HTML puts its tags in the filter and the CSV), as batches 20 and 21 of one new move, 16, carried by umbrella #120; #12 and #36 stay singles, and nothing was closed. What was learned: the umbrella body is generated from `planning/backlog.md`, so a fact the report's draft umbrella carried and the file's section lacked (batch 21's Done-when) is lost when the body is filed; the review's rounds 2 to 4 each found a copy of one fact that had drifted from its source (the plan, the backlog sections and the umbrella body are written by different routes), and the loop ended on an enumeration of every sentence the pass added. A Done-when that names an article check must say the article renders against the installed package, and cannot rely on the PR's pkgdown job, which publishes no page on a pull request.

## Measurement

- Frozen set: 5 open issues (#12, #36, #115, #116, #118); the re-read at the go, two days after the park, found no closure, no new issue, no edit and no claim; coverage: all 5 placed (#118, the pass's own issue, exempt by number).
- Placed: 2 batched (#116 in batch 20, #115 in batch 21), 2 singles, 0 closed, 0 transferred, 0 on a track.
- The backlog parser: every open move ticks cleanly on a copy; `lanes` prints no clash; `next` names `/planning-init #120`; #120's body agrees with the file.
- Review: 5 rounds; findings per round 0, 3, 2, 2 (3 false items of 174 enumerated), 2; one inside a previous round's fix (round 3, in round 2's rewording of batch 20's article check).

Closed by: the pull request for branch 118-backlog-sweep-2026-12-25
