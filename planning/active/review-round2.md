# Code check, round 2 (branch `85-backlog-move-9-go-public` against `origin/main` at 98d71fb)

## Checklist read

- `code-check.md` (read by heading): the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness". Not read: the other 24 headings.
- `code-check-r.md` (read by heading): "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`.Rbuildignore` has no comment syntax — every line is a live regex". Not read: the other 134 headings.
- `code-check-shell.md` (read by heading): "A verification command can be shadowed by a shell function or alias". Not read: the other 76 headings.
- `code-check-spatial.md`: no heading names a tool, shape or pattern this diff uses; none read (101 headings).

## Probes run

- Round 1's fix: `planning/active/findings.md`'s third Errors Encountered row now puts the conventions repo in words ("A known defect in the conventions repo: the published copy the step reads from ..."). `command grep -i` for that repo's name over `git log -p origin/main..HEAD` hits only the unchanged context line of the generated marker in `CLAUDE.md` (not an added line); no branch commit message names it. `git ls-remote --heads origin` lists only `gh-pages` and `main`, so the pre-fix commit was never pushed and the fold left no published copy.
- SHAs after the fold: the branch is `3696685`, `81ebe4e`, `ed4052c`, `a8ac329`, `2a9a730`, `eda73dc`. `progress.md`'s citations hold: `81ebe4e` carries the Phase 1 and Phase 2 ticks, the scan record and `review-85.md`; `ed4052c` carries the `CLAUDE.md`, `pkgdown.yaml` and `dev/dev.R` rewording; "Refresh CLAUDE.md and project configuration" is `a8ac329` (visibility and settings only), and "this one" is `2a9a730`, which ticks Phase 4 and adds the findings row and the Phase 1-4 progress entries.
- Counts in `findings.md`: `git rev-list --count 98d71fb` is 417; `gh repo list --visibility private` returns 78 including chef, so 77 with the repo's own name dropped; the scrub `--grep` on `origin/main` returns 3 commits; `git grep -I -E '/Users/[a-z]|/home/[a-z]' origin/main -- . ':(exclude)CLAUDE.md'` prints nothing. Tags `v0.1.0` and `v0.2.0` exist.
- Line citations in `review-85.md` and `task_plan.md` (`pkgdown.yaml:11-12`, `dev/dev.R:12-13`, `CLAUDE.md` Status l.12, pkgdown l.60, Branches l.72, marker l.80) match `origin/main`, the tree they describe.
- `CLAUDE.md`'s reworded paragraphs and the `pkgdown.yaml` comment against the workflows: pkgdown triggers on push to `main`, `pull_request`, published release and dispatch; R-CMD-check on push to `main`, `pull_request` and dispatch; default branch `main`; a ruleset "Protect main" is active; README installs from `main`; no `CITATION.cff`.
- `.Rbuildignore` lists `^\.claude$`, `^planning$`, `^dev$`, `^\.github$`, `^CLAUDE\.md$`, no comment lines; on `origin/main` `.claude/visibility` was already tracked.
- The plan's validation grep (`scaffold|until v0.1.0|while the repo is private` over the text above the marker, `pkgdown.yaml`, `dev/dev.R`) finds only `dev/dev.R`'s "Package scaffold" step title.
- The drift-sync issue `progress.md` says was filed exists and is open in the conventions repo.
- Added planning text grepped for local paths and host names: the one hit is the generic `/Users/[a-z]` regex in `findings.md`'s method line, which names no path.

## Clean

No issues found.

index, diff and changed files read from file
