# Progress — Backlog sweep 2026-12-25 (#118)

## Session 2026-12-25

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `118-backlog-sweep-2026-12-25` off origin/main
- Scaffolded PWF baseline from issue #118 with the drafted phases
- Next: parked 2026-12-25; paste the block under ### Resume into a fresh session

### Resume

```
Continue chef#118 from its parked PWF baseline. In your checkout of chef (its origin names chef), branch `118-backlog-sweep-2026-12-25`,
parked 2026-12-25 by `/planning-init chef#118 park review`, branched from origin/main at e57c6bd.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[118-backlog-sweep-2026-12-25]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-118 118-backlog-sweep-2026-12-25 and cd there
git checkout 118-backlog-sweep-2026-12-25   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only e57c6bd0daffb2ff587f5aff4ded31e42473c4fd origin/main -- planning/backlog.md planning/active/task_plan.md planning/active/findings.md R/chf_lt.R man/chf_lt.Rd   # plan files that moved on main since the park
git diff --name-only e57c6bd0daffb2ff587f5aff4ded31e42473c4fd origin/main -- inst/chf_lt/chf_lt.css inst/chf_lt/chf_lt.js tests/testthat/test-chf_lt.R tests/testthat/helper-render.R   # plan files that moved on main since the park
git diff --name-only e57c6bd0daffb2ff587f5aff4ded31e42473c4fd origin/main -- research/table-functions.md NEWS.md DESCRIPTION vignettes/chef.Rmd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-118.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/chef/issues/118 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-25 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-25 or later and naming a decision, may be my answer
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
hand. After /gh-pr-push, check the PR body says Closes #118 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:118-backlog-sweep-2026-12-25&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:118-backlog-sweep-2026-12-25&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/chef/pulls/$(gh api 'repos/NewGraphEnvironment/chef/pulls?head=NewGraphEnvironment:118-backlog-sweep-2026-12-25&state=open' --jq '.[0].number')" --jq .mergeable_state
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

## Session 2026-12-27 (build)

- Resumed the parked branch; merged origin/main (a pre-commit hook and a CLAUDE.md sync; no plan file moved, so the plan stood). Issue #118 holds no answers subsection and the plan no open decisions.
- Step 0: frozen set rewritten from `findings.md` (#12, #36, #115, #116, #118). Step 5's go, against the park's base e57c6bd: 5 open against 5 frozen, no closure, no new issue, no edit, no claim (`PASS-MOVE: move 16`). Draft applied; `COVERAGE: all 5 frozen issues placed`.
- Step 6: umbrella body drafted from the file (the backlog parser's `umbrella 16`) under the head the report showed; `SCAN: clean`.
- Step 7: umbrella filed as #120; its number written in the Moves row, both `## Order` rows and both carry lines. `TICK: every open move ticks cleanly on a copy`; `lanes` prints nothing (rc 0); the model check passes; `next` names `/planning-init #120`; `umbrellacheck 16` finds #120's body agrees with the file. No closures, no PR waits.
- Code-check round 1: clean. Round 2: 3 findings, all fixed: section 21 gained the Done-when the report's draft umbrella carried (the filed body is generated from the file, which lacked it); section 20's article check names the frozen case only, since the Get started article's one live `chf_lt()` table freezes three columns; the plan's "four files" bullet and its step 7 wording corrected. #120's body rewritten from the file (`umbrellacheck 16` agrees; both batches carry a Done-when).
- Code-check round 3: 2 findings, both fixed; one sits inside round 2's fix (section 20's article check offered the PR's pkgdown job, which publishes no page on a pull request, and a local `pkgdown::build_article()` without saying it renders against the installed package): the check now names a local build after installing the branch. The plan's note on what #120 carries puts the `**Waits on:**` line in the head. #120 rewritten from the file again; it agrees. Round 4 is an enumeration, since a round found a defect inside a fix.
- Code-check round 4, the enumeration: 174 sentences taken by script (the branch's added backlog text, #120's body, the plan's state sections and this session's log), each given a source and a verdict: 149 held, 22 not claims, 3 false in 2 findings (counted by script from its table in code-check round 5), both fixed: #120's If-we-do-it line now holds under either gate option of batch 21 (neither makes the CSV read as text before lt's next release), and the plan's "After the Plan review" bullet notes the round 3 correction of batch 20's article check.
- Code-check round 5, over round 4's fixes: #120's reworded head holds under both gate options and agrees with the file; 2 findings in the review's own record, both fixed: the round 4 counts above (first typed from the reviewer's reply, not its table) and a script's file name in round 4's table, now in words.
