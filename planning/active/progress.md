# Progress — Backlog move 14: the research harness's result files (#107)

## Session 2026-12-21

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `107-backlog-move-14-the-research-harness-s-r` off origin/main
- Scaffolded PWF baseline from issue #107 with the drafted phases
- Next: parked 2026-12-21; paste the block under ### Resume into a fresh session

### Resume

```
Continue chef#107 from its parked PWF baseline. Repo ~/Projects/repo/chef, branch `107-backlog-move-14-the-research-harness-s-r`,
parked 2026-12-22 by `/planning-init chef#107 park review`, branched from origin/main at 8843a39.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/chef && git fetch -q origin
git worktree list | grep -F '[107-backlog-move-14-the-research-harness-s-r]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-107 107-backlog-move-14-the-research-harness-s-r and cd there
git checkout 107-backlog-move-14-the-research-harness-s-r   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 8843a39feb83089e7cf2eb9a532ed54e53edda8f origin/main -- research/table-engine/check_outputs.R research/table-engine/probe_caption_low.R research/table-engine/probe_typst_columns.R   # plan files that moved on main since the park
git diff --name-only 8843a39feb83089e7cf2eb9a532ed54e53edda8f origin/main -- research/table-engine/run_engines.R research/table-engine/checks.csv research/table-engine/checks_quarto.csv   # plan files that moved on main since the park
git diff --name-only 8843a39feb83089e7cf2eb9a532ed54e53edda8f origin/main -- research/table-engine/table.csv research/table-engine/out tests/testthat/helper-render.R   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-107.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/107 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-22 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-22 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #107 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:107-backlog-move-14-the-research-harness-s-r&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/chef/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/chef/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/chef/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: say in your last message that no check had
started by then, and do not wait; the merge reads the checks again. Otherwise wait for
the checks in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2026-12-22

- Resumed: nothing moved on main since the park; the plan-gate answer (decision 1: (a), add the six rows) recorded from the issue.

## Phase 1, #78, 2026-12-22

- `check_outputs.R` merges its rows into `checks.csv` and `checks_quarto.csv` by `file` (`write_checks()`), and both writes moved to the end of the script.
- Proved in six scratch copies: altered values listed (an `NA` cell too); moved PDFs' rows stay in place; an added column and a repeated row stop with the file unchanged; a file with nothing read is left alone.
- Run in the worktree (no `out/web/`): 98 and 13 web rows kept, `checks_quarto.csv` byte-identical, no value changed, six rows added to `checks.csv`.

## Phase 1, #103, 2026-12-22

- `probe_caption_low.R` sets `again` from "After the table:" in the pages' text, white space collapsed.
- `none before=3 cases=row1_tall_unmarked,row1`: before the fix TRUE, TRUE (the kept PDFs show the sentence absent from the first, present in the second); after it FALSE, TRUE, both `ok`.
- The plan's `pgrep` check was narrowed to headless Chrome, which is what it guards against.

## Review, 2026-12-22

- `/code-check branch`: three rounds; one finding in round 1 (planning text, reworded), rounds 2 and 3 clean; no defect in either script or in `checks.csv`.
- Round 3 noted: the runners delete an output before rendering, so after a failed render the checker keeps that file's earlier row, counted only as "kept unread"; the failure is in the runner's own results file.
