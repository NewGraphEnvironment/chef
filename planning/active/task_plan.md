# Task: Backlog sweep 2026-12-15 (#92)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. This plan is the sweep's report (`/backlog-sweep` steps 0 to 4). The owner's yes to it is the go, and the build then writes `planning/backlog.md`, files the umbrella, comments the agreed closure's reason, and opens one pull request that closes this issue and the agreed closure when it merges.

Sweep: 1 moves, 1 batches, 1 closures, 14/14 placed

(With decision 1 at c, the build reads `0 closures`: #68 goes to `## Singles`.)

## Decided at the gate

No plan gate in this pane: a coordinator dispatched this park, so these are the drafting session's mechanism choices, for the coordinator's plan gate and the owner to read. The first message carried no launch context.

- **#89 becomes a new move (11) of one batch (14), not a single and not a fold into move 10.** Move 10 (#86) is in flight on its own branch, and none of its batches touches #89's files, so a fold would change a plan already made and share nothing. A single is never dispatched; #89 guards a sentence the Get started article states ("stops before writing a page if any row ... splits across pages"), so it is worth a move.
- **#78 stays a single.** It shares no file and no cost with #89: `research/table-engine/check_outputs.R` holds the rule `rows_split()` was ported from, and batch 14 leaves that copy alone, so the two stay apart.
- **Move 11's model is `opus`**: multi-file code with real design choices (the detection rule, and a stored-data gate on the bundled example table).
- **The `## Order` table gains the `headless` column**, as the sweep's current shape has it: `likely` for an open row whose gate is `—` (row 13), `—` for every other row. Row 9 already carries seven cells, its sixth (`—`) read as its `headless` cell, and is left unchanged.
- **The file's header sentence on splits is brought to the sweep's current wording** (a split may be recorded by number in provenance places, which `backlog_moves.sh unplaced` reads), since the file's old sentence says a split is left out of the file entirely.
- **The Plan review's findings** (`review-plan.md`) are folded in: batch 14's Touches gained the files a re-pick of the example table rewrites; the band measurement goes to move 11's own findings; the #68 closure gained a step that ticks its boxes, a three-way decision and exact comment wording; the six edits are now given word for word; and the validation gained a cell count over the `## Order` table.

## The report

### Proposed closures

- **#68 Going public**, as done. The owner filed it, so it closes only on the owner's word (`## Open decisions`, 1). Its asks, each against `origin/main`, GitHub and the conventions repo's `origin/main` on 2026-12-15:
  - a tagged release and a GitHub release: done (v0.1.0 to v0.3.1)
  - a README a stranger can start from: done (ticked in the body)
  - a registry row with public visibility: done (the conventions repo's rendered README lists chef as `public`)
  - written public-safe (`.claude/visibility`, `CLAUDE.md` public-clean, no `comms/`): done (`.claude/visibility` reads `public`, no `comms/`, `CLAUDE.md`'s Status reads "released ... and written as public", move 9's PR #87)
  - a sweep of issues, PRs, commit messages, NEWS and roxygen: done (issues, PRs and tracked text in PR #69; commit messages on `main` in PR #87, hits listed for the owner, history kept by the owner's decision of 2026-11-23)
  - pkgdown from `gh-pages`: done (Pages serves `gh-pages` at `/`)
  - delete `scaffold`: done (origin holds only `main`, `gh-pages` and move 10's branch)
  - `/claude-md-init --public-clean` on `main`, project section reworded: done (PR #87)
  - the owner flips the visibility: done (GitHub reports `public`); **deleting the old revisions: the owner's, not verifiable here** (decision 1)
  - take chef off the private-repo lists: done (on none of the private-name lists in the conventions repo's `filter_conventions.sh`; its private list is read from GitHub, where chef is public)
  - open move 4 and re-render the registry: done (move 4 opened in `bd37330`; registry renders public)
  - tick the boxes and close by hand: **open; the build ticks every box in #68's body (Phase 1) and the PR closes it**

  Closure comment, posted by the build at `/backlog-sweep` step 7 once #68's boxes are ticked (the PR closes the issue at the merge, so #68 carries this comment while the PR is open):

  > Done: every ask on this issue's two lists holds on 2026-12-15, the old revisions aside. v0.1.0 to v0.3.1 are tagged and released, the README is a stranger's starting point, and the pkgdown site deploys to `gh-pages`. `scaffold` is deleted, `CLAUDE.md` is rebuilt public-clean and `.claude/visibility` reads `public`. Issue and PR bodies were swept in #69, and the commit messages on `main` in #87, the hits listed for the owner, with history kept by the owner's decision of 2026-11-23. chef is public on GitHub, its registry row renders public, it is on none of the private-name lists the org's reference scans read, and backlog move 4 is open.

  and, as its last sentence, with decision 1 at a: "The owner confirmed at this sweep's go that the old revisions are deleted." With decision 1 at b: "Deleting the old revisions stays with the owner, who chose to close this issue first."

### Moves and batches

- **Move 11 (new), batch 14, "A row-split check that sees any moved line": #89.** Model `opus` (multi-file code with real design choices). `headless` `—` (its gate is not empty). Why here: one helper, `rows_split()` in `tests/testthat/helper-render.R`, that every print test, the paged figures' build and the example table's build read. Gate for move 11's own plan: whether `rows_split_blind()` stays as the pick filter in `data-raw/testdata_fiss.R` (dropping it re-picks the example table from a live catalogue read, which changes `inst/testdata/fiss_sample_sites.csv`, stored data, its README's retrieval date and the paged figures), and what the band above a table page's first id holds on the print tests' PDFs, measured before the rule changes and recorded in move 11's own findings.
- Unchanged: move 4 (#56, batch 4: #15, #17), open since chef went public; a dispatch claimed #56 at 19:04 UTC today and its `in-flight` label is gone, so the claim reads free, and the coordinator holds its state. Move 10 (#86, batches 11 to 13: #81, #82, #84), in flight on its own branch.
- Singles, unchanged: #80 (lt on CRAN is still 0.5, so it still waits), #12, #78, #36.

### Ranked top three

1. Move 10 (#86): in flight; finish it.
2. Move 4 (#56): forwarders in fpr and staticimports, the reason chef went public, open since the flip (dispatched once today).
3. Move 11 (new): #89, the check behind a sentence the Get started article states.

No recurrence: neither #89's gap nor any single's failure has been seen again since it was filed.

### Lanes the pass makes

`backlog_moves.sh lanes` over the draft, with batch 14's full Touches line: `FREE 4 10`, `FREE 4 11`, `FREE 10 11`. No `LANES-NEW` line, no existing row's `waits on` changes, and no older batch's Touches line is narrowed. Move 11 takes lane B, waits on nothing. Batch 14 names `vignettes/figures/` files one by one, never `vignettes/`, which would clash with batch 12's `vignettes/chef.Rmd`.

### Research issues

None. `research_check.sh` flags `research/table-engine.md` at 3,023 words, which #84 already carries in move 10.

### Other repos' open work

An org code search for `rows_split` finds it only in this repo, so batch 14 has no producer or consumer elsewhere. Move 4's reading of fpr's open forwarder and `getOption()` work stays with its own plan.

### The placed count

Frozen set: 14 open issues. Batched in open moves: 6 (#15, #17, #81, #82, #84, #89). Umbrellas: 2 (#56, #86). Singles: 4 (#12, #36, #78, #80). Closed: 1 (#68, left open in ticked batch 10, placed this pass; a single with decision 1 at c). The sweep's own issue, #92, on the `**Verified:**` line: 1. 14 of 14.

public repo: the file and the umbrella body will be scanned before writing.

### The umbrella, as the build files it

Title: `Backlog move 11: a row-split check that sees any moved line`

Body:

```markdown
**If we do it:** the print tests and the paged figures' build count every row that splits across pages, so the Get started article's promise that the build stops on a split holds for any table. **If we never do:** a split that moves only words the next row shares, or only header words, passes every check, and a figure could print with a row cut in two.

Section 14 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 11, and places it nowhere in `planning/backlog.md`.

## Batch 14: A row-split check that sees any moved line

**Why here:** one helper, `rows_split()` in `tests/testthat/helper-render.R`, which every print test, the paged figures' build (`data-raw/vignette_paged.R`) and the example table's build (`data-raw/testdata_fiss.R`) read.

**Touches:** `tests/testthat/helper-render.R`, `tests/testthat/test-chf_kable.R`, `data-raw/testdata_fiss.R`, `data-raw/vignette_paged.R`, `research/table-engine/probe_caption_low.R` (only if the signature changes); only if the example table's pick changes, `inst/testdata/fiss_sample_sites.csv`, `inst/testdata/README.md`, `vignettes/figures/paged-1.png`, `vignettes/figures/paged-2.png`, `vignettes/figures/paged-provenance.dcf` and `man/figures/README-paged.png`. `research/table-engine/check_outputs.R` keeps its copy of the old rule (#78).

**Decided at the gate:** whether `rows_split_blind()` stays as the pick filter in `data-raw/testdata_fiss.R` (dropping it re-picks the example table from a live catalogue read, which changes the bundled table, its README's retrieval date and the paged figures); what the band above a table page's first id holds on the print tests' PDFs, measured before the rule changes and recorded in this move's findings.

| issue | title |
|---|---|
| #89 | rows_split() misses a split that moves only words the next row shares |
```

### What the build writes into `planning/backlog.md`

Each edit word for word, so a build on any machine writes the same file (the draft this report was checked on sits in one checkout's git dir). `<umbrella>` is move 11's issue number once filed.

1. A `**Verified:**` paragraph after the 2026-12-01 one (the last paragraph before "How to use this file"), a blank line on each side:

   > **Verified:** 2026-12-15 against 14 open issues · **Produced by:** a read of the two open issues the file did not place (#89, and #68, left open in ticked batch 10) and their comments, and the four singles again · #68's asks checked against `origin/main`, GitHub and the conventions repo's `origin/main` (chef public, its registry row rendered public, on none of the private-name lists, move 4 open) · #89's premise read on `origin/main` (`rows_split()` unchanged) · lt on CRAN still 0.5, so #80 still waits · `research_check.sh`: `research/table-engine.md` flagged at 3,023 words, already #84, in move 10 · the sweep's own issue, #92

2. In the header's split sentence, replace "and leaves it out of this file: the next `/backlog-sweep` reads an issue the file does not name as unplaced" with "and places it nowhere in this file. The split may be recorded by number only in a `**Verified:**` paragraph, the move's state cell, its batch's carry line or an `## Order` table's `gate` cell, which `backlog_moves.sh unplaced` reads as provenance: the next `/backlog-sweep` reads the issue as unplaced".
3. A Moves row after move 10's: `| - [ ] 11 | #<umbrella> | 14: a row-split check that sees any moved line (1 issue) | open | B | — | opus |`
4. The `## Order` table: header `| # | tracking | batch | issues | gate | headless | why here |`, separator `|---|---|---|---:|---|---|---|`; in rows 1 to 8 and 10 to 13 insert one cell after `gate`: `likely` in row 13, `—` in the others; leave row 9 unchanged (it already has seven cells). Then a row after row 13:
   `| 14 | #<umbrella> | A row-split check that sees any moved line: #89 | 1 | whether `rows_split_blind()` stays as the example table's pick filter (dropping it re-picks and changes the bundled `inst/testdata/fiss_sample_sites.csv`); what the band above a page's first id holds on the print tests' PDFs | — | one helper every print test, the paged figures and the example table's build read |`
5. A section after section 13 and before `## Singles`:

   ```markdown
   ### 14. A row-split check that sees any moved line

   - [ ] Carried by move 11, #<umbrella>

   **Touches:** `tests/testthat/helper-render.R`, `tests/testthat/test-chf_kable.R`, `data-raw/testdata_fiss.R`, `data-raw/vignette_paged.R`, `research/table-engine/probe_caption_low.R`; only if the example table's pick changes, `inst/testdata/fiss_sample_sites.csv`, `inst/testdata/README.md`, `vignettes/figures/paged-1.png`, `vignettes/figures/paged-2.png`, `vignettes/figures/paged-provenance.dcf` and `man/figures/README-paged.png`

   #89: `rows_split()` sees a split only through words of the earlier row that the next row and the header lack, printed in the part of the row that moved, so a split that moves only words the next row shares (the example table's "WATER: conductivity <10ms" endings) or only header words is not counted, and the print tests and the paged figures' build would pass it. The issue's direction: count a split whenever any token prints above a table page's first id, below the top margin, that is not a header token. First measure, on the print tests' PDFs, that only the repeated header prints in that band, and on a page with no id that the region still ends at the prose after the table; the measurement goes in the move's own findings, not `research/table-engine.md`, which move 10 edits. `research/table-engine/check_outputs.R` keeps its copy of the old rule (#78's file). Gate: whether `rows_split_blind()` stays as the pick filter in `data-raw/testdata_fiss.R`; dropping it re-picks the example table from a live catalogue read, which changes the bundled table, its README's retrieval date and the paged figures. `probe_caption_low.R` calls `rows_split()` with its defaults, so it is edited only if the signature changes.
   ```

6. With decision 1 at a or b, a last line under `## Closed and transferred`: "- #68: closed 2026-12-15 on the owner's word, done: every ask on its two lists holds (released, README, registry row rendered public, written public-safe, issues, PRs and commit messages scanned, pkgdown from `gh-pages`, `scaffold` deleted, chef public and on none of the private-name lists, move 4 open); deleting the old revisions is the owner's." With decision 1 at c, a last line under `## Singles` instead: "- #68: done but for deleting the old revisions, the owner's; closes on the owner's word (model: —)."

## Open decisions

1. #68 (Going public), which you filed: every ask on its two lists holds today except deleting the old revisions, which only you can confirm. What happens to it in this sweep?
   a. Close it: the old revisions are already deleted
   b. Close it: you will delete the old revisions without the issue as a reminder
   c. Keep it open as a single until you confirm the old revisions are deleted

## Phase 1: Write and land the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5 (the re-list against the frozen set, then the six edits above, with decision 1's answer), then step 6 (one umbrella body drafted after the go; the public scan over the file and the body)
- [ ] Step 7: file the move 11 umbrella from the body above, write its number into the Moves row, the Order row and the carry line, run the tick check and `lanes`; with decision 1 at a or b, tick every unticked box in #68's body (`gh issue view 68 --json body -q .body` to a file, `- [ ]` to `- [x]`, `gh issue edit 68 --body-file`), then post the closure comment above on #68 without closing it (the PR body closes it at the merge)
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #92` and, with decision 1 at a or b, `Closes #68`, outside any code span

## Validation

- [ ] Tests pass (no package code changes; the PR's R CMD check runs as on any PR)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: `backlog_moves.sh unplaced` against the frozen set prints nothing but #92 (step 5's coverage check); the tick check ticks every open move cleanly on a copy (step 7); `lanes` prints `FREE` for every pair of open moves; `backlog_moves.sh list` reads move 11's row with seven cells and model `opus`; every row of the `## Order` table has seven cells, counted with code spans masked (`awk '/^## Order/{f=1;next} f && /^## /{exit} f && /^\|/{l=$0; gsub(/`[^`]*`/,"X",l); print gsub(/\|/,"|",l)-1}' planning/backlog.md | sort -u` prints only `7`); the public scan prints `SCAN: clean` over the file and the umbrella body (step 6); the umbrella's members table reads back through `members_check.sh --list` as #89 under batch 14; with decision 1 at a or b, #68's body holds no `- [ ]` line before the comment is posted.
