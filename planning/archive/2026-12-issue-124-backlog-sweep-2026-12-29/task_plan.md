# Task: Backlog sweep 2026-12-29 (#124)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 1 batches, 0 closures, 6/7 placed

## Decided at the gate

No plan gate in this pane: the plan was drafted for the coordinator's plan gate, which passes a sweep plan that counts 0 closures like any clean plan. Mechanism decided while drafting (2026-12-29, the planning session):

- #122, the one issue filed since the last pass, becomes a move of its own (move 17, batch 22). It was split from move 16, so it cannot join that move, which is also claimed with its pull request open; every other move is ticked.
- A **waiting** move, not a single: the wait is a check anyone can make (an lt release on CRAN), and a waiting row is listed at every pass and needs only its state cell changed to start. An earlier issue that waited on an lt release (#80) was kept as a single and had to be placed by a later pass.
- #122 is its own umbrella, since the move holds one issue: this pass files no new issue. The build writes what the move waits on into #122's body.
- Move 17 also waits on move 16: the help-page bullet and the research table #122 edits are written by move 16's pull request and are not on `main` until it merges.
- #12 and #36 stay singles, as in every pass before.

## Report

### Proposed closures

None. #115 and #116 close when move 16's pull request merges, which names both.

### Moves and batches

- **Move 17 (new, waiting), #122, batch 22: the CSV of an HTML column.** Members: #122. Gate: none. Model: `sonnet` (well-specified, small edits: a version floor, one documentation sentence, a research note, a NEWS bullet; no test reads the CSV's text, so the browser read is its proof). Waits on a CRAN release of lt after 1.0 that writes HTML cells to the CSV as text, and on move 16.
- **Move 16 (unchanged), #120, batches 20 and 21.** Built: its pull request was open with both checks passing when read on 2026-12-29. This pass changes nothing of it.

The rows and the section, as `backlog_edits.py` writes them:

```markdown
| - [ ] 17 | #122 | 22: chf_lt() requires the lt release that writes HTML cells to the CSV as text (1 issue) | **waiting** on a CRAN release of lt after 1.0 whose NEWS says CSV exports turn raw-HTML cells into text | A | 16 | sonnet |

| 22 | #122 | The CSV of an HTML column: #122 | 1 | — | likely | waits on an lt release on CRAN, and edits the help-page limit that move 16 writes; its own issue is its umbrella, being one issue |

### 22. The CSV of an HTML column

- [ ] Carried by move 17, #122

**Touches:** `DESCRIPTION`, `R/chf_lt.R`, `man/chf_lt.Rd`, `research/table-functions.md`, `NEWS.md`

#122: with lt 1.0, the floor in `DESCRIPTION`, the CSV downloaded from a `chf_lt()` table gives a column shown with `lt::lt_html()` as its HTML source. lt's development version writes it as text. Once a release with that change is on CRAN, the batch raises the floor to it, takes the CSV sentence out of the limit in `chf_lt()`'s help page (the bullet on a column shown as HTML, which then names only the checklist and the typed condition), and adds a `NEWS.md` bullet. In `research/table-functions.md` it brings up to date the entry "A column shown as HTML" (the versions and dates read, its table, and the sentence on which release chef will require), the Imports line, which says lt 1.0 or later, and the dates in the `**Verified:**` line. The wait is checked by hand: the version `https://crandb.r-pkg.org/lt` gives is above 1.0, and that release's NEWS says its CSV export turns raw-HTML cells into text (its wording may change before the release; the browser read below decides). It waits on move 16 too, whose pull request writes the bullet and the table it edits. Posit Package Manager, which the shared check workflow installs from beside CRAN, listed lt 1.0 a day after CRAN did, so the check can fail for a day after a release. Done when `DESCRIPTION` requires that release, `chf_lt()`'s help page no longer says the CSV carries the tags, `NEWS.md` says so, #115's reprex, read in a browser against that release, gives a CSV holding `a` and `b` and no tag, the result is noted in `research/table-functions.md`, and `R CMD check` passes with lt from CRAN. The filters are not part of it: #115 was answered at move 16's plan gate, and chef leaves them to lt. No gate. Members: #122.
```

### Ranked top three

1. Move 16 (#120): built, and only its merge is left. Readers get filter boxes that open whole.
2. #12, a single: the one issue here that could be built today with nothing to wait for. The List of Tables in a paged PDF lists no `chf_kable()` table. The two issues its body put first have closed.
3. Move 17 (#122): small, once lt releases.

No issue names a failure that has happened again since it was filed.

After move 16 merges no move is free until lt releases, so the backlog then holds only #12 and #36 as work that can start, each on the owner's word.

### Waits

- No waiting row was in the file, so none is opened.
- Move 17's wait, new: lt on CRAN read 1.0 on 2026-12-29 (published 2026-12-19); lt's development version was 1.0.3, its NEWS headed 1.1, its last commit 2026-12-24.

### What claimed branches already build

- Move 16's branch names #122: it filed the issue and documents the limit, and leaves the whole of #122 to do (`DESCRIPTION` there still reads `lt (>= 1.0)`).
- Its branch edits `CLAUDE.md` and `inst/chf_lt/chf_lt.js` beyond batch 20's list of files; both are in its own pull request, and no other move edits them.

### Lanes and shared files

- Moves 16 and 17 share `R/chf_lt.R`, `man/chf_lt.Rd`, `research/table-functions.md`, `NEWS.md` and `DESCRIPTION`: a clash the parser marks `ordered`, since 17 waits on 16. A real dependency, not only shared files: 17 edits text 16 writes.
- No document needs a section for each move: 17 starts after 16 merges, and edits its own place in each file.
- No open pull request belongs to no move.

### Orders outside the moves

#12 would edit `R/chf_kable.R` and #36 edits nothing here, so neither touches move 17's files. No tracks.

### Other repos

Open issues and pull requests searched across the organisation for `chf_lt` and `lt_html`, and all of lt's open ones: a sibling package's forwarder issue sends its interactive tables to `chf_lt()`, so its reports get #122's change too; the finding on lt's filters is kept as a draft report, not posted. Nothing in flight edits a file of batch 22.

### #122's body

The issue keeps its text. The build adds one line under its opening, written from the file:

> **Waits on:** move 16, ticked in `planning/backlog.md` first; and a CRAN release of lt after 1.0 whose NEWS says CSV exports turn raw-HTML cells into text.

### Placed count

Frozen set: 7 open issues (#12, #36, #115, #116, #120, #122, #124). Batched: 3 (#115 and #116 in move 16 already, #122 in batch 22 now). An umbrella already in the Moves table: 1 (#120). Singles: 2 (#12, #36). The sweep's own issue: 1 (#124, named on the `**Verified:**` line, exempt by number). Closed: 0. Transferred: 0. On a track: 0. None was left open in a ticked batch.

public repo: the file and #122's new line will be scanned before writing (the draft scanned clean at the park).

## Changed at the go

The report above is as it stood at the park. Move 16 merged on 2026-12-29 (v0.4.5), before this pass was written, so the file differs from the report in these places, each written by `backlog_edits.py`:

- Move 17 waits on the lt release alone: its `waits on` cell is `—`, and batch 22, its `## Order` row and #122's new line no longer name move 16.
- #115, #116 and #120 closed with that merge and are listed under `## Closed and transferred`.
- `research/table-functions.md` is flagged at 3,458 words since that merge. The report proposed no issue for it, so none is filed here: the next pass proposes one.
- lt on CRAN is still 1.0 (read 2026-12-29), so move 17 stays waiting.
- Batch 22 no longer says the check can fail for a day after a release: the check reads CRAN beside Posit Package Manager and takes the newer version from it (`/code-check` round 1).
- Batch 22 and #122 say what lt's change does: it takes the tags out of the CSV and leaves character references such as `&amp;`, so the help page keeps that part of the limit unless the release decodes them (`/code-check` round 3, read in lt's export script).

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to the git directory's frozen set every time, replacing whatever file is there, and refuse when that section is missing or empty. The record stays in `findings.md`, where the go reads it
- [x] `git fetch -q origin && git merge origin/main`, before the draft is made: move 16's merge ticks its row on `main`
- [x] `/backlog-sweep` step 5 with `SWEEP_ISSUE=124`: the go's re-read, which makes the draft with `planning/active/backlog_edits.py`. Apply each line it prints. If lt has released since, read that release's NEWS: with the export change in it, write move 17's state as `open`, and correct the `**Verified:**` block, `## Order` row 22 and section 22 to match; without it, move 17 stays waiting and the version and date in the `**Verified:**` block and the state cell are brought up to date
- [x] Step 6: `UMBRELLAS=0` (no new umbrella), then scan `planning/backlog.md`
- [x] Step 7: file nothing and close nothing. The tick check, the lanes and the model check; then write the waits line into #122's body from the file (`MOVES="17"`), and read the body back
- [x] Step 8 on this branch, never the default branch: commit `Backlog pass: 1 moves, 1 batches, 0 closures`

## Phase 2: Review and land

- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads. If move 16 merges after the pass is committed, that merge conflicts in the Moves table, where row 16 is ticked beside the new row 17 (tried at the park): keep main's row 16 and this pass's row 17
- [x] After any change to `planning/backlog.md` in review, run step 7's block for #122's body again
- [x] Step 8's re-read with `MODE=push` before each push
- [x] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived `findings.md` (`FROZEN=`); the PR body carrying `Closes #124` outside any code span, `Bump: none`, and no other closing word

## Validation

- [ ] Tests pass (no package file changes: the PR's R CMD check run)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: step 5's coverage check places all 7 frozen issues (#124 exempt); step 6's scan is clean; step 7's tick check passes for moves 16 and 17 on a copy; while move 16 is open the lanes print one clash, 16 with 17, marked `ordered`, and the parser's next move is 16; once it is ticked the next is none, or 17 if lt has released; #122's body and the file agree.
