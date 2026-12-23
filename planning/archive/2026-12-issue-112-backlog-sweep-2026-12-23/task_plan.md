# Task: Backlog sweep 2026-12-23 (#112)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 1 batches, 0 closures, 3/4 placed

## Decided at the gate

No plan gate in this pane: the plan was drafted for the coordinator's plan gate, which passes a sweep plan that counts 0 closures like any clean plan. Mechanism decided while drafting (2026-12-23, the planning session):

- #111 (filed 2026-12-22, since the last pass) gets a move of its own (move 15, batch 19), not a place among the singles: every earlier move is ticked, so it can join no open move, and as a single nothing would start it. This repo has given one-issue work a move before (moves 8, 9, 13).
- Batch 19's gate (chef encodes lt's icons in its own output, or leaves the fix to lt) is left to move 15's own plan: it decides how that move is built, not where the issue sits. Posting anything to lt stays the owner's word.
- Model `sonnet` for move 15 (the rubric's "small fixes" with tests in place: one string rewrite in `knit_print.chf_lt()` and a render test beside the existing ones).
- No closures: #111's premise holds on `origin/main` (measured below), and #12 and #36 still wait on what they named.
- The umbrella's stand-in number in the draft is #9015; the build writes the real number in its place.
- After the Plan review (`review-plan.md`, 0 blockers, 0 owner forks), folded into the draft, the umbrella body and this report: batch 19 also touches `research/table-functions.md`, which records `chf_lt()`'s `knit_print()`; `NEWS.md` needs a new development heading; the batch says the rewrite covers a page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` one, since lt writes its icon stylesheet once a knit, with the first interactive lt table (corrected by code-check round 2: a bare `lt::lt()` table printed first leaves it to the `chf_lt()` table); the Done-when names what the browser reads back (each icon the reprex draws, its computed URL loaded as an image: code-check round 3 replaced a computed-style check, and round 4 cut an icon count the reprex does not draw and an SVG round-trip the prescribed quoting would fail) and a test from a fresh knit that also finds lt's five icon URLs; the Touches line leaves a URL lt has already encoded alone (round 4); the batch gate says what each choice changes for the owner and that the rewrite can be dropped; the lt finding is kept as an `upstream-draft` issue in the conventions repo, as there is no fork of lt. Declined: writing the frozen set to the git dir only when absent, since this skill's build order writes it from `findings.md` every time.

## The report

### Proposed closures

None.

### Moves and batches

Moves 1 to 14 are all ticked; one new move.

**Move 15** (new, umbrella to be filed): batch 19, 1 issue. State `open: start here`, lane A, waits on nothing, model `sonnet` (rubric: small fixes with tests in place).

- **Batch 19, chf_lt() icons in a self-contained page: #111.** Touches `R/chf_lt.R`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`. Gate, for move 15's own plan: chef rewrites lt's icon URLs in its own output now (pages show the icons from the next release; the rewrite can be dropped once lt ships them encoded), or changes nothing (self-contained pages, the installed vignette among them, keep grey squares until an lt release); the finding is kept as an `upstream-draft` issue in the conventions repo, as there is no fork of lt, and posting a report to lt is the owner's word (`headless`: —). Why here: one change to the string `knit_print.chf_lt()` returns covers every page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` one (lt writes its icon stylesheet only with the first interactive lt table a knit prints, which a `chf_lt()` table is and a bare `lt::lt()` table is not), proved by one self-contained render. Measured on `origin/main` (469304e) with lt 1.0, chef 0.4.3 and pandoc 3.9.0.2: `knitr::knit_print()` of `chf_lt(data.frame(a = 1:30, b = "x"))` returns a `knit_asis` string holding lt's stylesheet inline, with five unencoded `data:image/svg+xml,<svg` URLs; lt's installed `www/lt-interactive.css` holds them, `www/lt.css` none. The only dependency the output files in `knit_meta` is chef's own `chf_lt`, so the icons can be reached only in the returned string, as the issue says. Outside work: lt's GitHub head has not moved since its 1.0 release (2026-12-19), and no lt issue or pull request, open or closed, covers its icons in a self-contained page; the staticimports forwarder issue sends `my_dt_table()` to `chf_lt()`, so reports rendered self-contained meet the grey icons through it too; nothing in flight edits `R/chf_lt.R`.

### Ranked top three

1. Move 15 (#111): every self-contained page with a `chf_lt()` table shows grey squares for its controls today, and the staticimports forwarder will bring `chf_lt()` to more reports.
2. #12 (single): the List of Tables lists no `chf_kable()` table; a feature of its own, waiting on a design choice.
3. #36 (single): three upstream reports, each needing the owner's word and a re-run on the latest Quarto pre-release.

No issue recurred since it was filed, so the recurrence rule moves nothing.

### Lanes the pass makes

`lanes` over the draft prints nothing and exits 0: move 15 is the only open move, so no clash, no `LANES-NEW` line, no row's `waits on` changes, and no older Touches line is narrowed.

### Research issues

None: the research check flags no file.

### Umbrella for move 15, as step 7 will file it

Title: `Backlog move 15: chf_lt() icons in a self-contained page`

Body:

```markdown
**If we do it:** a `chf_lt()` table in a self-contained R Markdown or bookdown page shows its filter and download icons. **If we never do:** each icon is a small grey square in those pages, offline and online, unless a report encodes lt's icons itself.

Section 19 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 15, and places it nowhere in `planning/backlog.md`.

## Batch 19: chf_lt() icons in a self-contained page

**Why here:** lt 1.0 writes its control icons into the table's inline stylesheet as unencoded SVG data URLs, and what `knit_print()` returns for a `chf_lt()` table carries that stylesheet: five such URLs, whatever the table's controls. In a page rendered with `self_contained: true`, pandoc's embedding step reads the `<svg>` tags as HTML and rewrites their quotes, so each URL stops parsing. lt writes that stylesheet only with the first interactive lt table a knit prints, which a `chf_lt()` table is and a bare `lt::lt()` table is not, so one change to the string `knit_print.chf_lt()` returns covers the page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` table.

**Touches:** `R/chf_lt.R` (percent-encode `<`, `>`, `#`, `%`, and the quotes as `'`, in each SVG data URL of the returned output that still holds a raw `<`, leaving a URL lt has already encoded alone, and keeping its class and `knit_meta`, which `regmatches<-` would drop), `tests/testthat/test-chf_lt.R`, `research/table-functions.md` (where `chf_lt()`'s `knit_print()` is recorded), `NEWS.md` (a new development heading, since the file opens with the 0.4.3 release, and a bullet under it).

**Done when:** the issue's reprex, rendered self-contained and not, draws each icon it shows in both pages, checked in a browser by loading that icon's computed URL as an image, since a computed `url(...)` reads the same whether its SVG loads or not; and a test that starts from a fresh knit, restoring knitr's options as the existing render tests do, shows the returned output holds lt's five icon URLs, none of them unencoded, and keeps its class and `knit_meta`.

**Decided at the gate:** (a) chef rewrites the icon URLs in its own knit output: self-contained pages show the icons from chef's next release, and the rewrite can be dropped once lt ships encoded icons; or (b) chef changes nothing: self-contained pages, the installed Get started vignette among them, show grey squares until an lt release fixes it. Either way the finding is kept as an `upstream-draft` issue in the conventions repo, since there is no fork of lt; posting a report to lt is the owner's word.

| issue | title |
|---|---|
| #111 | chf_lt(): icons are grey squares in a self-contained page |
```

### Placed count

Frozen set: 4 open issues (#12, #36, #111, #112). Batched: 1 (#111 in batch 19). Singles: 2 (#12, #36). The sweep's own issue: 1 (#112, named on the `**Verified:**` line, exempt by number). Closed: 0. Transferred: 0. On a track: 0. None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing (pre-scanned at the park: clean).

## Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must not stand), and refuse when that section is missing or empty
- [x] `git fetch -q origin && git merge origin/main`, then `/backlog-sweep` step 5 (re-list against the frozen set, then apply `findings.md`'s `## Draft of the append` to `planning/backlog.md`, applying each `GO-CLOSED` and leaving each `GO-NEW` for the next pass; the coverage check with `SWEEP_ISSUE=112`), then step 6 (draft the umbrella body from this file to `$GD/umbrella_15.md` after the go stamp, `UMBRELLAS=1`, and scan)
- [x] Step 7: file the umbrella with the title and body above (the Plan review already ran at the park: `review-plan.md`); write its number in place of #9015 in the Moves row, the `## Order` row and the carry line; run the tick check, the lanes and the model check. No closure to comment on
- [x] Step 8 on this branch, never the default branch: `prwaits`/`unwait`, then commit `Backlog pass: 1 moves, 1 batches, 0 closures`; no answer ledger (this repo keeps none)
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, `git fetch -q origin && git merge origin/main` again, then `/gh-pr-push`, the PR body carrying `Closes #112` outside any code span (no agreed closures); no version bump (`planning/` only)

## Validation

- [ ] Tests pass (no package file changes: the PR's R CMD check run)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: step 5's coverage check prints `COVERAGE: all 4 frozen issues placed` (with #112 exempt); step 6's scan prints `SCAN: clean`; step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; the backlog parser's `lanes` prints no `CLASH` or `UNKNOWN`; the backlog parser's `next` names move 15.
