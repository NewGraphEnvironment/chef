# Progress — Backlog move 10: after lt: caption tip, pkgdown as_is, table-engine research (#86)

## Session 2026-12-15

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `86-backlog-move-10-after-lt-caption-tip-pkg` off origin/main
- Scaffolded PWF baseline from issue #86 with the drafted phases
- Next: parked 2026-12-15; paste the block under ### Resume into a fresh session

### Resume

```
Continue chef#86 from its parked PWF baseline. Repo <chef checkout>, branch `86-backlog-move-10-after-lt-caption-tip-pkg`,
parked 2026-12-15 by `/planning-init chef#86 park review`, branched from origin/main at 9b00b56.
Run these in order, and stop at the first that fails; each failure means what it says:

cd <chef checkout> && git fetch -q origin
git worktree list | grep -F '[86-backlog-move-10-after-lt-caption-tip-pkg]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-86 86-backlog-move-10-after-lt-caption-tip-pkg and cd there
git checkout 86-backlog-move-10-after-lt-caption-tip-pkg   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 9b00b560f6f8fdf07cb7c4345c5655571ced0c7b origin/main -- R/chf_caption.R R/chf_lt.R man/chf_caption.Rd tests/testthat/test-chf_caption.R vignettes/chef.Rmd _pkgdown.yml CLAUDE.md   # plan files that moved on main since the park
git diff --name-only 9b00b560f6f8fdf07cb7c4345c5655571ced0c7b origin/main -- NEWS.md README.md research/table-engine.md research/table-functions.md research/README.md   # plan files that moved on main since the park
git diff --name-only 9b00b560f6f8fdf07cb7c4345c5655571ced0c7b origin/main -- research/table-engine/probe_pkgdown_as_is.R research/table-engine/results_pkgdown_as_is.csv   # plan files that moved on main since the park
git diff --name-only 9b00b560f6f8fdf07cb7c4345c5655571ced0c7b origin/main -- research/table-engine/probe_lt_web.R research/table-engine/probe_lt_gaps.R planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/86 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-15 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-15 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #86 outside a code span (add it with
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

## Phase 1, 2026-12-15 (#81)

- Member re-check: `FREE #81`. Tests rewritten first and red on the old default (4 failures), then `tip_flag = FALSE` and the new `tip_text`
- `devtools::test()`: FAIL 0, SKIP 1, PASS 937; `lintr` on `R/chf_caption.R`: 0 lints, as on `origin/main`; `pkgdown::check_pkgdown()` clean
- A caller who passed its own `tip_text` and relied on the old `tip_flag = TRUE` now gets no tip; the NEWS bullet says so
- Commit: this one
- Next: Phase 2 (#82)

## Phase 2, 2026-12-15 (#82)

- Member re-check: `FREE #82`. Probe written and run; verdict drop (no frozen columns under `as_is: true`)
- The probe builds both variants from a scratch copy itself, reads two widths, and refuses to write unless today's page draws, filters and freezes and the script-less page does none
- `CLAUDE.md`, `research/table-functions.md` and #82's body record it; `README.md` and the vignette say nothing about site numbering, so are unchanged
- `devtools::test()`: failed 0, errors 0, skipped 1, passed 937, 13 warnings all in `test-chf_kable.R` (untouched); `pkgdown::check_pkgdown()` clean
- Commit: this one
- Next: Phase 3 (#84)

## Phase 3, 2026-12-15 (#84)

- Member re-check: `FREE #84`. Rewritten in place: 3,023 words to 2,672 (after the review rounds' fixes), `research_check.sh` `OK`
- Results table and headings unchanged; `research/README.md` row updated; citations and sibling links resolve
- Commit: this one
- Next: Phase 4 (branch review, issue bodies, archive, PR)

## Phase 4, 2026-12-15

- `/code-check branch`: 4 rounds, ended by enumeration (`review-verdict.md`, reviewed 67d55dc); no finding was inside a previous round's fix
- Issue bodies edited: #81, #84, #86, and #17's forwarder line (tip arguments passed only when its caller gave them); #82's was edited in Phase 2
- `origin/main` had not moved before the PR
- Next: archive, push, PR; after merge, tick move 10 in `planning/backlog.md` if the merge does not
