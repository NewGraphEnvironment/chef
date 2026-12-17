# Findings — Backlog sweep 2026-12-15 (#92)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

The issue has one comment, the dispatch claim; no earlier `backlog-sweep` issue's closing comment carries the owner's words on a report.

## Frozen set

The open issues the report places, re-listed 2026-12-15 (`/backlog-sweep` step 4):

#12
#15
#17
#36
#56
#68
#78
#80
#81
#82
#84
#86
#89
#92

## What the sweep read and measured (2026-12-15)

- **Unplaced on `origin/main` at `9b00b56`:** #89 (new, filed 2026-12-03 from the example-table work), #68 (named only in ticked batch 10, left open there by design: "close this issue by hand"), and the sweep's own #92.
- **#68's asks:** every one holds except the owner's deletion of old revisions. GitHub reports chef `public`; no `scaffold` branch on origin; `.claude/visibility` reads `public`; no `comms/`; releases v0.1.0 to v0.3.1; the conventions repo's rendered README lists chef `public`; chef is on none of `PUBLIC_LEAK_PRIVATE_REPOS`, `PUBLIC_LEAK_BARE_NAMES`, `PUBLIC_LEAK_BARE_HUMAN`, `PUBLIC_LEAK_BARE_TEMPLATES` in its `filter_conventions.sh` on `origin/main`; move 4 opened in `bd37330`. The go-public archive (`planning/archive/2026-12-issue-85-go-public/README.md`) lists the same owed items, all now met but the revisions.
- **#89's premise holds:** `rows_split()` and `rows_split_blind()` in `tests/testthat/helper-render.R` are as the issue describes; callers are `data-raw/vignette_paged.R` (the paged figures), `data-raw/testdata_fiss.R` (via `rows_split_blind()`, in the example table's pick), two print tests in `tests/testthat/test-chf_kable.R` (lines 1145 and 1651), and `research/table-engine/probe_caption_low.R` (with defaults). An org code search for `rows_split` finds it only in this repo.
- **Singles re-read:** #80's lt is still 0.5 on CRAN (crandb, published 2026-10-17), so it still waits; #12, #36, #78 unchanged, no new comments.
- **Moves:** move 4 (#56) open and free; move 10 (#86) claimed by another session's dispatch, so in flight. `lanes` over the draft: `FREE 4 10`, `FREE 4 11`, `FREE 10 11`.
- **Research:** `research_check.sh` flags `research/table-engine.md` at 3,023 words (`words`), which #84 already carries.
- **CI at session start:** the only failures in the last 20 runs were cancellations superseded by a later run of the same workflow on the same SHA that passed; none live.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The published conventions tree has no `skills/coordinator/coordinator_gate.sh`, so `check-plan` could not run from it | Ran the checkout's copy: `CHECK-PLAN pass 1` |
