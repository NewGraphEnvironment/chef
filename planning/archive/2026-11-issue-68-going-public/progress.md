# Progress — Going public: release, README, ecosystem row and a private-reference sweep (#68)

## Session 2026-11-22

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `68-going-public-release-readme-ecosystem-ro` off origin/scaffold
- Scaffolded PWF baseline from issue #68 with the drafted phases
- Next: parked 2026-11-22; paste the block under ### Resume into a fresh session

### Resume

```
Continue chef#68 from its parked PWF baseline. Repo chef, branch `68-going-public-release-readme-ecosystem-ro`,
parked 2026-11-23 by `/planning-init chef#68 park review`, branched from origin/scaffold at ce54e04.
Run these in order, and stop at the first that fails; each failure means what it says:

cd <chef checkout> && git fetch -q origin
git worktree list | grep -F '[68-going-public-release-readme-ecosystem-ro]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../chef-68 68-going-public-release-readme-ecosystem-ro and cd there
git checkout 68-going-public-release-readme-ecosystem-ro   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- CLAUDE.md .claude/visibility README.Rmd README.md DESCRIPTION NEWS.md _pkgdown.yml .github/workflows/pkgdown.yaml   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- .github/workflows/R-CMD-check.yaml dev/dev.R planning/backlog.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-1-table-engine/task_plan.md planning/archive/2026-11-issue-13-tall-row/review-round2.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-13-tall-row/review-round3.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-19-dt-filter-outdec/README.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-19-dt-filter-outdec/findings.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-19-dt-filter-outdec/progress.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-19-dt-filter-outdec/task_plan.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-33-col-width-min/review-round2.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-33-col-width-min/review-round3.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-34-caption-low/findings.md planning/archive/2026-11-issue-34-caption-low/progress.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-34-caption-low/review-34.md planning/archive/2026-11-issue-34-caption-low/task_plan.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-53-pkgdown-site-article-readme/review-round3.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-54-column-widths/findings.md planning/archive/2026-11-issue-54-column-widths/progress.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-55-browser-fit/progress.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-55-browser-fit/review-round2.md   # plan files that moved on scaffold since the park
git diff --name-only ce54e0405c31d79c000dd649d6bf36f4756dfd87 origin/scaffold -- planning/archive/2026-11-issue-63-captions-licence/progress.md research/table-engine   # plan files that moved on scaffold since the park
git merge origin/scaffold   # a conflict: scaffold moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/scaffold since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
One exception: anything task_plan.md lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer, and write a fork you meet yourself under that same heading.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2026-11-23

- Resumed from the park; scaffold had not moved, so the plan stood. Recorded the owner's three
  answers (history as is; delete the coordinator's comment; PDF hits are binary noise)
- Phase 1: marker `pre-public`, CLAUDE.md rebuilt (below the marker clean; above it, chef's own
  name only), project section worded for before and after v0.1.0; local paths, a login label and
  the conventions repo's name rewritten across the archives and this plan's files
- Phase 2: README installs from `main`, shows a pinned install and links the site and Reference;
  pkgdown deploys from `main` only; `check_pkgdown()` clean, `build_site()` built locally (its
  favicons removed); Pages serves `gh-pages` at `/`
- Phase 3: `devtools::check()` 0 errors, 0 warnings, 1 note (future file timestamps: unable to
  verify current time); its test run passed. `private_refs.sh` on the branch adds 0
- Phase 5 (issues and PRs): read-only sweep of all 68 issues and PRs, bodies, comments, reviews
  and edit history, from a temp directory. Four bodies rewritten in place (#36, #44, #61, #68),
  the coordinator's comment on #68 deleted; a second run reports 0 current hits. Seven old
  revisions and two commit messages are listed for the owner in a private note
- Commits: aaf172d, da5815b, a6eccd9, 9963dda, 3483b55
- Next: `/code-check branch`, `/planning-archive`, `/gh-pr-push` into `scaffold`; then Phase 4
  after the owner merges
