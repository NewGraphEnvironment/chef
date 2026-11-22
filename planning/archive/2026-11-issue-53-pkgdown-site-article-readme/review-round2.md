# Code-check round 2: branch 53 (da1cda5...cb0b5d8)

## Checklist read

- **code-check-r.md**: read 10 headings: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "A `data-raw/` script must load the source tree, not the installed package", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`R CMD build` ships the `.git` FILE when you build from a worktree", "`.Rbuildignore` has no comment syntax — every line is a live regex", "Regenerated binaries churn git even when nothing changed", "A duplicate knitr chunk label fails the build, and reading the diff will not find it", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`on.exit()` at a script's top level never fires", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete". Not read: 120.
- **code-check-shell.md**: read 3: "Paths", "`gh` CLI", "Git plumbing calls whose default answers a different question". Not read: 70.
- **code-check-spatial.md**: read 0 (nothing spatial in the diff). Not read: 96.
- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present". Not read: 21.

## What was probed

- **The round 1 fixes.**
  - `data-raw/vignette_paged.R`: the `git()` helper stops on any non-NULL `status` attribute, which `system2(stdout = TRUE)` sets for a non-zero exit, for "not a repository" (128), and for a missing `git` (the shell's 127). The sha is then checked as one 40-hex string. Both checks run before `load_all()` and before anything is written. The sha is still taken at the start of the run, as "Provenance, and repair" asks. Sound.
  - `--untracked-files=no` matches what code-check.md says suits a dirty check whose untracked files are noise (here the favicons a local pkgdown build writes).
  - The workflow comment now names pushes, published releases and dispatches. Each matches the `on:` block and flows' deploy condition, `inputs.deploy && github.event_name != 'pull_request'`. Correct.
- **The flows workflow at v1.** It runs `rm -f CLAUDE.md` before the build and deploys with `clean: true`, as CLAUDE.md says. Its default `allowed-pages` covers the root pages the build writes: 404, authors, index, LICENSE and LICENSE-text, as `.html` and `.md`. News goes to `news/`, which the gate does not look at.
- **The article, rendered two ways** in a detached worktree at cb0b5d8, which has since been removed:
  - `rmarkdown::render()` after `load_all()`.
  - `pkgdown::build_article("chef")` against chef installed from that worktree into a scratch library.
  - Both rendered without error. The tables are numbered "Table 1:" (`tab:kable`) and "Table 2:" (`tab:dt`), and the figures "Figure 1:" and "Figure 2:".
  - Both `\@ref(tab:` spans inside `<code>` are left as written. bookdown resolves neither, and neither becomes `??`.
  - pkgdown copied both PNGs to `articles/figures/`.
  - The page reads "All 120 rows print, on 14 pages".
- **The article's claims, checked against `R/`:** the `chf_dt()` defaults (a filter box on each column, Excel and CSV buttons, three frozen columns); the `chf_font()` defaults of 9 and 11; `chf_output()` reading `is.paged.js`; how `chf_caption()` and its label work; and the limits as `?chf_kable` states them. All consistent.
- **The figures.** I read `paged-1.png` and `paged-2.png`. Page 1 has the numbered caption, and page 2 repeats the header with no row split at the page break. That matches both figure captions.
- **The chunk labels** in `vignettes/chef.Rmd` and `README.Rmd` are unique. The `{r crossings}` inside the four-backtick block is protected by `` `r ''` ``.
- **`origin/main`** holds one commit, `8e6fdbf Initial commit`, whose only file is `README.md`. This led to the finding below.

## Findings

- **[severity: bug]** README.Rmd:33-39 (and README.md:33-41): the Installation section says to install with `pak::pak("NewGraphEnvironment/chef")`. Then, under "Pin a release for reproducible work", it says `pak::pak("NewGraphEnvironment/chef@vX.Y.Z")`.
  - Neither works today. `pak::pak("NewGraphEnvironment/chef")` installs the default branch, `main`. `origin/main` is the initial commit and holds only `README.md`, with no `DESCRIPTION`, so the install fails. CLAUDE.md states this too: "`main` holds only the initial commit until the first release merges `scaffold` into it".
  - There are no tags or releases, so no `vX.Y.Z` exists to pin.
  - This README is the home page of the site, which deploys from `scaffold` before any release. So the one install command on the site fails for every reader, the owner included, until the first release. The private-repo 404 for outside readers is accepted; this failure happens with access too.
  - Fix: until the first release, give `pak::pak("NewGraphEnvironment/chef@scaffold")`, and drop or defer the pin line. Restore the plain form when `scaffold` merges into `main`, the same moment CLAUDE.md and the workflow already mark for dropping `scaffold`.
  - **Rule:** none. The closest are readme.md's "Describe nothing that is not fully built" and "Check each claim against the code path a run takes", which are not in this checklist.

No other issues.

Note for the caller: the scratchpad already had a `site2/` directory, a parent build from 11:54. My `pkgdown::build_article()` wrote into `site2/articles/` at 12:09 and overwrote the article there. My own `wt/`, `lib/`, `out/` and `site/` are removed. I left the parent's `site2/` alone.
