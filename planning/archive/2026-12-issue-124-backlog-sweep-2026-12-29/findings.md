# Findings — Backlog sweep 2026-12-29 (#124)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#12
#36
#115
#116
#120
#122
#124

frozen: 2026-12-29T17:37:37Z 5070580cd4c016962528f41115e4438efb1bee49
since: 2026-12-29T17:37:37Z 5070580cd4c016962528f41115e4438efb1bee49
state: MOVE-STATE: move 16 (#120) claimed on 120-backlog-move-16-chf-lt-filters-on-a-pkgd; PR #123
state: MOVE-STATE: move 17 (#122) unclaimed

## Measurements (2026-12-29, against `origin/main` at 5070580)

- Step 0: `NewGraphEnvironment/chef` is public; `planning/backlog.md` exists, moves 1 to 15 ticked, move 16 open.
- Step 1: the research check flags no file. 7 open issues; unplaced: #122 and the sweep's own #124. No waiting row. 2 members of open moves read, none flagged as dropped; every unticked batch is in a move.
- Move 16 (#120): claimed on its branch, pull request #123 open, both checks (R CMD check, pkgdown) passing, closing #120, #116 and #115. A trial merge of the branch into `origin/main` has no conflict.
- #122 (filed 2026-12-28 by move 16, no comments, no labels):
  - CRAN: lt 1.0, published 2026-12-19; its releases before that were 0.5 (2026-10-17), 0.4 (2026-09-01), 0.3 (2026-08-19), 0.2 and 0.1. No lt file found in CRAN's incoming folders.
  - lt's development version: `DESCRIPTION` 1.0.3, NEWS headed 1.1: "CSV and RTF exports now turn raw-HTML cells into text". That change merged 2026-12-24; last commit the same day.
  - lt's files changed since 1.0: `DESCRIPTION`, `NEWS.md`, an example, `inst/www/lt-export.js`, two lines of `inst/www/lt.js`, its book and three tests. `lt-interactive.js` and `lt-interactive.css` are unchanged; the stylesheet still holds five unencoded icon URLs, so chef's rewrite of them (#111) stays.
  - What #122 edits, read on move 16's branch: the bullet on a column shown as HTML in `R/chf_lt.R` ("With lt 1.0 the downloaded CSV carries the tags too") and `man/chf_lt.Rd`; in `research/table-functions.md`, the table under "A column shown as HTML", the sentence "The CSV reads as text from the first lt release on CRAN that carries the export change, which chef then requires", and the Imports line ("lt 1.0 or later"); `DESCRIPTION` line 36. None of the first two is on `main`. The only test on such a column reads the checklist and that the download button is there, not the CSV's text, so no test changes.
- #12, #36: last updated 2026-12-18, no comments, as at the last pass. #12's body puts #13 and #4 first; both are closed. #36's posts each need the owner's word and a re-run on the latest Quarto pre-release (1.12.4, 2026-12-21).
- Other repos: open issues and pull requests across the organisation for `chf_lt` and `lt_html`: a sibling package's forwarder issue, draft reports to lt on its icons and its filters, and two rule changes in the conventions repo; none edits this repo. lt's three open items concern several tables in one document, a matrix without column names and spanner labels.
- Step 4: frozen 7. Over the draft: the lanes print one clash, moves 16 and 17, `ordered 17 waits on 16`; `unplaced` prints only #124; the members read batch 22 holding #122 in move 17; the next move is #120's; on a copy, moves 16 and 17 both tick, and then no move is left. The one difference between #122's body and the file is the line on what it waits on. The draft and `backlog_edits.py` scan clean. A second run of `backlog_edits.py` over its own output refuses and changes nothing.
- After the Plan review: #115's body was edited at 17:32 UTC, by which its proposal reads as move 16 settled it (the filters left to lt, the CSV in #122) and its reprex is unchanged; batch 22 agrees with it, so nothing changed. A trial merge of the pass with move 16 ticked on `main` conflicts in the Moves table alone, rows 16 and 17 being neighbours; `backlog_edits.py` over a file with move 16 already ticked applies whole.
