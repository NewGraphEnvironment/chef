# Findings — Backlog sweep 2026-12-17 (#98)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#12
#36
#78
#80
#89
#94
#96
#98
#99

## What the pass read and measured (2026-12-17, against `origin/main` at afe1a55)

- Step 0: chef is public (the repo's text visibility); `planning/backlog.md` exists, so this pass appends.
- Step 1: `research_check.sh` flags no file. 9 open issues; `backlog_moves.sh unplaced` named #96, #98 (this sweep) and #99. No issue has a comment but #98's claim.
- #96's premise: `CLAUDE.md` lines 45-46 say what chef must supply for Typst "is in the same file, \"Quarto with Typst\"", the same file being `research/table-engine.md`, whose headings are The answer, What was rendered, Results, Why each engine came out the way it did, lt as the engine, Limits: no Typst section, only a link to `research/table-quarto-typst.md` on its `**Verified:**` line. `research/table-quarto-typst.md` was written by move 7 (08978bb, 2026-11-25) and `research/README.md` indexes it. #12's body cites the Typst section once (in "#4's answer"), #36's once (closing paragraph). Their other pointers still resolve: `research/table-engine.md`, "Why each engine came out the way it did" (#12) and `research/table-engine/probe_juice_cut.R` (#36). Outside `planning/archive/`, which stays as written, no other file points at the missing section (archive files of #3's and #4's runs cite it; the Plan review found them).
- #99's premise: `DESCRIPTION` on `origin/main` has no `Config/DOI`. `inst/CITATION` passes `doi = meta$`Config/DOI``; the shared workflows repo's citation workflow reads `Config/DOI` with `read.dcf()` into the cff `doi` and drops cffr's CRAN-namesake DOI; `CITATION.cff` on `origin/main` carries no `doi`. Sibling packages' `DESCRIPTION` files carry `Config/DOI: 10.5281/zenodo.<n>`. The concept DOI itself was not looked up: the build reads it from chef's Zenodo record.
- Reference graph: #96 names #12 and #36 (it edits their bodies; both stay singles). #99 names no issue. No hub.
- Singles re-checked: #12, #36, #78, #80 have had no activity since the last pass (latest update 2026-12-15, #80's). lt on CRAN is 0.5 (`available.packages()`), so #80 still waits.
- Other repos' open work on `Config/DOI` (conventions repo and shared workflows repo, issues and PRs): in the conventions repo, the coordinator allowlist work adds a chef row `backlog-move release+doi`, the owner's decision of 2026-12-17 naming #99; and a batched-releases-in-DOI-repos item, which concerns how often a DOI repo releases and touches nothing in this batch. Nothing in the shared workflows repo.
- Step 4: re-listed, the same 9; `lanes` over the draft: `FREE 11 12`, no `LANES-NEW` line; the draft's `unplaced` leaves only #98.

## Draft of the append

The build appends these to `planning/backlog.md` at step 5, as the draft did: the `**Verified:**` paragraph after the last one (before "How to use this file:"), the Moves row after move 11's, the two `## Order` rows after row 14, and the two sections after section 14 (before `## Singles`). #900 is the umbrella's stand-in, replaced at step 7.

```markdown
**Verified:** 2026-12-17 against 9 open issues · **Produced by:** a read of the two open issues the file did not place (#96, #99) and their comments, and the singles' activity since the last pass (none) · #96's premise read on `origin/main`: `CLAUDE.md` still sends the reader to a "Quarto with Typst" section of `research/table-engine.md`, which now only links `research/table-quarto-typst.md`, and #12's and #36's bodies cite the same section · #99's premise read on `origin/main`: `DESCRIPTION` has no `Config/DOI`, while `inst/CITATION` and the shared citation workflow already read it · lt on CRAN still 0.5, so #80 still waits · `research_check.sh`: no file flagged · open issues and pull requests searched in the conventions repo and the shared workflows repo for `Config/DOI`: the coordinator's allowlist work gives chef a release row with a DOI, decided by the owner on 2026-12-17 · the sweep's own issue, #98
```

```markdown
| - [ ] 12 | #900 | 15, 16: Typst pointers, Config/DOI (2 issues) | open | C | — | sonnet |
```

```markdown
| 15 | #900 | Typst pointers: #96 | 1 | whether `CLAUDE.md`'s "Names are proposed in that file" is fixed too: the owner's answer at this sweep's go | — | one `CLAUDE.md` sentence, in move 12's PR, and two issue bodies edited on GitHub point at a section that moved |
| 16 | #900 | Config/DOI: #99 | 1 | — | likely | one `DESCRIPTION` field that `inst/CITATION`, the citation workflow and the release gate already read |
```

```markdown
### 15. Typst pointers

- [ ] Carried by move 12, #900

**Touches:** `CLAUDE.md`; the bodies of #12 and #36, edited on GitHub

#96: the Quarto with Typst findings moved to `research/table-quarto-typst.md` when move 7 split the table-engine research, and three pointers still name a "Quarto with Typst" section of `research/table-engine.md`: `CLAUDE.md`'s engine paragraph, #12's body and #36's body. Each is pointed at `research/table-quarto-typst.md`, "What chef would supply to print through Typst". The `CLAUDE.md` sentence changes in the PR; the two bodies are edited on GitHub before it merges, and the build checks both. Gate: the owner's answer at this sweep on the same paragraph's "Names are proposed in that file", which no longer resolves either.

### 16. Config/DOI

- [ ] Carried by move 12, #900

**Touches:** `DESCRIPTION`, `NEWS.md` (a bullet under the development heading); `CITATION.cff` is rewritten by the citation workflow on the merge, not by the build

#99: add `Config/DOI` with chef's Zenodo concept DOI (the one that resolves to the latest version), read from chef's Zenodo record, as the sibling packages carry theirs, just before `Config/testthat/edition` (away from the `Version` and `Date` lines a release rewrites). `inst/CITATION` already reads the field and the citation workflow already writes `doi` from it, so nothing else changes in this repo. No gate: the owner decided on 2026-12-17 that chef's coordinator release row carries the DOI, so a release cut after this field lands passes the release gate once that row is in.
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
