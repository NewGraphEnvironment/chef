# Task: Backlog move 9: go public (#85)

**If we do it:** chef goes public: anyone can install it, our public packages can depend on it, move 4's forwarders can ship, and the repository stops spending the Actions minutes a private repository is billed for. **If we never do:** every CI run keeps costing minutes, and the reports' forwarders stay blocked behind a package their users cannot install.

Batch 10 (go public) of `planning/backlog.md`, from #68's status list: delete `scaffold`; scan the commit messages on `main` for private references and list the hits for the owner, rewriting none; `/claude-md-init --public-clean` on `main`, with the project section reworded for after the release (Status, pkgdown, Branches); after the flip, re-render the ecosystem registry and open move 4.

## Context (from the plan-mode exploration, 2026-12-02)

- `main` is the integration branch (planning-init read it from the last merged PR; v0.1.0 merged `scaffold` into `main`).
- `origin/scaffold` is 0 commits ahead of `origin/main` (last commit 2026-11-25). No open PR uses it as base or head, it's unprotected, and both workflows trigger on `main` only.
- A probe of the commit messages on all 417 commits of `origin/main` ran during planning; its result goes to the owner, not into this file.
- `CLAUDE.md` above the marker (lines 1–79) is pre-release in three places: Status (l.12), pkgdown (l.60–71), Branches (l.72–78).
- `/claude-md-init --public-clean` writes `public` to the marker, rebuilds the appendix with the public filter (a near no-op: it is already built as `pre-public`), creates and tracks `.claude/settings.json` with `attribution.sessionUrl: false` (none exists today), finds `^\.claude$` already in `.Rbuildignore` and no `comms/`, commits by itself, and reports the `--above` hits.
- The ecosystem registry row exists. The registry README shows chef as private because the render reads GitHub, so it only needs a re-render after the flip.

## Decided at the gate

The owner approved this plan at the plan gate on 2026-12-02.

- The owner's answers of 2026-11-23 stand (#68 `## Decisions`): leave git history as it is, so commit messages are listed and none is rewritten. The visibility flip and deleting old issue-body revisions stay the owner's.
- Mechanism: the commit-message hits go to the owner in the final report only. Written into `planning/` or the PR body, they would publish the very names they list. `findings.md` records the method and the count, with the repo described in words.
- Mechanism: "`--public-clean` on `main`" means on this branch, merged into `main` by the PR, since `main` is the integration branch.
- Mechanism: the project-section rewording lands before `--public-clean`, so its `--above` scan reads the final text.
- Mechanism: no release. Everything this PR touches is in `.Rbuildignore` (`CLAUDE.md`, `.claude`, `planning`), so the PR body carries no `Bump:` line and says nothing ships.
- Mechanism: the PR body closes #85 at the merge, and #68 stays open for the post-flip steps.

### Folded from the Plan review (2026-12-03, `review-85.md`)

- Gap taken: chef is still on the conventions repo's hard-coded list of private repos (both the private floor and its human-word partition, in `skills/_shared/filter_conventions.sh`). After the flip that repo's own tests go red, and every public repo's reference scan reads `chef#N` as private, fpr and staticimports included, where move 4's forwarders land. Dropping chef from both lists is owed after the flip, in the same PR as the registry re-render, before move 4 opens.
- Assumption corrected: `.github/workflows/pkgdown.yaml:11-12` and `dev/dev.R:12-13` also carry the `scaffold` history in comments, so Phase 3 covers them. My first grep missed them because the agent's `grep` is a wrapper; `command grep` finds them.
- Wording corrected: Status says "written as public", which holds on both sides of the flip. The pkgdown sentence names every deploy trigger (a push to `main`, a published release, a dispatch).
- Acceptance corrected: grep the text above the marker, not a fixed line range, and grep the branch's planning files for the conventions repo's name before the push, since the push scan treats that name as an ordinary word and never refuses on it.
- Phase 2 method: the repo's own name is dropped from the private list (it lists chef while chef is private), and the scan also reads history for commits that say they scrubbed something.
- Declined: adding `.claude/settings.local.json` to `.gitignore` (outside this move's work list); re-sweeping issue and PR bodies since the 2026-11-23 sweep (the reviewer's probe found nothing, and neither issue asks for it).

## Phase 1: Delete `scaffold`
- [x] Re-check right before deleting: `git rev-list --count origin/main..origin/scaffold` is 0, and no open PR has `scaffold` as base or head
- [x] `git push origin --delete scaffold`; confirm `git ls-remote --heads origin scaffold` prints nothing; delete any local `scaffold` branch
- [x] Tick #68's "Delete `scaffold`" box in its body

## Phase 2: Commit-message scan
- [x] Scan `origin/main`'s commit messages for every private repo name GitHub lists (`gh_repo_private_names_for`, the repo's own name dropped): URL form, `<name>#N` and bare name; read history for commits that say they scrubbed something; keep the hit list (sha, subject, matched text) for the final report only
- [x] Record the method and the counts in `findings.md` with no repo names
- [x] Search the conventions repo's open issues for the drift sync's commit message naming that repo in a public or pre-public repo; file one there if none exists (it is our repo; the issue describes what the sync writes and offers a neutral wording): filed

## Phase 3: Reword `CLAUDE.md`'s project section for after the release
- [x] **Status**: released (point to `NEWS.md`, no version string) and written as public, with no client or project names, hosts or private-repo references, and no `comms/`
- [x] **pkgdown**: drop the `scaffold` deploy history and the "public and unlisted while the repo is private (#43)" sentence; keep: every deploy trigger (a push to `main`, a published release, a dispatch), `gh-pages`, the domain, `clean: true`, flows removing `CLAUDE.md`, the unnumbered-captions note and #82
- [x] **Branches**: `main` is the integration branch: cut from `origin/main`, PR into `main`, `/gh-pr-merge` cuts each release, closing keywords work, R CMD check runs on pushes to `main` and on PRs; keep "No `CITATION.cff` yet"
- [x] The same history in comments: `.github/workflows/pkgdown.yaml:11-12` (chef's own copy of the template's header; the job itself stays flows') and `dev/dev.R:12-13`
- [x] `command grep` the text above the marker, `pkgdown.yaml` and `dev/dev.R` for anything else pre-release (`scaffold` as the branch, `until v0.1.0`, `while the repo is private`) and fix each hit

## Phase 4: `/claude-md-init --public-clean`
- [x] Run the skill's `--public-clean` block on this branch (marker → `public`, `.claude/settings.json` tracked with `sessionUrl: false`, appendix rebuilt and verified, its own commit); tick this box in a follow-up commit, since the skill commits by itself
- [x] Read its `check_public_render.sh --above` report; reword any hit in the project section by hand: one hit, `NewGraphEnvironment/chef` (line 8), the repo's own name, flagged only while chef is on the conventions repo's private list; it clears with the owed PR that drops chef, so nothing is reworded

## Phase 5: Review and PR
- [x] `/code-check branch` (three-round floor): ended clean at round 3; round 1's one finding was folded into its commit before any push
- [ ] `/planning-archive`, then `/gh-pr-push` (its `push_refs_check.sh` scans the branch, since the marker says public)

## Owed at the end (reported, done after merge)

- [ ] The owner flips the visibility (`gh repo edit NewGraphEnvironment/chef --visibility public`) and deletes the old revisions listed privately
- [ ] After the flip: one PR in the conventions repo that re-renders the ecosystem registry README so chef shows public, and drops chef from both private-name lists in `skills/_shared/filter_conventions.sh`; it lands before move 4 opens, proved by neither list naming chef on that repo's `origin/main`
- [ ] After the flip: open move 4 (#56) in `planning/backlog.md` (its state from **waiting** to open)
- [ ] Tick #68's remaining boxes and mark #68 done by hand

## Validation

- [x] Tests pass (no R code changes; R CMD check on the PR is the check)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:
- `scaffold`: `git ls-remote --heads origin scaffold` is empty after the delete.
- Marker and settings: `git show HEAD:.claude/visibility` reads `public`; `git show HEAD:.claude/settings.json` sets `attribution.sessionUrl` false (the skill's step 5 asserts both).
- Appendix: the skill's internal-heading check and `check_public_render.sh --file CLAUDE.md` pass.
- Project section: `check_public_render.sh --above CLAUDE.md` reports nothing left that the rule bars, and `command grep` of the text above the marker, `pkgdown.yaml` and `dev/dev.R` for `scaffold|until v0.1.0|while the repo is private` finds only `dev/dev.R`'s "Package scaffold" step title.
- Planning text: `command grep` of the branch's `planning/` additions (`git diff origin/main...HEAD -- planning/`) for the conventions repo's name and the hit SHAs finds nothing.
- Tarball unaffected: `R CMD build` lists no `.claude/` (it's in `.Rbuildignore` already).
- Push: `push_refs_check.sh main` prints `PUSH_REFS: clear`.
