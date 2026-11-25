# #68 Going public, second PR: the v0.1.0 release into `main`

## Outcome

The branch that carries `scaffold` into `main` as chef's first release. It changes one file of the package: NEWS is a single line under the development heading, which `/gh-pr-merge <PR> first-release=0.1.0` turns into `# chef 0.1.0` when it tags v0.1.0 and makes the GitHub release. The first PR's leftovers were checked again rather than taken as read. Everything merged since then adds no private reference, the stranded claim on #68 is released and its comment deleted, and the README example still runs unchanged. The first plan's release cut by hand is no longer needed, because `/gh-pr-merge` now takes `first-release=`. The review's lesson: a scan's quiet answer is not the property. `private_refs.sh` lists a private repo name that is also an English word only as "left to a human". That missed a script path in this plan and two names in a review file, so every proof here now reads that line. The first plan's archive is `../2026-11-issue-68-going-public/`.

Before merging, the PR still needs R CMD check to pass on it (Phase 2's last two boxes are ticked when it does).

## Measurement

- `devtools::check()`: 0 errors, 0 warnings, 1 note (future file timestamps: unable to verify current time). `pkgdown::check_pkgdown()` clean.
- `private_refs.sh`: adds 0 over the branch's own diff, with nothing left to a human, and adds 0 over the whole release diff (`origin/main...HEAD`), where it leaves two English-word names to a human, both read as English uses in shell and R text.
- The release diff holds 362 commits at planning, past the REST API's 250, so `/gh-pr-merge` reads `git log` at steps 2, 3b and 9c. Its one closing keyword names issue 1, already closed.
- `/code-check branch`: 3 rounds, ended by enumeration (the 79 private repo names over the 8 changed files: 0 hits; the 5 scan-proof claims: each qualified or dated history). Round 1: a private repo name in a command path, and an archive slug that would have nested in the first archive. Round 2: clean. Round 3: two names in round 2's file, and the "adds 0" proxy left in Validation.

## Evidence

`review-plan.md`, `review-round*.md` and `review-verdict.md` in this directory.

## Owed

- The owner runs `/gh-pr-merge <PR> first-release=0.1.0`: a merge commit, `# chef 0.1.0`, `Version: 0.1.0` and a `Date:` line, the tag `v0.1.0`, and a GitHub release. At step 7 the one NEWS line already stands: promote the heading and add no second bullet; leave the old version string where step 7's search finds it in `CLAUDE.md`, `research/` and `vignettes/figures/paged-provenance.dcf` (historical). The branch holds 362 commits, past the REST API's 250, so steps 2, 3b and 9c stop to read `git log origin/main..<head>` instead: at planning its only closing keyword named issue 1, already closed, and no subject was breaking. PDF hits at step 3b, if any, are noise (owner's decision 3; `private_refs.sh` now skips PDFs) (plan review G1 to G3, A3, AC2)
- After the merge: R CMD check and the pkgdown deploy from `main` are green, the `gh-pages` deploy commit names the `v0.1.0` sha (`git rev-list -n1 v0.1.0`; the merge sha's own run may be cancelled as superseded), and the site's home page reads 0.1.0 (plan review AC1)
- Delete `scaffold` once `gh pr list --base scaffold` is empty and no worktree holds a branch cut from it
- Scan commit messages over `origin/main` for private references (two old commits are known to name the conventions repo). List the hits for the owner; rewrite none (owner's decision 1)
- The flip, in order: on `main`, run `/claude-md-init --public-clean` and reword the project section for after the release (Status, pkgdown, Branches), one housekeeping commit touching `CLAUDE.md` and `.claude/` only, pushed straight to `main` with `[skip ci]` and checked; then the owner runs `gh repo edit --visibility public`; then the owner deletes the old revisions listed in private memory; then tick #68's checklist and mark #68 done by hand (plan review B1, G5, A4)
- Open backlog move 4 (#56, forwarders in fpr and staticimports) in `planning/backlog.md` once chef is public
- Ecosystem registry: chef's row already exists, and the registry reads visibility at render time, so its README is re-rendered after the flip to show chef public; `showcase`, `paragraph` and `readme` ride in the same owner's PR, if wanted (plan review G4)

Closed by: the release PR into `main` (#68 stays open until the flip)
