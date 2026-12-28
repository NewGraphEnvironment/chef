# Progress — Backlog move 16: chf_lt() filters on a pkgdown page and over HTML cells (#120)

## Session 2026-12-27

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `120-backlog-move-16-chf-lt-filters-on-a-pkgd` off origin/main
- Scaffolded PWF baseline from issue #120 with the drafted phases
- Next: parked 2026-12-27; paste the block under ## Session 2026-12-28

- Resumed from the park: `origin/main` had moved only `CLAUDE.md`'s synced conventions (merged in); the owner's answer to the open decision, (a), read from #120's body and recorded; batches 20 and 21 re-check `FREE`
- Phase 1 (#116): browser tests first, failing on `main`'s code; the stylesheet rules and the script's room for an open box; each part shown load-bearing; the Get started article checked through pkgdown against the installed branch; limits, research, `CLAUDE.md` and NEWS written
- Phase 2 (#115), answer (a): CRAN still lt 1.0, so the floor stays; the reprex read again in Chrome; the help page's limit and a runnable recipe, with a browser test of it; the upstream-draft filed in soul; #122 filed for raising the lt floor, placed in no batch
- Validation: every test file passes (`test-chf_kable.R`'s per-user temp check passed alone; run beside other Chrome tests it sees their scratch), lint 0, `document()` no diff, `check_pkgdown()` clean, `R CMD check` OK on a `git archive` of HEAD
- `/code-check branch`: five rounds, ending on round 5's enumeration of 85 rows. Round 1 found an open box left off-screen when its cell moved (`5dbb12c`), round 2 a touch tap that missed below the table (`5221341`), round 3 two defects inside round 2's press tracking (`3bc380d`), round 4's enumeration a Shift-click that missed (`dc1c321`); verdict on `dc1c321`

### Resume into a fresh session

### Resume

```
Continue chef#120 from its parked PWF baseline. In your checkout of chef (its origin names chef), branch `120-backlog-move-16-chf-lt-filters-on-a-pkgd`,
parked 2026-12-27 by `/planning-init chef#120 park review`, branched from origin/main at bd4a9f8.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[120-backlog-move-16-chf-lt-filters-on-a-pkgd]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-120 120-backlog-move-16-chf-lt-filters-on-a-pkgd and cd there
git checkout 120-backlog-move-16-chf-lt-filters-on-a-pkgd   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only bd4a9f831b665088b7db80c748e5acfe694dd020 origin/main -- inst/chf_lt/chf_lt.css inst/chf_lt/chf_lt.js R/chf_lt.R man/chf_lt.Rd tests/testthat/test-chf_lt.R   # plan files that moved on main since the park
git diff --name-only bd4a9f831b665088b7db80c748e5acfe694dd020 origin/main -- tests/testthat/helper-render.R research/table-functions.md vignettes/chef.Rmd DESCRIPTION NEWS.md CLAUDE.md   # plan files that moved on main since the park
git diff --name-only bd4a9f831b665088b7db80c748e5acfe694dd020 origin/main -- planning/backlog.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-120.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/120 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-27 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-27 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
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
hand. After /gh-pr-push, check the PR body says Closes #120 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:120-backlog-move-16-chf-lt-filters-on-a-pkgd&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:120-backlog-move-16-chf-lt-filters-on-a-pkgd&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:120-backlog-move-16-chf-lt-filters-on-a-pkgd&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/chef/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/chef/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/chef/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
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
