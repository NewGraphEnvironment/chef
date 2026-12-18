# Progress — Backlog move 12: Typst pointers and Config/DOI (#100)

## Session 2026-12-18

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `100-backlog-move-12-typst-pointers-and-confi` off origin/main
- Scaffolded PWF baseline from issue #100 with the drafted phases
- Next: parked 2026-12-18; paste the block under ### Resume (appended at the park) into a fresh session

## Phase 1, 2026-12-18
- Resumed from the park. Merged origin/main (release 0.4.1: `DESCRIPTION`, `NEWS.md`, `planning/backlog.md` moved); plan corrected for the `NEWS.md` heading
- `CLAUDE.md`'s two pointers reworded; #12's and #36's bodies edited on GitHub
- A script over the two bodies read from GitHub reported 2 missing "Quarto with Typst" headings before the edit and 0 after; `CLAUDE.md`'s two old sentences count 1 then 0 above the conventions marker
- Next: Phase 2, `Config/DOI`

## Phase 2, 2026-12-18
- `Config/DOI: 10.5281/zenodo.24839797` in `DESCRIPTION`; `NEWS.md` bullet under a new development heading
- `citation("chef")` from scratch installs: no DOI from origin/main, the concept DOI from this branch, printed by `toBibtex()`
- The citation workflow's recipe (flows `v1`), run on a scratch copy with cffr 1.3.0, writes the DOI into `CITATION.cff` (`doi`, `message`, `preferred-citation`) and it validates; the tracked `CITATION.cff` is not edited
- Zenodo re-read: concept 10.5281/zenodo.24839797 now resolves to v0.4.1
- `devtools::test()` with `NOT_CRAN=true`: 1017 expectations, 0 failed, 0 errors, 1 skipped, 13 warnings
- `/code-check branch`: rounds 1 and 2 each found the sentence listing which closed issues and PRs cite the old section short or wrong, so it was cut to name none (`task_plan.md` decision, `review-plan.md` finding 5)
- Round 3 listed the changed claims and checked each against its source: clean (`review-round3.md`, `review-verdict.md`)
- Next: archive, PR

### Resume

```
Continue chef#100 from its parked PWF baseline. Repo ~/Projects/repo/chef, branch `100-backlog-move-12-typst-pointers-and-confi`,
parked 2026-12-18 by `/planning-init chef#100 park review`, branched from origin/main at 87723ae.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/chef && git fetch -q origin
git worktree list | grep -F '[100-backlog-move-12-typst-pointers-and-confi]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-100 100-backlog-move-12-typst-pointers-and-confi and cd there
git checkout 100-backlog-move-12-typst-pointers-and-confi   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 87723ae8c4b676480dcfbf3ddf7f437c069cbd19 origin/main -- CLAUDE.md DESCRIPTION NEWS.md inst/CITATION research/table-quarto-typst.md research/table-functions.md   # plan files that moved on main since the park
git diff --name-only 87723ae8c4b676480dcfbf3ddf7f437c069cbd19 origin/main -- research/table-engine.md planning/backlog.md .github/workflows/update-citation-cff.yaml   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-100.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/100 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-18 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-18 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #100 outside a code span (add it with
gh pr edit if not). About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:100-backlog-move-12-typst-pointers-and-confi&state=open' --jq '.[0].number')" --jq .mergeable_state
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
