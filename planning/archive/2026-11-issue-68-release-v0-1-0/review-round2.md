## Checklist read

- code-check.md: the prose of the H3s under `## Mechanisms` (table rows skipped), read in full for "A guard that fails toward pass" and "A fixture that cannot reach the failure mode", the rest skimmed from the extract; no section of Rules that stand alone, Security or Spreadsheets and PDFs read in full (the diff adds no code, only NEWS and planning prose).
- code-check-shell.md: none read by heading this round; "`gh` CLI" and "Git plumbing calls whose default answers a different question" were read in round 1 and the commands the plan names have not changed shape (about 150 not read).
- code-check-r.md: none read by heading (no R code in the diff).
- code-check-spatial.md: none read by heading (nothing spatial).

Claims checked against the code and repo state they describe:

- `/planning-archive` step 2 asks for the slug, and steps 3 to 5 use it, so naming `2026-11-issue-68-release-v0-1-0` in the plan is how the skill is meant to be driven. `planning/archive/2026-11-issue-68-going-public/` exists on HEAD, so the round 1 fix stands. Step 7b's owed check (fixed-string match under `## Owed` in the archive README) and its open-decisions check (no `## Open decisions` heading; `## Decided at the gate` does not match) both pass on this plan as written.
- `/gh-pr-push` step 4b's `push_refs_check.sh` takes an optional base argument (`push_refs_check.sh [base-branch]`), so "with base `main`" is a real invocation. It scans here because HEAD's `.claude/visibility` reads `pre-public`, though `main` has no marker.
- Step 6b's owed scan diffs added `planning/archive/*/task_plan.md` against the merge-base with `origin/scaffold`, so it finds this plan's archive and not the first plan's, which is already on `scaffold`. The plan's "their `scaffold` base is right for the delta scan and the owed list" holds. No owed item matches `KW_EXACT`.
- `/gh-pr-merge`: `first-release=` is refused only off the default branch, where a `v*` tag exists, or where the head has no DESCRIPTION. None applies to a PR into `main`. Step 3 takes the NEWS line from the first line of the PR body's Summary. Step 7 promotes a development heading and "adds the bullet", so the owed instruction to add no second bullet is needed and correct. `NEWS_SOURCE` reads `other=0`, since `main` holds only the initial commit. Step 7's old-version grep finds `CLAUDE.md`, `research/table-engine/results_browser_fit_warn.csv` (a Chrome version string, not chef's) and `vignettes/figures/paged-provenance.dcf`, all historical as the plan says.
- `pkgdown.yaml` deploys on a push to `main` and on a published release. Both builds carry the `v0.1.0` commit's sha, so the owed deploy check is reachable.
- `/claude-md-init --public-clean` stages `CLAUDE.md`, `.claude/visibility` and `.claude/settings.json`, and edits `.gitignore` and `.Rbuildignore` only when they need it. Here neither does (the marker is tracked and `check-ignore` exits 1; `.Rbuildignore` already holds `^\.claude$`). It applies `[skip ci]` itself through `ci_skip_apply`, so the flip item's "CLAUDE.md and `.claude/` only" holds.
- `private_refs.sh . origin/scaffold HEAD` adds 0. `private_refs.sh . origin/main HEAD` adds 0 and leaves two English-word names to a human, both in English use and accepted. Added lines name no private repo, host, login or local path.
- Commit count over `origin/main..HEAD` is 364 now, not the plan's 362. The plan's conclusion that the count is past the REST API's 250 is unchanged.

## Clean

No issues found.

index, diff and changed files read from file
