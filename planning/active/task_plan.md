# Task: Backlog sweep 2026-12-25 (#118)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 2 batches, 0 closures, 4/5 placed

## Decided at the gate

No plan gate in this pane: the plan was drafted for the coordinator's plan gate, which passes a sweep plan that counts 0 closures like any clean plan. Umbrella filed as #120 (2026-12-27), in place of the stand-in #9016. Mechanism decided while drafting (2026-12-25, the planning session):

- #115 and #116 (both filed 2026-12-24, since the last pass) share one new move (move 16), as two batches (20 for #116, 21 for #115): every earlier move is ticked, so they can join no open move, and as singles nothing would start them. They go in one move, not two, because both edit `tests/testthat/test-chf_lt.R`, `R/chf_lt.R`, `research/table-functions.md` and `NEWS.md`, and both are proved by one browser check of a `chf_lt()` page with a filter open: two moves would clash on those files and pay for that check twice. (After the Plan review both Touches lines also name `man/chf_lt.Rd`, five files in all; batch 20 edits `R/chf_lt.R` and `man/chf_lt.Rd` only if a rule moves into `lt_css()` or the documentation gains a limit.)
- Two batches, not one: the remedies share nothing (a stylesheet rule for #116; for #115 a choice between lt and a script of chef's own), and batch 21 carries a gate batch 20 does not.
- Batch 21's gate (chef leaves the filters to lt, or reads the cells' text in its own script) is left to move 16's own plan, as batch 19's was: it decides how that move is built, not where the issue sits. Posting anything to lt stays the owner's word. Batch 20's choice between the issue's two remedies is mechanism, for the move's plan, so its gate is `—` and its `headless` cell `likely`.
- Model `opus` for move 16 (the rubric's default, multi-file code with real design choices: which box scrolls decides where the frozen columns stick, and batch 21 reads lt's head before choosing).
- No closures: both premises hold on `origin/main` (measured in `findings.md`), and #12 and #36 still wait on what they named. #115's CSV ask is met on lt's GitHub head but not in a release chef can require, and its two filter asks are not met, so it stays open.
- No `### Singles, tracks and closures` list for this pass: #12 and #36 stay in `## Singles` as written, as the last pass left them.
- The umbrella's stand-in number in the draft is #9016; the build writes the real number in its place.
- After the Plan review (`review-plan.md`: 1 blocker, 0 owner forks), folded into the draft, the umbrella body and this report: the claim that `chf-frozen` comes only with `cols_freeze_left` above 0 was false (`chf_lt()` freezes through `chf_lt_freeze()` for every table, and the script adds the class at k = 0), so batch 20 now says the issue's selector reaches every `chf_lt()` table in a knit and misses only a page without chef's script, and checks frozen columns and none because they stick to whichever box scrolls; both batches touch `man/chf_lt.Rd`, and batch 20 `tests/testthat/helper-render.R`, whose Bootstrap 5 page lacks pkgdown's rule; batch 20's article check named a local `pkgdown::build_article()` or the PR's pkgdown build (since code-check round 3, a local build after installing the branch alone: the PR's pkgdown job publishes no page); lt's development version is 1.0.3 with its NEWS headed 1.1, its NEWS names the exports, not the filters, and its export fix followed an lt issue on the tags in exports; batch 21's gate now says what readers see under each option, that (b) leaves the CSV to lt too, what (b) costs and that either can be changed; the knowledge-base issue, not its article, is closed.

## The report

### Proposed closures

None.

### Moves and batches

Moves 1 to 15 are all ticked; one new move.

**Move 16** (new, umbrella to be filed): batches 20 and 21, 2 issues. State `open: start here`, lane A, waits on nothing, model `opus` (rubric: the default, multi-file code with real design choices).

- **Batch 20, a filter box on a pkgdown page: #116.** Touches `inst/chf_lt/chf_lt.css`, `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `tests/testthat/helper-render.R`, `research/table-functions.md`, `NEWS.md`. Gate: none for the owner; the choice between the issue's two remedies (the table no longer the scrolling block, or a minimum height while a filter is open) is the move plan's (`headless`: likely). Why here: one stylesheet rule for the table pkgdown turns into a scrolling block, checked in a browser with the frozen columns. Measured on `origin/main` (e57c6bd) with pkgdown 2.2.0: its `BS5/assets/pkgdown.scss` sets `main table { display: block; overflow: auto; }`; nothing in `inst/chf_lt/chf_lt.css` or chef's `lt_css()` rules sets `display` or `overflow`; chef's stylesheet selects on `chf-frozen`, which chef's script adds to every `chf_lt()` table in a knit, frozen columns or none (`chf_lt()` calls `chf_lt_freeze()` for every table, and `chf_lt.js` takes k = 0), so the issue's selector reaches a table with no frozen columns and misses only a page without chef's script. The frozen columns stick to whichever box scrolls, so the fix is checked with them and without. The tests' Bootstrap 5 page (`render_bs5_page()` in `tests/testthat/helper-render.R`) lacks pkgdown's `main table` rule. chef's own Get started article carries a `chf_lt()` table (`vignettes/chef.Rmd`), checked through a local `pkgdown::build_article()` or the PR's pkgdown build.
- **Batch 21, HTML cells in the filter and the CSV: #115.** Touches `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`, `DESCRIPTION`, and `inst/chf_lt/chf_lt.js` only under (b). Gate, for move 16's own plan: (a) chef leaves the filters to lt, listing the filters' reading of the source as a limit in `chf_lt()`'s documentation and keeping the finding as an `upstream-draft` issue in the conventions repo (no fork of lt); readers still see tags in the checklist until lt changes, and the CSV reads as text from lt's next release. Or (b) chef's own script makes the checklist and the expression filter read the cells' text now; an lt update can break it, and the CSV still waits on lt. Either can be changed later; posting a report to lt is the owner's word (`headless`: —). Why here: the same filter popover and test file as batch 20, and one browser check for both. Measured: `chf_lt()` documents `lt::lt_html()` and touches neither the filter nor the CSV; lt 1.0 is the CRAN release (crandb, 2026-12-25); lt's development version (`DESCRIPTION` 1.0.3, its NEWS headed 1.1) merged an lt pull request on 2026-12-24, after a now-closed lt issue reported the tags in exports, that turns raw-HTML cells into text in CSV and RTF exports; it changes lt's export script, which the download button calls, and not its filter script, and its NEWS names the exports, not the filters. `DESCRIPTION` changes only to raise the floor to the first lt release on CRAN that carries the fix.

Outside work: no lt issue or pull request, open or closed, on the filters over HTML cells, or on a filter clipped by its table (the export half was reported and fixed upstream, as above); the staticimports forwarder issue sends `my_dt_table()` to `chf_lt()`, so reports meet both issues through it too; a knowledge-base article that met both (its issue closed on 2026-12-24) prints its issue numbers as plain text until #115 is settled; nothing in flight edits `R/chf_lt.R` or `inst/chf_lt/`. No chef track.

### Ranked top three

1. Move 16, batch 20 (#116): chef's own Get started page shows the clipped filter today, as does every pkgdown article with a `chf_lt()` table; no gate.
2. Move 16, batch 21 (#115): a column shown as HTML, which `chf_lt()` itself documents, filters and downloads its tags; half of it waits on lt's next release.
3. #12 (single): the List of Tables lists no `chf_kable()` table; a feature of its own, waiting on a design choice.

#36 (single) stays behind them: three upstream reports, each needing the owner's word and a re-run on the latest Quarto pre-release. No issue recurred since it was filed, so the recurrence rule moves nothing.

### The waits

None: every move is ticked, and the backlog parser's `issuewaits` lists no wait.

### What claimed branches already build

None: no move is open, so no move is claimed. The only claimed issue is this sweep's own.

### Lanes the pass makes

`lanes` over the draft prints nothing and exits 0: move 16 is the only open move, so no clash, no `LANES-NEW` line, no row's `waits on` changes, and no older Touches line is narrowed.

### Open pull requests no move owns

None: the repo has no open pull request (0 compared).

### Research issues

None: the research check flags no file.

### Umbrella for move 16, as drafted for the report

Filed as #120 with this title and this body's head (the If-we-do-it line, the pointer and the split sentence); the generator added a `**Waits on:**` line to that head, and its batch sections were generated from `planning/backlog.md` (the backlog parser's `umbrella 16`), so they carry the file's wording: the `## Order` row's why-here, the Touches paths without the bracketed notes, and each batch's prose, Done-when and gate as the file's section states them (in code-check round 4 the head's If-we-do-it line was reworded on #120 to hold under either gate option of batch 21, since neither makes the CSV read as text before lt's next release; corrected in code-check rounds 2 and 3: section 21 gained its Done-when, and section 20's article check names the frozen case only and a local `pkgdown::build_article()` run after installing the branch, not the PR's pkgdown job, which publishes no page).

Title: `Backlog move 16: chf_lt() filters on a pkgdown page and over HTML cells`

Body:

````markdown
**If we do it:** a reader of a `chf_lt()` table can open a column's filter on a pkgdown page however few rows are left, and filter or download a column shown as HTML by the words it shows. **If we never do:** on a pkgdown page the filter's box is cut off once a filter leaves few rows, and a column shown as HTML lists and matches its tags in the filter and carries them into the CSV, so such a column gives up its links or its code font.

Sections 20 and 21 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 16, and places it nowhere in `planning/backlog.md`.

## Batch 20: A filter box on a pkgdown page

**Why here:** pkgdown's Bootstrap 5 stylesheet sets `main table { display: block; overflow: auto; }`, so in an article the table itself is the scrolling block, and lt opens a column's filter inside the table's header, where the box is clipped to the table's height (293 px of box in 129 px of table once a filter leaves a row or none) and cut off sideways near the right edge of a narrow screen. One stylesheet rule fixes it, and it shares the filter popover, the test file and the browser check with batch 21.

**Touches:** `inst/chf_lt/chf_lt.css` (keep the table from being the scrolling block and let the wrapper scroll sideways, or give the table a minimum height while a filter is open; in a knit chef's script adds `chf-frozen` to every `chf_lt()` table, frozen columns or none, so a rule on that class reaches all of them), `R/chf_lt.R` and `man/chf_lt.Rd` (only if a rule moves into `lt_css()` or the documentation gains a limit), `tests/testthat/test-chf_lt.R`, `tests/testthat/helper-render.R` (its Bootstrap 5 page lacks pkgdown's `main table` rule, which the helper or the test adds), `research/table-functions.md` (where `chf_lt()`'s stylesheet is recorded), `NEWS.md` (a new development heading, since the file opens with the 0.4.4 release, and a bullet under it).

**Done when:** a browser test on a page carrying pkgdown's rule shows the whole filter box of a column after another filter leaves no row, at a wide and a narrow width, with and without frozen columns (which stick to whichever box scrolls), and the frozen columns stay put when the box scrolls sideways; and chef's own Get started article, which carries a `chf_lt()` table, shows the same in a local `pkgdown::build_article()` or the PR's pkgdown build.

**Decided at the gate:** nothing for the owner: which of the two remedies is mechanism, decided by the plan.

| issue | title |
|---|---|
| #116 | chf_lt(): on a pkgdown page the filter box is cut off when few rows are left |

## Batch 21: HTML cells in the filter and the CSV

**Why here:** a column shown with `lt::lt_html()`, which `chf_lt()` documents, lists each cell's HTML source in its filter's checklist, matches a word that appears only in a tag in an expression filter, and carries the tags into the downloaded CSV. All three are lt's own behaviour. lt's development version (1.0.3, its NEWS headed 1.1, not on CRAN) already writes raw-HTML cells to its CSV and RTF exports as text, through an lt pull request merged on 2026-12-24 after an lt issue reported the tags in exports; that change is to lt's export script and not its filters, so the plan re-tests the checklist and the expression filter against lt's development version before deciding.

**Touches:** `R/chf_lt.R` and `man/chf_lt.Rd` (the documentation's list of limits), `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`, `DESCRIPTION` (only to raise the floor to the first lt release on CRAN that carries the export fix, once it is there); `inst/chf_lt/chf_lt.js` only under (b) below.

**Done when:** the issue's reprex, read in a browser against the lt the PR requires, shows what the checklist, an expression filter and the CSV hold for the HTML column, and the result matches the choice below: under (a) the documentation names each part lt still reads from the source, and an `upstream-draft` issue in the conventions repo holds the reprex; under (b) the checklist and an expression filter read `a` and `b`, not the tags.

**Decided at the gate:** (a) chef leaves the filters to lt: `chf_lt()`'s documentation lists the filters' reading of the source as a limit, and the finding is kept as an `upstream-draft` issue in the conventions repo, as there is no fork of lt. Readers then still see the tags in the checklist, and a word in a tag still matches, until lt changes, so a report still gives up a column's links or code font where readers filter it; the CSV reads as text from lt's next release. Or (b) chef's own script makes the checklist and the expression filter read the cells' text now: readers see the words at once, but the script reaches into how lt builds its filters, which an lt update can break, and the CSV still waits on lt's next release. Either can be changed later: (a) can become (b) at no cost, and (b) is removed once lt does it. Posting a report to lt is the owner's word either way.

| issue | title |
|---|---|
| #115 | chf_lt(): a column shown as HTML puts its tags in the filter and the CSV |
````

### Placed count

Frozen set: 5 open issues (#12, #36, #115, #116, #118). Batched: 2 (#116 in batch 20, #115 in batch 21). Singles: 2 (#12, #36). The sweep's own issue: 1 (#118, named on the `**Verified:**` line, exempt by number). Closed: 0. Transferred: 0. On a track: 0. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing (pre-scanned at the park: clean).

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse when that section is missing or empty
- [x] `git fetch -q origin && git merge origin/main`, then `/backlog-sweep` step 5 (re-list against the frozen set, then apply `findings.md`'s `## Draft of the append` to `planning/backlog.md`, applying each `GO-CLOSED` and leaving each `GO-NEW` for the next pass; the coverage check with `SWEEP_ISSUE=118`), then step 6 (draft the umbrella body from this file to `$GD/umbrella_16.md` after the go stamp, `UMBRELLAS=1`, and scan)
- [x] Step 7: file the umbrella with the title and head above and batch sections generated from the file (the Plan review already ran at the park: `review-plan.md`); write its number in place of #9016 in the Moves row, both `## Order` rows and both carry lines; run the tick check, the lanes and the model check. No closure to comment on
- [x] Step 8 on this branch, never the default branch: `prwaits`/`unwait`, then commit `Backlog pass: 1 moves, 2 batches, 0 closures`; no answer ledger (this repo keeps none)
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, `git fetch -q origin && git merge origin/main` again, then `/gh-pr-push`, the PR body carrying `Closes #118` outside any code span (no agreed closures); no version bump (`planning/` only)

## Validation

- [ ] Tests pass (no package file changes: the PR's R CMD check run)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: step 5's coverage check prints `COVERAGE: all 5 frozen issues placed` (with #118 exempt); step 6's scan prints `SCAN: clean`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; the backlog parser's `lanes` prints no `CLASH` or `UNKNOWN`; the backlog parser's `next` names move 16.
