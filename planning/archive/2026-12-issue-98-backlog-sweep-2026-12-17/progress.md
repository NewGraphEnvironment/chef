# Progress — Backlog sweep 2026-12-17 (#98)

## Session 2026-12-17

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `98-backlog-sweep-2026-12-17` off origin/main
- Scaffolded PWF baseline from issue #98 with the drafted phases
- Next: parked 2026-12-17; paste the block under ### Resume into a fresh session

### Resume

```
Continue chef#98 from its parked PWF baseline. Repo chef, branch `98-backlog-sweep-2026-12-17`,
parked 2026-12-17 by `/planning-init chef#98 park review`, branched from origin/main at afe1a55.
Run these in order, and stop at the first that fails; each failure means what it says:

cd <chef checkout> && git fetch -q origin
git worktree list | grep -F '[98-backlog-sweep-2026-12-17]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-98 98-backlog-sweep-2026-12-17 and cd there
git checkout 98-backlog-sweep-2026-12-17   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only afe1a5547ea66f87478e8b3c3b84e696054b9be8 origin/main -- planning/backlog.md planning/active/findings.md CLAUDE.md DESCRIPTION NEWS.md inst/CITATION CITATION.cff   # plan files that moved on main since the park
git diff --name-only afe1a5547ea66f87478e8b3c3b84e696054b9be8 origin/main -- research/table-engine.md research/table-quarto-typst.md research/table-functions.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-98.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/98 --jq '.author_association, .body'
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
hand. After /gh-pr-push, check the PR body says Closes #98 outside a code span (add it with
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

## Phase 1, 2026-12-18 (UTC)

- Resumed: nothing the plan names moved on `origin/main` since the park; decision 1 answered a on the issue.
- Re-list at the go: 9 open against 9 frozen, no difference. The pass appended to `planning/backlog.md`; scan clean; move 12's umbrella filed as #100.
- Checks: coverage all 9 placed (#98 exempt); every open move ticks on a copy; `FREE 11 12`; model cells in the rubric; no move waits on a PR; `next` names move 11 (#94).
- Next: `/code-check branch`, `/planning-archive`, `/gh-pr-push`.
- `/code-check` round 1: two findings, both fixed. Batch 15 sent all three pointers to one heading; `CLAUDE.md`, #12 and #36 now each go to the part of `research/table-quarto-typst.md` that holds what they cite, in `planning/backlog.md` and #100's body (the report and draft in the plan files keep the wording as agreed). The resume block's path uses a placeholder.
- `/code-check` rounds 2 and 3: clean, so the loop ended at three rounds with no defect found inside a fix (`review-verdict.md`). Round 3 checked the nine instructions and claims of batches 15 and 16 against their targets.
