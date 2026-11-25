# Task: Going public: release, README, ecosystem row and a private-reference sweep (#68)

**If we do it:** chef becomes a public package that anyone can install and that our public packages can import without reaching into a private repo. **If we never do:** every public package that wants chef's functions copies them or depends on a private repository, which an outside user cannot install.

This is the second plan for #68. The first one is archived in `planning/archive/2026-11-issue-68-going-public/`.

**This file goes public at the flip.** It names no private repo, host, local path or login, and neither may anything added to it.

## Context

The first PR for #68 ([chef PR #69](https://github.com/NewGraphEnvironment/chef/pull/69), merged into `scaffold` 2026-11-23) made the repo public-safe: the marker reads `pre-public`, `CLAUDE.md` was rebuilt, the tree and GitHub were swept, the README installs from `main`, and the site deploys from `main` only. What its archive (`planning/archive/2026-11-issue-68-going-public/`) left owed: Phase 4 (the v0.1.0 release, `scaffold` into `main`), a scan of commit messages over `main` after it, and then the flip. Since then #72 and #73 merged into `scaffold`.

Measured at planning (2026-11-25):
- `origin/main` holds only the initial commit; there is no `v*` tag; `DESCRIPTION` reads `0.0.0.9000` and NEWS is headed `(development version)` with 11 bullets.
- `private_refs.sh` over `73854f3..origin/scaffold` (the work since PR #69) adds 0, and over `origin/main...origin/scaffold` (the whole release diff) also adds 0. The three PDF hits from last time no longer show as standing.
- Issues and PRs #70 to #73: the only private-repo match is the R&D tracking cross-reference, which is exempt. Commit messages since PR #69 contain no host names or local paths.
- Pages serves `gh-pages` at `/`. The repo is private.
- `/gh-pr-merge` now takes `first-release=<X.Y.Z>`. On a never-tagged R package it turns the development heading into the release heading, writes the version, tags it and makes the GitHub release. So the old plan's release cut by hand, needed because `/gh-pr-merge` would have cut nothing, is superseded.
- The `in-flight` claim on #68 pointed at PR #69's branch, which has been deleted. `/planning-init` released that stranded label. The claim comment is still there.

## Decided at the gate

The owner approved this plan at the plan gate on 2026-11-25. At the branch, the slug name was still held by the merged local branch of the first PR, so this branch is `68-release-v0-1-0`.

- **The release PR comes from this issue's branch, not from `scaffold` itself.** The branch is cut from `origin/scaffold`'s tip, so it carries everything on `scaffold`, plus this plan's files and the NEWS edit, into `main`. `/gh-pr-push` reads the base as `scaffold` because the branch was cut from it. Open the PR with base `main` instead, by hand (`gh pr create --base main`) if the skill cannot be pointed there. *(mechanism)*
- **NEWS for the first release is one line** (r-packages.md, Releasing: "First release: one line"). The 11 development bullets give way to a one-line description of what chef is; the Reference page on the site is the full record. `/gh-pr-merge first-release=0.1.0` turns the heading into `# chef 0.1.0`. *(writing, approved at the gate)*
- **The owner's three decisions of 2026-11-23 stand:** history is left as it is; the in-flight comment is deleted; any PDF hits at the public scan are accepted as binary noise.
- **No claim this time.** #68 is neither a backlog move nor an umbrella member, so no new `in-flight` label is set.
- **The CLAUDE.md project section stays worded for both states** ("until v0.1.0 … from then …") on this branch. It is rewritten for after the release in the flip commit on `main`, beside `--public-clean`.

## Phase 1: Release branch

- [ ] Delete the stranded in-flight comment on #68 (comment 7093808457; owner's decision 2)
- [ ] `NEWS.md`: under the development heading, replace the 11 bullets with one line saying what chef does for the reader (one definition of a table, served to the paged PDF, the web book and Shiny)
- [ ] `devtools::build_readme()`: the example runs, and the install line and the links to the site's home, Reference and Get started pages hold. Commit `README.md` only if it changes
- [ ] Re-run `private_refs.sh . origin/main HEAD` on the branch: adds 0 (this plan's own files included)

## Phase 2: Check, then the PR into `main`

- [ ] `devtools::test()` passes; `devtools::check()` gives 0 errors and 0 warnings (any notes are reported); `pkgdown::check_pkgdown()` is clean
- [ ] `/code-check branch` (NEWS and the plan's files)
- [ ] `/planning-archive`; then `/gh-pr-push` with base `main`, whose body carries the R&D tracking cross-reference and asks to close nothing by keyword
- [ ] R CMD check is green on the PR

## Owed at the end (reported, done after merge)

- [ ] The owner runs `/gh-pr-merge <PR> first-release=0.1.0`: a merge commit, `# chef 0.1.0`, `Version: 0.1.0`, the tag `v0.1.0`, and a GitHub release. At step 3b, any PDF hits are accepted as noise (owner's decision 3)
- [ ] After the merge: R CMD check and the pkgdown deploy from `main` are green, the `gh-pages` deploy commit names the merge sha, and the site's home page serves the new install line
- [ ] Delete `scaffold` once `gh pr list --base scaffold` is empty and no worktree holds a branch cut from it
- [ ] Scan commit messages over `origin/main` for private references (two old commits are known to name the conventions repo). List the hits for the owner; rewrite none (owner's decision 1)
- [ ] The flip, in order: on `main`, run `/claude-md-init --public-clean` and reword the project section for after the release (Status, pkgdown, Branches), push, and check; then the owner runs `gh repo edit --visibility public`; then the owner deletes the old revisions listed in private memory; then close #68 by hand
- [ ] Open backlog move 4 (#56, forwarders in fpr and staticimports) in `planning/backlog.md` once chef is public
- [ ] Ecosystem registry: chef's row already exists. `showcase`, `paragraph` and `readme` are the owner's PR, if wanted

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the comment deletion by listing #68's comments (empty); NEWS by reading `NEWS.md` and the built site's news page; the README by `build_readme()` running the example; the public scan by `private_refs.sh` adding 0; the package by `devtools::check()` and R CMD check on the PR; the release, after the merge, by `gh release view v0.1.0`, `git ls-remote --tags origin` and `DESCRIPTION` on `main`.

