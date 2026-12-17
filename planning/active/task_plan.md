# Task: Backlog sweep 2026-12-17 (#98)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 2 batches, 0 closures, 9/9 placed

## Decided at the gate

No plan gate in this pane: the plan was drafted for the coordinator's plan gate, which never passes a sweep plan; the owner's yes to this report is the go. Mechanism decided while drafting (2026-12-17, the planning session):

- #96 and #99 go into one new move (move 12) rather than into move 11 or `## Singles`: neither shares files or a setup with move 11's row-split helper, and as singles nothing would start them. One move pays for one PR, one check run and one release for two small edits; each issue is its own batch because they edit different files (`CLAUDE.md` against `DESCRIPTION`).
- Model `sonnet` for move 12 (the rubric's "doc and convention edits, small fixes").
- No closures: both new issues' premises hold on `origin/main`, and the four singles are unchanged since the last pass (none commented on; lt on CRAN still 0.5, so #80 still waits).
- The umbrella's stand-in number in the draft is #900; the build writes the real number in its place.
- After the Plan review (`review-plan.md`): pointers name the heading as well as the file; `Config/DOI` placed before `Config/testthat/edition`; the build merges `origin/main` before writing and before the PR; the archive's citations of the old section stay as written.

## The report

### Proposed closures

None.

### Moves and batches

One new move; move 11 (#94, batch 14, #89) stays as it is, open, first.

**Move 12** (new, umbrella to be filed): batches 15 and 16, 2 issues. State `open`, lane C, waits on nothing, model `sonnet` (rubric: doc and convention edits, small fixes). `lanes` over the draft prints `FREE 11 12`: moves 11 and 12 can run at once in separate worktrees.

- **Batch 15, Typst pointers: #96.** Touches `CLAUDE.md` (the sentence in the PR), and the bodies of #12 and #36, edited on GitHub before the PR merges (the diff does not show them, so the build checks both bodies). Gate: open decision 1 (`headless`: —). Why here: the Quarto with Typst findings moved to `research/table-quarto-typst.md` when move 7 split the table-engine research, and three pointers still name a "Quarto with Typst" section of `research/table-engine.md`: `CLAUDE.md`'s engine paragraph (lines 45-46 on `origin/main`), #12's body (in "#4's answer") and #36's body (its closing paragraph). Measured: `research/table-engine.md` has no such section, only a link to `research/table-quarto-typst.md` on its `**Verified:**` line; the other section #12 cites, "Why each engine came out the way it did", and the probe #36 cites, `research/table-engine/probe_juice_cut.R`, both still resolve. Each pointer is retargeted to `research/table-quarto-typst.md`, "What chef would supply to print through Typst" (the section that says what chef must supply; #12's list-of-tables point is in that section and "The book"). The same `CLAUDE.md` paragraph's "Names are proposed in that file" also points at nothing in `research/table-engine.md` now: Open decision 1.
- **Batch 16, Config/DOI: #99.** Touches `DESCRIPTION` (the field just before `Config/testthat/edition`, as wet carries it, away from the `Version`/`Date` lines a release commit rewrites), `NEWS.md` (a bullet under the development heading, as `/gh-pr-merge` promotes it); `CITATION.cff` is rewritten by the citation workflow on the merge, not by the build. Gate: none (`headless`: likely). Why here: one field that `inst/CITATION` (`doi = meta$`Config/DOI``), the shared citation workflow (`read.dcf(... "Config/DOI")` into `doi`) and the coordinator's release gate already read; the sibling packages carry theirs (concept DOIs under `10.5281/zenodo.`). The concept DOI is read from chef's Zenodo record at build time. Outside work: the conventions repo's coordinator allowlist work gives chef a `release+doi` row, decided by the owner on 2026-12-17 and naming #99; nothing in that work waits on this batch.

### Ranked top three

1. Move 11 (#94, #89): the first open move already; a row-split check every print test and the paged figures' build depend on.
2. Move 12 (batches 15, 16): free beside move 11, sonnet, one short PR.
3. #78 (single, sonnet): `check_outputs.R` drops committed rows whose inputs are missing; a one-script fix.

No issue recurred since it was filed, so the recurrence rule moves nothing.

### Lanes the pass makes

`FREE 11 12`: no `LANES-NEW` line, so no clash, no row's `waits on` changes, and no older Touches line is narrowed.

### Research issues

None: `research_check.sh` flags no file.

### Umbrella for move 12, as step 7 will file it

Title: `Backlog move 12: Typst pointers and Config/DOI`

Body:

```markdown
**If we do it:** each pointer to the Quarto with Typst findings leads to the file that holds them, and `DESCRIPTION` names chef's Zenodo concept DOI, so `citation("chef")`, `CITATION.cff` and anything else that reads `DESCRIPTION` see that each release is archived with a DOI. **If we never do:** three pointers lead to a section that is not there, and anything that decides from `DESCRIPTION` reads chef as a package with no DOI.

Sections 15 and 16 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 12, and places it nowhere in `planning/backlog.md`.

## Batch 15: Typst pointers

**Why here:** three pointers name a "Quarto with Typst" section of `research/table-engine.md` that now lives in `research/table-quarto-typst.md`, "What chef would supply to print through Typst". The `CLAUDE.md` sentence changes in this move's PR; #12's and #36's bodies are edited on GitHub before it merges, and the build checks both, since the diff does not show them.

**Touches:** `CLAUDE.md`; the bodies of #12 and #36, edited on GitHub.

**Decided at the gate:** nothing to decide. <the owner's answer to the sweep's open decision 1 on `CLAUDE.md`'s "Names are proposed in that file": written here at step 7>

| issue | title |
|---|---|
| #96 | Three pointers name a "Quarto with Typst" section of table-engine.md that lives in table-quarto-typst.md |

## Batch 16: Config/DOI

**Why here:** one `DESCRIPTION` field that `inst/CITATION`, the citation workflow and the release gate already read. The concept DOI (the one that resolves to the latest version) comes from chef's Zenodo record.

**Touches:** `DESCRIPTION` (the field just before `Config/testthat/edition`, away from the `Version` and `Date` lines a release rewrites), `NEWS.md` (a bullet under the development heading). `CITATION.cff` is rewritten by the citation workflow on the merge.

**Decided at the gate:** nothing to decide. The owner decided on 2026-12-17 that chef's coordinator release row carries the DOI.

| issue | title |
|---|---|
| #99 | Add the Zenodo concept DOI to DESCRIPTION as Config/DOI |
```

### Placed count

Frozen set: 9 open issues (#12, #36, #78, #80, #89, #94, #96, #98, #99). Batched: 3 (#89 in batch 14; #96 in batch 15; #99 in batch 16). Singles: 4 (#12, #36, #78, #80). Move umbrella: 1 (#94, move 11). The sweep's own issue: 1 (#98, named on the `**Verified:**` line, exempt by number). Closed: 0. Transferred: 0. On a track: 0. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Open decisions

1. `CLAUDE.md`'s engine paragraph also says "Names are proposed in that file" (`research/table-engine.md`), which no longer proposes names; the function names are in `research/table-functions.md`. Should batch 15 fix that sentence too?
   a. Yes: batch 15 rewords it to point at `research/table-functions.md`, the same paragraph and the same PR (recommended).
   b. No: batch 15 fixes only #96's three pointers, and the sentence is filed as its own issue for the next pass.

## Phase 1: Write the pass

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse when that section is missing or empty
- [ ] `git fetch -q origin && git merge origin/main` (move 11's tick edits the Moves row and section 14's carry line, beside which this pass appends), then `/backlog-sweep` step 5 (re-list against the frozen set, then append `findings.md`'s `## Draft of the append` to `planning/backlog.md`, applying each `GO-CLOSED` and leaving each `GO-NEW` for the next pass; the coverage check with `SWEEP_ISSUE=98`), then step 6 (draft move 12's umbrella body from this file to `$GD/umbrella_12.md` after the go stamp, `UMBRELLAS=1`, and scan)
- [ ] Step 7: file move 12's umbrella with the title and body above, its batch 15 gate line written from the owner's answer to open decision 1 (the Plan review already ran at the park: `review-plan.md`); write its number in place of #900 in the Moves row, the two `## Order` rows and the two carry lines; run the tick check, the lanes and the model check. No closure to comment on
- [ ] Step 8 on this branch, never the default branch: `prwaits`/`unwait`, then commit `Backlog pass: 1 moves, 2 batches, 0 closures`; no answer ledger (not soul)
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, `git fetch -q origin && git merge origin/main` again, then `/gh-pr-push`, the PR body carrying `Closes #98` outside any code span (no agreed closures); no version bump (`planning/` only)

## Validation

- [ ] Tests pass (no package file changes: the PR's R CMD check run)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: step 5's coverage check prints `COVERAGE: all 9 frozen issues placed` (with #98 exempt); step 6's scan prints `SCAN: clean`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `backlog_moves.sh lanes` prints `FREE 11 12`; `backlog_moves.sh next` names move 11.
