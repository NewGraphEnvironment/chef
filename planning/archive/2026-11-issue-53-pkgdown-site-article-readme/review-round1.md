# Code-check round 1: branch 53 (da1cda5...4249a9c)

## Checklist read

- **code-check-r.md**: read 11 headings: "Moving prose into a code chunk hides it from tools that scan the document", "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "A duplicate knitr chunk label fails the build, and reading the diff will not find it", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`R CMD build` ships the `.git` FILE when you build from a worktree", "`.Rbuildignore` has no comment syntax — every line is a live regex", "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires". Not read: 119.
- **code-check-shell.md**: read 2: "Paths", "`gh` CLI". Not read: 71.
- **code-check-spatial.md**: read 0 (nothing spatial in the diff). Not read: 96.
- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms`, plus "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present". Not read: 21.

## What was probed

- Built the whole site with `pkgdown::build_site()` in a detached worktree at HEAD, against chef installed from that worktree into a scratch library. It built with no errors. `articles/chef.html` shows "Table 1:" and "Table 2:" and Figures 1 and 2. Both PNGs were copied to `articles/figures/`. The `\@ref(tab:crossings)` inside the verbatim block is left as written, not turned into `??`. The console chunks print `"web"` and `11`. The home page's `README-paged.png` was rewritten to `reference/figures/`. The worktree has been removed.
- Checked whether an id in another cell could hide a missing row from `ids_missing()`. Ids 6432, 7924 and 57681 do appear in comments, but each sits in its own row's comment and is followed by `.` or `)`, so no whole PDF word matches it. Not an issue.
- The `system2()` failure path was reproduced in a directory with no git repository (finding 1).

## Findings

- **[severity: fragile]** data-raw/vignette_paged.R:26-31 — The clean-tree check fails toward pass. If `git status` fails (not a git checkout, git's "dubious ownership" refusal, a worktree whose main repo has moved), `system2(stdout = TRUE)` only warns. It returns `character(0)` with `attr(, "status") = 128`, so `length(dirty) == 0` reads as clean. `sha` is `character(0)` too. The script then renders the PDF, overwrites `vignettes/figures/paged-*.png` and `man/figures/README-paged.png` (lines 56-59), and only after that fails at `write.dcf(data.frame(commit = character(0), ...))` with "arguments imply differing number of rows: 0, 1". The old `paged-provenance.dcf` stays, so the article prints the earlier commit and date under new figures. The provenance check exists to prevent exactly that. Reproduced: in a directory with no repo, both calls return `chr(0)` with status 128, and `data.frame()` raises that error. Fix: read `attr(x, "status")` on both calls and stop when it is non-NULL, and check `grepl("^[0-9a-f]{40}$", sha)` before rendering.
  - **Rule:** code-check-r.md "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"

- **[severity: fragile]** .github/workflows/pkgdown.yaml:11 — The header says "flows deploys on any event but a pull request, so the push branches alone decide what is published". The workflow also triggers on `release: published` and `workflow_dispatch`, and flows deploys on both. Today neither can fire: `main` has no copy of the workflow, so there is no dispatch, and there are no releases yet. Once the first release puts the file on `main`, a dispatch run on any branch deploys that branch's site over `scaffold`'s, and so does a release. The comment will then mislead whoever trusts it. Fix: say that pushes to these branches, releases and manual dispatches deploy.
  - **Rule:** none

No other issues. Checked and found consistent with R/ and inst/:
- The DESCRIPTION Suggests and VignetteBuilder entries.
- `.Rbuildignore`, which ships no new top-level directory.
- The reference index, which lists all 5 exports.
- The vignette's checked numbers (120 rows, 13 columns, 14 table pages, 2 figure files, sizes 9 and 11) and its claims about `chf_kable`, `chf_dt`, `chf_output` and `chf_font`.
- The README's claims (pagedown 0.21 or later, the 13-column alt text, the first-page figure) and its tracked figure.
- `pkgload::load_all()` in the data-raw script, before the helper is sourced.
- The provenance commit (58f87a8), which matches a tree whose R/, helper and script are the same as HEAD's.
