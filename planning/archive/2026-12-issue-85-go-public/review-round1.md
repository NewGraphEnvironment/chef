# Code check, round 1 (branch `85-backlog-move-9-go-public` against `origin/main` at 98d71fb)

## Checklist read

- `code-check.md` (read by heading): the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness". Not read: the other 25 headings.
- `code-check-r.md` (read by heading): "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`.Rbuildignore` has no comment syntax — every line is a live regex". Not read: the other headings (about 160).
- `code-check-shell.md` (read by heading): "A verification command can be shadowed by a shell function or alias". Not read: the other headings (about 110).
- `code-check-spatial.md`: no heading names a tool, shape or pattern this diff uses; none read.

## Probes run

- `git fetch`, then `git branch -r` and `git ls-remote --heads origin`: only `main` and `gh-pages`, so "`main` the only branch" holds.
- `.github/workflows/pkgdown.yaml` triggers (push to `main`, pull_request, published release, dispatch) match the new pkgdown sentence; `R-CMD-check.yaml` triggers (push to `main`, pull_request, dispatch) match "R CMD check runs on each PR and on each push to `main`".
- Default branch is `main` (`gh api repos/.../chef`), so "closing keywords close their issues at the merge" holds for PRs into `main`.
- `NEWS.md` holds 0.1.0 and 0.2.0; no `CITATION.cff` in the tree ("No `CITATION.cff` yet" holds); README installs from the default branch.
- `.Rbuildignore` lists `^\.claude$`, `^planning$`, `^dev$`, `^\.github$`, `^CLAUDE\.md$`; no comment lines. No `.claude/settings.local.json` exists.
- `command grep` over tracked files (archive excluded) for `scaffold`, `private`, `pre-public`, `unlisted`, `until v0.1`, `going public`: the only remaining `scaffold` mentions outside the branch's own planning notes are `dev/dev.R`'s "Package scaffold" step title, the generated conventions below the `CLAUDE.md` marker, and `planning/backlog.md`'s records of finished moves (history, not a live-branch claim).
- Visibility of the repos the branch's text names by name: fpr, staticimports and flows are public; the conventions repo is private.

## Findings

- **[security]** `planning/active/findings.md:43` — the "Errors Encountered" row names the private conventions repository by its bare name (in the first cell, before "published tree"). Every other line the branch adds puts that repo in words ("the conventions repo"), and the branch's own acceptance line (`task_plan.md`, Validation: "`command grep` of the branch's `planning/` additions ... for the conventions repo's name ... finds nothing") would fail on this line. Once the visibility flips, the file is public and names an internal repo, together with that repo's internal layout given in the same row (`conventions/`, `skills/_shared/`, `templates/...`). The plan notes that the push scan treats this name as an ordinary word and will not refuse on it, so nothing downstream catches it. Fix: reword the cell to "the conventions repo's published tree", as the second cell already does.
  - **Rule:** none (the governing rule is the public-repo text rule in the feature-workflow conventions, "Public-repo text describes the package, and points nowhere private", which the code-check index does not carry)

No other defect found: each factual claim in the reworded `CLAUDE.md` Status, pkgdown and Branches paragraphs, and in the two comment edits, holds against the workflows, `.Rbuildignore`, `NEWS.md` and the remote branches as they stand.

index, diff and changed files read from file
