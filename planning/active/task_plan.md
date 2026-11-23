# Task: Going public: release, README, ecosystem row and a private-reference sweep (#68)

**If we do it:** chef becomes a public package that anyone can install and that our public
packages can import without reaching into a private repo. **If we never do:** every public
package that wants chef's functions copies them or depends on a private repository, which an
outside user cannot install.

The owner wants chef public (2026-11-23). Before the flip: a tagged release and its GitHub
release; a README a stranger can start from; a row in the org's ecosystem registry; the repo
written public-safe (marker `pre-public`, `CLAUDE.md` rebuilt, no `comms/`); a sweep of issues,
PRs, commit messages, NEWS and roxygen for private references; pkgdown served from `gh-pages`.
The flip of the repo's visibility, and deleting leaked revisions, are the owner's.

**This file goes public at the flip.** It names no private repo, host, local path or login,
and neither may anything added to it: describe them in words.

## Decided at the gate

No plan gate ran in this pane: the coordinator dispatched this `park review`, and its plan
gate reads this file and `review-plan.md`. The decisions below are the planning session's,
2026-11-22, on mechanism; the owner's forks are under `## Open decisions`. A Plan review ran
before the park; each phase says what it changed.

- **Marker sequence.** `.claude/visibility` reads `public` today (tracked since the scaffold
  commit) while GitHub says private. `/claude-md-init --pre-public` writes `pre-public` now
  (its precondition, GitHub private, holds) and rebuilds `CLAUDE.md` through its steps 2 to 8.
  `--public-clean` overwrites the marker with `public`, so it belongs to the flip itself:
  owed at the end, run in the session where the owner flips. #68 closes only after it.
- **Ecosystem row.** The org's ecosystem registry already has chef's row (`kind: tool`, a
  tagline, `status: active`). Visibility is not a field there; the registry reads it from
  GitHub at render time. So the row needs nothing for the flip. `showcase: true`, a
  `paragraph` or `readme: true` are the owner's options, listed under owed.
- **pkgdown from `gh-pages`.** Measured: Pages serves `gh-pages` at `/` (legacy build). The
  `gh-pages` content and history carry no local path (review). Verified, not built.
- **No `comms/`.** Measured absent.
- **The tree sweep covers every tracked file**, not only NEWS and roxygen: a public repo's
  `planning/`, `research/`, `data-raw/` and `dev/` are public text too.
- **The leak list never lands in chef.** What the GitHub-side sweep finds that only the owner
  can clear goes to the owner in the final report and to a private notes file, never to
  chef's tree, issues or PRs. The sweep script runs from a temp directory outside the
  checkout and builds its private-name list at run time (the org's private repos from
  `gh repo list --visibility private`, plus the bare-name list in the conventions repo's
  filter script, plus host labels from the private hosts note), so no private name is
  committed to chef.
- **The R&D tracking cross-reference stays.** 19 PR bodies carry it; the public-repo rule
  allows it as the one private pointer. The sweep exempts that exact line. Bare common words
  on the bare-name list are matches for a person to read, not hits to rewrite.
- **One plan, two PRs.** Phases 1 to 3 are one PR into `scaffold`; Phase 4 is the release PR,
  `scaffold` into `main`, plus the release commit; Phase 5 is GitHub-side edits, no PR.
- **Release version 0.1.0**, cut by hand (review Blocker 1): `/gh-pr-merge` on this repo takes
  its development-NEWS route (never tagged, NEWS headed `(development version)`) and would cut
  no release, and `main` holds only `README.md`, so a pre-bump on `scaffold` would be bumped
  again by patch to 0.1.1. So the release PR merges with `no-release` and the release
  bookkeeping is done by hand on `main`.
- **After the release `main` is the integration branch and `scaffold` is deleted** once
  `gh pr list --base scaffold` is empty and no worktree holds a branch cut from it: kept, one
  later merge into it would make it read as the integration branch again.
- **No `CITATION.cff` in this issue**: the issue does not ask for it and chef has no citation
  workflow. A follow-up issue is filed if wanted.

## Open decisions

Ask each before the phase that needs it.

1. **Git history (before Phase 1 commits).** Seven archived files carry the user's home
   directory (five as an absolute path, two in dashed form inside a temp path), two name a
   login on one of our Macs, and sixteen lines name the private conventions repo. Phase 1
   rewrites the files, but earlier commits keep them, and so do the 25 `refs/pull/*/head`
   refs: a force-push of `scaffold` would not clear PRs' commits and "Files changed" without
   GitHub Support. Recommended: leave history as it is.
2. **The coordinator's in-flight comment on #68 (Phase 5).** Its claimed branch name carries a
   host label. Edit it (leaves a revision for the owner to delete) or delete the comment
   (destructive, cleaner)? The coordinator will keep writing such comments after the flip:
   the owner may want that raised with its maintainers.
3. **Three false positives at the release PR's public scan (Phase 4).** The scan of
   `origin/main..origin/scaffold` reports three hits, all compressed bytes inside three PDFs
   under `research/table-engine/out/typst/`. Accept them as binary noise at `/gh-pr-merge`
   step 3b (the PDFs untouched), or hold the release until the scan skips binaries?

## Phase 1: Public-safe tree

- [ ] `/claude-md-init --pre-public`: marker `public` to `pre-public`, `.claude/visibility`
      still tracked, `CLAUDE.md` rebuilt; `check_public_render.sh` clean below the marker.
      `--above` reports chef naming itself (lines 8 and 52 today) until the flip: expected,
      leave it (review Acceptance 1)
- [ ] CLAUDE.md project section (lines 1-62): **Status** says chef is going public (#68), not
      "private while it is built". **pkgdown** and **Branches** worded for both states,
      "until v0.1.0 ... from v0.1.0 ...", since this text sits on `scaffold` before the
      release (review Ordering 1)
- [ ] Rewrite to repo-relative paths, or drop: the absolute paths in
      `planning/archive/2026-11-issue-13-tall-row/review-round2.md`, `.../review-round3.md`,
      `planning/archive/2026-11-issue-34-caption-low/review-34.md` (its installed-pagedown
      path becomes "pagedown's installed `resources/js/hooks.js`"),
      `planning/archive/2026-11-issue-53-pkgdown-site-article-readme/review-round3.md`,
      `planning/archive/2026-11-issue-55-browser-fit/review-round2.md`; the dashed temp
      paths in `planning/archive/2026-11-issue-33-col-width-min/review-round2.md` and
      `.../review-round3.md` (review Assumption 1)
- [ ] The review-copy lines of `planning/archive/2026-11-issue-55-browser-fit/progress.md` and
      `planning/archive/2026-11-issue-63-captions-licence/progress.md`: drop the login label
      and the private artifact link (review Gap 3)
- [ ] The sixteen lines naming the private conventions repo, with its SHAs and file paths:
      `dev/dev.R` and the archives of issues 1, 19, 34 and 54 (`private_refs.sh` reports them
      as left to a human); each described in words or dropped (review Assumption 1)
- [ ] Sweep every tracked text file (NEWS, `R/` roxygen, `man/`, vignettes, `research/`,
      `planning/` including archived resume blocks, `data-raw/`, `dev/`, tests,
      `DESCRIPTION`) for a private repo's URL, `<private>#N`, a bare private name, host
      labels, local paths in both slash and dashed form, and client or project identifiers;
      rewrite each hit. Every `<repo>#N` and org URL found at planning names chef or a public
      repo
- [ ] Confirmed: no `comms/`

## Phase 2: README and site for a stranger

- [ ] `README.Rmd`: install line `pak::pak("NewGraphEnvironment/chef")`; the "on the
      `scaffold` branch until its first release" sentence goes; links to the site's home,
      Reference and Get started pages; the runnable example stays and runs; then
      `devtools::build_readme()`. Phases 3 and 4 run back to back, both before the flip: the
      install line names a `main` that holds no package until Phase 4 (review Ordering 3)
- [ ] `.github/workflows/pkgdown.yaml`: `scaffold` out of the push branches, its comment
      reworded; `dev/dev.R:11-14` reworded the same way (review Gap 4)
- [ ] Confirmed: `.github/workflows/R-CMD-check.yaml` runs on pushes to `main` and on PRs
- [ ] `pkgdown::check_pkgdown()` clean; `pkgdown::build_site()` builds locally
- [ ] Verified: Pages serves `gh-pages` at `/` (`gh api repos/NewGraphEnvironment/chef/pages`)

## Phase 3: Check, then the PR into `scaffold`

- [ ] `devtools::test()` passes; `devtools::check()` 0 errors, 0 warnings (notes reported)
- [ ] `/code-check` over the branch; `/planning-archive`; `/gh-pr-push` into `scaffold`
- [ ] Before the PR: `private_refs.sh` on this branch adds 0 (this plan's own files included,
      review Blocker 3)
- [ ] After its merge, #68 stays open; close nothing by keyword

## Phase 4: First release, `scaffold` into `main`

- [ ] PR `scaffold` into `main` with `/gh-pr-push` (the R&D tracking cross-reference in its
      body); R CMD check green on it
- [ ] `/gh-pr-merge <N> no-release`, a merge commit; at step 3b, the three PDF hits handled as
      open decision 3 says (review Blocker 2)
- [ ] On `main`, one commit by hand: `Version: 0.1.0` and `Date:` in `DESCRIPTION`, NEWS
      heading `# chef 0.1.0`; push; `git tag v0.1.0` and push the tag;
      `gh release create v0.1.0` with that NEWS section as its notes (review Blocker 1)
- [ ] Post-merge: R CMD check and the pkgdown deploy from `main` both green; the site's
      install line reads the new one
- [ ] `scaffold` deleted after `gh pr list --base scaffold` is empty and no worktree holds a
      branch cut from it (review Ordering 2)

## Phase 5: GitHub-side sweep (issues, PRs, comments, edit history, commits)

- [ ] A read-only script in a temp directory outside the checkout reads every issue and PR
      (43 issues, 25 PRs at planning): title, body, comments, PR review comments, PR review
      bodies (`/pulls/N/reviews`), and GraphQL `userContentEdits` for each body and comment;
      matches the run-time list (decided above). Known hits it must report: the in-flight
      comment on #68, the #68 body naming the conventions repo, private issue numbers in #44
      and #61, a private file path in #36 (review Gap 2, Gap 5)
- [ ] Each hit in a current body or comment rewritten in place (`gh api -X PATCH`) in the
      package's own terms; the R&D tracking cross-reference exempt; the #68 comment as open
      decision 2 says. Each edit leaves a revision: it joins the owner's list (review Scope 1)
- [ ] Commit messages scanned over `origin/main` after the release; hits are listed, never
      rewritten (open decision 1)
- [ ] What only the owner can clear (each edit-history revision with its issue and the web-UI
      route, a leaked title, a history hit) listed in the final report and in a private notes
      file, never in chef
- [ ] A second run reports zero current hits outside the exemptions

## Owed at the end (reported, done after merge)

- [ ] The flip, in order: `/claude-md-init --public-clean` (marker `public`, CLAUDE.md
      rebuilt) committed on `main`, pushed and checked, then the owner runs
      `gh repo edit --visibility public` (review Ordering 4). #68 closes after
- [ ] The owner deletes the edit-history revisions Phase 5 lists, in the web UI
- [ ] Ecosystem registry: chef's row exists; `showcase: true`, a `paragraph` or
      `readme: true` are the owner's PR if wanted
- [ ] Move 4 (#56, forwarders in fpr and staticimports) is no longer waiting once chef is
      public: open it in `planning/backlog.md`

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the marker by `cat .claude/visibility` and `git ls-files`; CLAUDE.md
by `check_public_render.sh` below the marker (`--above` showing only chef's own name); the tree
sweep by its greps re-run to zero and `private_refs.sh` adding 0 on the Phase 3 PR; the README
by `devtools::build_readme()` running the example and the built site's home page; the release
by `gh release view v0.1.0`, `git ls-remote --tags origin` and `DESCRIPTION` on `main`; Pages
by the API; the GitHub sweep by a second run reporting zero current hits outside the
exemptions.
