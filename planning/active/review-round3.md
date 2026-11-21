# Code-check round 3: branch 53 (da1cda5...e687b43)

## Checklist read

- **code-check-r.md**: read 5 headings in full: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Reproducibility" (the branch pin `@scaffold`), and "`R CMD build` ships every top-level directory not in `.Rbuildignore`". Not read: 125. The earlier rounds read the chunk-label, `.Rbuildignore`-syntax, worktree `.git`, `on.exit()` and Rscript-mid-run headings, and nothing those cover changed in round 2's fix.
- **code-check-shell.md**: read 1, "Git plumbing calls whose default answers a different question", for the script's `git status` flags. Not read: 72.
- **code-check-spatial.md**: read 0, because nothing in the diff is spatial. Not read: 96.
- **code-check.md**: read the prose of the H3s under `## Mechanisms` (table rows skipped), up to "Zero-length, empty, and unset are three different things", with the most weight on "A guard that fails toward pass" (its "Where the guard sits" and "Provenance, and repair" paragraphs) and "A guard's scope, escape hatches, and remedies". Also read "Documentation Staleness". Not read: about 20 standalone and security H3s, none of which this diff touches.

## The mechanism

Earlier rounds found three instances of one shared assumption. A sentence or guard stated something about the repo, GitHub or a tool (a clean tree, which events deploy, what `main` holds) that nobody had checked against the thing itself. I listed every claim of that kind in the diff, round 2's fix included, and checked each against its source:

| claim | where | checked against | verdict |
|---|---|---|---|
| the tree is clean, so the recorded commit is the code that ran | `data-raw/vignette_paged.R` | git, probed in a worktree | **partial: finding 2** |
| the repo homepage is set to the site | `task_plan.md` Phase 4, ticked | `gh api repos/…/chef --jq .homepage` gives `""` | **false: finding 1** |
| install from `@scaffold` works | README.Rmd / README.md | `git ls-remote`: `scaffold` is da1cda5, which has a DESCRIPTION | holds (round 2 fix) |
| `main` holds only the initial commit | README, workflow comment, CLAUDE.md | `refs/heads/main` is 8e6fdbf | holds |
| flows deploys on every event but a pull request, and dispatch works from any branch once the file is on main | workflow comment | flows `r-pkgdown.yaml@v1`: `if: inputs.deploy && github.event_name != 'pull_request'`, `deploy` defaults to true | holds (round 1 fix) |
| flows removes CLAUDE.md and deploys with `clean: true` | CLAUDE.md | flows v1 | holds |
| the org domain serves the project site at www…/chef/ | CLAUDE.md, DESCRIPTION, `_pkgdown.yml` | the org repo's CNAME is `www.newgraphenvironment.com`; `newgraphenvironment.github.io/chef/` 301s there; `/drift/` answers 200 | holds |
| GitHub Pages serves `gh-pages` | CLAUDE.md, present tense | Pages API 404; no `gh-pages` ref | not true yet. Phase 5 turns Pages on and checks the served site before the PR, so this is scheduled, not a finding |
| NEWS and Get started links resolve | README | `NEWS.md` has a `# chef 0.0.0.9000` heading, so pkgdown writes `news/index.html`; `vignettes/chef.Rmd` builds `articles/chef.html` | holds once the site is deployed |
| the README example is "assessed in 2019" | README.Rmd | rows 1-3 of the CSV are 2019-07-09 (the full table: 117 rows from 2019, 3 from 2024-25) | holds |
| pagedown 0.21 or later | README | `chf_output()` stops below 0.21 in a knit; DESCRIPTION `pagedown (>= 0.21)` | holds |
| the provenance commit 58f87a8 is the code that ran | `paged-provenance.dcf`, the article | `git diff --stat 58f87a8 HEAD -- R inst tests` is empty; the only change to the script since then is round 1's git guard | holds |
| scroll box on the web and none in print; 9 and 11; console reads as the web | vignette | `R/chf_kable.R:204`, `R/chf_output.R` | holds |

## Findings

- **[severity: fragile]** planning/active/task_plan.md:63 (Phase 4, second box). The box is ticked: "set the repo homepage to the site URL (`gh repo edit`)". But `gh api repos/NewGraphEnvironment/chef --jq .homepage` returns an empty string. `progress.md:39` says the homepage "is set in Phase 5, once the site answers", and Phase 5 has no box for it. So the tick reports work that is not done, and the step that would do it exists only in a progress note. Nothing in Phase 5 or "Owed at the end" will prompt it, and the PWF Validation box ("PWF checkboxes match landed work") would pass on a reading of the plan alone. This is the same mechanism as the earlier rounds: a state claimed and not checked. Fix: untick it here, or reword it to "GitHub About text matches", and add a Phase 5 box, `gh repo edit NewGraphEnvironment/chef --homepage https://www.newgraphenvironment.com/chef/`, after the site answers 200. Related drift: the same Phase 4 entry still gives the install line as `pak::pak("NewGraphEnvironment/chef")` and says "functions change between releases". Round 2 changed both in the README.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (enumerate every claim a diff makes about state elsewhere and execute it). No narrower heading fits.

- **[severity: fragile]** data-raw/vignette_paged.R:32 (`git(c("status", "--porcelain", "--untracked-files=no"))`). The guard's stated purpose (line 34, and the header at line 13) is "so the recorded commit is the code that ran". But `pkgload::load_all(".")` on line 39 sources every file in `R/`, tracked or not. With its default `helpers = TRUE` it also sources every `tests/testthat/helper-*.R`, and the `system.file()` shim reads untracked files under `inst/`. The check ignores untracked files, so an untracked `R/zzz.R` changes what renders while the guard reads clean. The provenance file and the article then print a commit that did not produce the figures. Probed in a detached worktree: with `R/zzz.R` defining `chf_font <- function() 99`, `--untracked-files=no` printed nothing. A scoped `git status --porcelain --untracked-files=all -- R inst tests/testthat DESCRIPTION` printed `?? R/zzz.R`, and stayed silent about an untracked `pkgdown/favicon/x.png`. The plan review weighed this as A4 ("minor, kept") because whole-tree untracked checking trips on locally built favicons; the scoped form avoids that. Today nothing under `R/`, `inst/`, `tests/` or `vignettes/` is untracked (`git ls-files --others --exclude-standard` is empty), so the committed figures are sound. The gap is in what the guard promises for the next run. Fix: add the scoped `--untracked-files=all` call beside the existing one, and refuse on any output.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Where the guard sits": a comment stating a property is an unexecuted claim, and one worded more narrowly than the code reaches is true only of the case it names).

No other issues. The round 1 and round 2 fixes are sound:
- The `git()` helper stops on any non-NULL status. That covers 128 for no repo and 127 for git missing, and it checks the sha before anything is loaded or written.
- The workflow comment matches flows' deploy condition and GitHub's rule that a dispatch needs the file on the default branch.
- The README installs from a branch that exists and carries a DESCRIPTION. CLAUDE.md says when to switch it back, and the branch pin is documented, as "Reproducibility" asks.

/Users/airvine/Projects/repo/chef/planning/active/review-round3.md
