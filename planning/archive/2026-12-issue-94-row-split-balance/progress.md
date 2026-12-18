# Progress — Backlog move 11: a row-split check that sees any moved line (#94)

## Session 2026-12-17

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `94-backlog-move-11-a-row-split-check-that-s` off origin/main
- Scaffolded PWF baseline from issue #94 with the drafted phases
- Measured the band above each page's first id, and tried the new rule on scratch prints (`findings.md`); no package file changed
- Next: parked 2026-12-17; paste the block under ### Resume into a fresh session

### Resume

```
Continue chef#94 from its parked PWF baseline. Repo ~/Projects/repo/chef, branch `94-backlog-move-11-a-row-split-check-that-s`,
parked 2026-12-17 by `/planning-init chef#94 park review`, branched from origin/main at b7e98b3.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/chef && git fetch -q origin
git worktree list | grep -F '[94-backlog-move-11-a-row-split-check-that-s]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-94 94-backlog-move-11-a-row-split-check-that-s and cd there
git checkout 94-backlog-move-11-a-row-split-check-that-s   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only b7e98b38be1dc24253820ed5d67663fdee76d853 origin/main -- tests/testthat/helper-render.R tests/testthat/test-chf_kable.R data-raw/testdata_fiss.R data-raw/vignette_paged.R   # plan files that moved on main since the park
git diff --name-only b7e98b38be1dc24253820ed5d67663fdee76d853 origin/main -- research/table-engine/probe_caption_low.R R/chf_kable.R planning/backlog.md inst/testdata/fiss_sample_sites.csv   # plan files that moved on main since the park
git diff --name-only b7e98b38be1dc24253820ed5d67663fdee76d853 origin/main -- inst/testdata/README.md vignettes/chef.Rmd vignettes/figures/paged-1.png vignettes/figures/paged-2.png   # plan files that moved on main since the park
git diff --name-only b7e98b38be1dc24253820ed5d67663fdee76d853 origin/main -- vignettes/figures/paged-provenance.dcf man/figures/README-paged.png   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-94.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/94 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-17 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-17 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #94 outside a code span (add it with
gh pr edit if not), wait for the PR's checks in one foreground Bash call with a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-18

- Resumed: `origin/main` merged (only `planning/backlog.md`'s move 4 had moved), decision 1 read from the issue (a), #89 free
- Completed: `rows_split()` balances characters; `text_fold()`; four tests of the check; its callers; #89's body
- The old rule on the new tests' cases, against the new (stored macOS prints): a moved line 8 of 13 PSCIS boundaries and 9 of 10 of the example table's, the new rule all 23; a lone "width" or "7" 0 of 23, the new rule 23; a line moved past a page 3 of 21, the new rule 21; the first page's last line lost 0 of 2, the new rule 2
- With rows allowed to break: PSCIS 13 (old 9), the example table 12 (old 9). Unsplit prints: 0 on both, the low table and a five-row table
- A print of quotes, dashes, an ellipsis, abbreviations, fractions, a URL and `<`, `>`, `&` in cells balances; emphasis, math, code and a backslash do not, as the helper's comment says
- Next: Phase 2

## Phase 2, 2026-12-18

- Completed: the pick rule lives in `data-raw/testdata_fiss.R`, which no longer sources the test helper. The script was not run (it reads the live catalogue): it parses, the moved rule finds no row on the committed CSV and finds a repeated row planted in it, and the CSV is unchanged
- `data-raw/vignette_paged.R` ran to its end at d145818 (120 rows, PDF pages 3 to 13 of 13): all three PNGs byte-identical, so the provenance file was restored
- lintr: no lint on the touched files, on main or on the branch (`.lintr` leaves `data-raw/` out, so this says nothing of its two scripts)
- Commits: 49ace6a (Phase 1), d145818
- Next: `/code-check branch`, archive, PR

## Validation, 2026-12-18

- The full suite passes on macOS (one skip, a Linux-only test)
- `/code-check branch`: four rounds, two findings, one, two and none. None was in what the check returns: a suppressed failure message, and comments that said more than the code does. Round 4 moved text across page boundaries at 432 heights on the stored prints: every cut through a row was seen
