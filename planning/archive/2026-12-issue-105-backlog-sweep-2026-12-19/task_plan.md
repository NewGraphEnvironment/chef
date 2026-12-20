# Task: Backlog sweep 2026-12-19 (#105)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 2 moves, 2 batches, 0 closures, 5/6 placed

## Decided at the gate

No plan gate in this pane: the plan was drafted for the coordinator's plan gate, which passes a sweep plan that counts 0 closures like any clean plan. Mechanism decided while drafting (2026-12-19, the planning session):

- #80 leaves `## Singles` for a move of its own (move 13): lt 1.0 was published on CRAN on 2026-12-19, the release #80 waited on, and lt's GitHub head, which chef's checks install through `Remotes:`, moved on to its next version (1.0.1) the same day.
- #103 (filed since the last pass) and #78 (a single since 2026-12-01) form one batch in a second move (move 14): both are scripts in `research/table-engine/` that write the harness's result files, read by no package code, so one review of the harness covers both. As singles nothing would start them.
- Two moves, not one: they share no file (`lanes` prints `FREE 13 14`), move 13 has nothing for the owner to decide and can run now, while move 14's batch carries #78's scope question. One move would hold the lt change at that question.
- #78's write mechanism is decided as a merge by the `file` column, as `run_engines.R`'s `write_row()` already does for `results.csv`, not a refusal to write: mechanism, written into batch 18. Whether the six unchecked kableExtra PDFs from #10 get rows is scope, left as batch 18's gate for move 14's own plan.
- `#103`'s fix does not re-run the probe: the issue says so, and nothing in `research/` reads the column.
- Model `sonnet` for both moves (the rubric's "small fixes", "well-specified work").
- No closures: every open issue's premise holds on `origin/main` or waits on something still open (#12, #36).
- The umbrellas' stand-in numbers in the draft are #9013 and #9014; the build writes the real numbers in their place.
- After the Plan review (`review-plan.md`, 0 blockers, 0 owner forks), folded into the draft, the umbrella bodies and this report: batch 17 also touches `research/table-functions.md` (its Imports line names `Remotes: yihui/lt`); both the fpr and the staticimports forwarder issues carry the stale lt sentence, and the build edits both bodies before its PR merges, worded true on both sides, as section 15 did; the build waits for Posit Package Manager to list lt 1.0 before pushing (it served 0.5 at 18:15 UTC), proves the install line with `pak::pkg_deps()`, adds a development heading to `NEWS.md`, keeps `xfun (>= 0.63)` on purpose. Batch 18 keeps `check_outputs.R`'s `pdfs <- sort(` line as the boundary `probe_typst_columns.R` cuts at, names `checks_quarto.csv` beside `checks.csv`, states each fix's proof (a fresh-worktree run keeps 98 + 13 web rows; one subset run of the probe), and says the gate's default under a merge by key. The "why here" cells name the shared cost (one plan, PR and review for two fixes needing one harness setup), not the topic.

## The report

### Proposed closures

None.

### Moves and batches

Moves 1 to 12 are all ticked; two new moves.

**Move 13** (new, umbrella to be filed): batch 17, 1 issue. State `open: start here`, lane A, waits on nothing, model `sonnet` (rubric: small fixes with tests in place).

- **Batch 17, lt from CRAN: #80.** Touches `DESCRIPTION`, `NEWS.md`, `research/table-functions.md`, and the fpr and staticimports forwarder issue bodies, edited on GitHub. Gate: none (`headless`: likely). Why here: lt 1.0 was published on CRAN on 2026-12-19 (Yihui Xie, imports `xfun (>= 0.64)`) and its NEWS lists what `chf_lt()` passes: `filter = "auto"` (now lt's default), the `@scope` rules of `lt_css()`, a pager size of `Inf`, and `download = list(formats = "csv")`. `DESCRIPTION` on `origin/main` reads `lt (>= 0.5.32)` with `Remotes: yihui/lt`; the build drops the `Remotes:` entry and raises the floor to `lt (>= 1.0)`, with a `NEWS.md` bullet under the development heading. Measured: chef's last `R CMD check` on `main` (2026-12-18) passed against lt's GitHub head of that day, and lt's head is now 1.0.1, "start the next version". `xfun (>= 0.63)` stays: lt 1.0 requires 0.64 itself. `NEWS.md` opens with `# chef 0.4.2`, so the build adds the development heading. The README's install line (`pak::pak("NewGraphEnvironment/chef")`) is checked with `pak::pkg_deps()` on the branch, not changed. Before pushing, the build waits until Posit Package Manager lists lt 1.0: the shared check workflow installs from it, and at 18:15 UTC it still served 0.5 for both source and Ubuntu noble. Outside work: the fpr and staticimports forwarder issues each say, in their bodies, that chef installs lt from GitHub until lt 0.6 is on CRAN; both are edited on GitHub before the PR merges, worded true on both sides of the merge (our own repos, so no ask), and the build checks both.

**Move 14** (new, umbrella to be filed): batch 18, 2 issues. State `open`, lane B, waits on nothing, model `sonnet` (rubric: small fixes).

- **Batch 18, the research harness's result files: #78, #103.** Touches `research/table-engine/check_outputs.R`, `research/table-engine/probe_caption_low.R`, and `checks.csv` and `checks_quarto.csv` only if a run is committed. Gate: whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv`; under a merge by key a run adds them unless the code leaves them out on purpose, and six rows can be removed later (`headless`: —). Why here: two one-script fixes needing the same harness setup (pdftools, the committed PDFs), read by no package code: one plan, PR and review for both. Constraint: `probe_typst_columns.R` (lines 39-41) loads `check_outputs.R`'s functions by cutting at the first line starting `pdfs <- sort`, so that line stays. Proof: a run in a fresh worktree (no web pages) keeps the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv`, in the file's row order; one subset run of the probe to a temporary file shows the new `again`. Measured on `origin/main`: `check_outputs.R` still writes `checks.csv` (line 253) and `checks_quarto.csv` (line 271) whole from `list.files()` of what is on disk; of the committed PDFs it reads, six kableExtra ones have no row (the six #78 names). `probe_caption_low.R` line 229 sets `again = any(grepl("again", pages_text, fixed = TRUE))`, and line 78 of its prose holds "against"; `again` is TRUE in all 49 rows of `results_caption_low.csv`, and the two sibling results files carry it too (42 rows each, 2 FALSE); no research page reads it. Outside work: none; an organisation code search finds both scripts only in this repo.

### Ranked top three

1. Move 13 (#80): lt's GitHub head moved to its next version today, the exact risk #80 names (a commit there can fail chef's checks with no commit in chef, as on 2026-12-15).
2. Move 14 (#78, #103): a re-run of the PDF checker on a machine without the gitignored inputs drops committed evidence silently.
3. #12 (single): the List of Tables lists no `chf_kable()` table; a feature of its own, waiting on a design choice.

No issue recurred since it was filed, so the recurrence rule moves nothing.

### Lanes the pass makes

`FREE 13 14`: no `LANES-NEW` line, so no clash, no row's `waits on` changes, and no older Touches line is narrowed.

### Research issues

None: `research_check.sh` flags no file.

### Umbrella for move 13, as step 7 will file it

Title: `Backlog move 13: lt from CRAN`

Body:

```markdown
**If we do it:** chef installs lt from CRAN, so `R CMD check` and every install read a released lt, and a commit on lt's default branch can no longer change what chef's checks see. **If we never do:** chef keeps installing lt's GitHub head, which moved on to its next version the day lt 1.0 reached CRAN, and a change there can fail chef's checks with no commit in chef, as it did on 2026-12-15.

Section 17 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 13, and places it nowhere in `planning/backlog.md`.

## Batch 17: lt from CRAN

**Why here:** lt 1.0 was published on CRAN on 2026-12-19 and carries what `chf_lt()` uses: `filter = "auto"`, the `@scope` rules of `lt_css()`, a pager size of `Inf` and `download = list(formats = "csv")`. #80 waited only on that release.

**Touches:** `DESCRIPTION` (drop `Remotes: yihui/lt`, raise the floor to `lt (>= 1.0)`; `xfun (>= 0.63)` stays, since lt 1.0 requires 0.64 itself), `NEWS.md` (a development heading, then a bullet saying lt installs from CRAN), `research/table-functions.md` (its Imports line names `Remotes: yihui/lt`). `CITATION.cff` is rewritten by the citation workflow on the merge. The fpr and staticimports forwarder issues each say chef installs lt from GitHub: both bodies are edited on GitHub before the PR merges, worded true on both sides of the merge, and the build checks both, since the diff does not show them.

**Before pushing:** wait until Posit Package Manager, which the shared check workflow installs from, lists lt 1.0 (it served 0.5 on 2026-12-19); until then the check cannot resolve the new floor.

**Done when:** the PR's `R CMD check` passes with lt from CRAN, and `pak::pkg_deps()` on the branch resolves lt 1.0 from CRAN, so the README's install line still works.

**Decided at the gate:** nothing to decide.

| issue | title |
|---|---|
| #80 | Drop Remotes: yihui/lt once lt 0.6 is on CRAN |
```

### Umbrella for move 14, as step 7 will file it

Title: `Backlog move 14: the research harness's result files`

Body:

```markdown
**If we do it:** re-running the harness's PDF checker on any machine keeps the rows it could not re-check, and the low-caption probe's `again` column says whether the closing sentence printed. **If we never do:** a re-run on a machine without the gitignored inputs silently drops committed evidence, and `again` reads TRUE whenever the probe's prose prints, whatever printed after the table.

Section 18 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 14, and places it nowhere in `planning/backlog.md`.

## Batch 18: the research harness's result files

**Why here:** two one-script fixes in `research/table-engine/` that need the same harness setup (pdftools, the committed PDFs) and are read by no package code, so one plan, PR and review covers both. `check_outputs.R` rewrites `checks.csv` and `checks_quarto.csv` whole from the files on disk; it merges by the `file` column instead (unique in both files), keeping every row whose input it did not read this run, as `run_engines.R`'s `write_row()` keeps the rows it did not write, and keeping the file's row order. `probe_typst_columns.R` loads `check_outputs.R`'s functions by cutting its source at the first line starting `pdfs <- sort`, so that line stays the start of the file loop. `probe_caption_low.R` sets `again` from any "again" in the pages' text, and its own prose holds "against"; it matches the closing sentence instead, as `rows_split()` in `tests/testthat/helper-render.R` finds "After the table:". The full probe is not re-run: `again` is TRUE in all 49 rows of `results_caption_low.csv`, and no page in `research/` reads the column, there or in the two sibling results files that carry it.

**Touches:** `research/table-engine/check_outputs.R`, `research/table-engine/probe_caption_low.R`; `checks.csv` and `checks_quarto.csv` only if a run is committed.

**Done when:** a run of `check_outputs.R` in a fresh worktree, which has no web pages, keeps the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv`, and reports any re-read row whose values changed rather than committing it silently; one subset run of `probe_caption_low.R` to a temporary file shows `again` TRUE where the closing sentence prints.

**Decided at the gate:** whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv`. Under a merge by key a run adds them unless the code leaves them out on purpose, and six rows added can be removed later. Merging by key rather than refusing to write is the plan's to decide: it is how the harness's other writer already works.

| issue | title |
|---|---|
| #78 | check_outputs.R drops rows from committed checks when their inputs are missing |
| #103 | probe_caption_low.R's again column also matches "against" in the prose |
```

### Placed count

Frozen set: 6 open issues (#12, #36, #78, #80, #103, #105). Batched: 3 (#80 in batch 17; #78 and #103 in batch 18). Singles: 2 (#12, #36). The sweep's own issue: 1 (#105, named on the `**Verified:**` line, exempt by number). Closed: 0. Transferred: 0. On a track: 0. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing (pre-scanned at the park: clean).

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse when that section is missing or empty
- [x] `git fetch -q origin && git merge origin/main`, then `/backlog-sweep` step 5 (re-list against the frozen set, then apply `findings.md`'s `## Draft of the append` to `planning/backlog.md`, applying each `GO-CLOSED` and leaving each `GO-NEW` for the next pass; the coverage check with `SWEEP_ISSUE=105`), then step 6 (draft both umbrella bodies from this file to `$GD/umbrella_13.md` and `$GD/umbrella_14.md` after the go stamp, `UMBRELLAS=2`, and scan)
- [x] Step 7: file both umbrellas with the titles and bodies above (the Plan review already ran at the park: `review-plan.md`); write their numbers in place of #9013 and #9014 in the Moves rows, the two `## Order` rows and the two carry lines; run the tick check, the lanes and the model check. No closure to comment on
- [x] Step 8 on this branch, never the default branch: `prwaits`/`unwait`, then commit `Backlog pass: 2 moves, 2 batches, 0 closures`; no answer ledger (this repo keeps none)
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive`, `git fetch -q origin && git merge origin/main` again, then `/gh-pr-push`, the PR body carrying `Closes #105` outside any code span (no agreed closures); no version bump (`planning/` only)

## Validation

- [ ] Tests pass (no package file changes: the PR's R CMD check run, read on the PR after this archive)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: step 5's coverage check prints `COVERAGE: all 6 frozen issues placed` (with #105 exempt); step 6's scan prints `SCAN: clean`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `backlog_moves.sh lanes` prints `FREE 13 14`; `backlog_moves.sh next` names move 13.
