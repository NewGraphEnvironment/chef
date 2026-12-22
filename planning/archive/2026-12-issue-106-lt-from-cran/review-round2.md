## Checklist read

- code-check-r.md: pak Behavior; Reproducibility; Two repos pinning the same remote at different tags; `load_all()` refuses an installed dependency below the `Imports:` floor; Under `R CMD check`, tests run from a temp dir; A `pkg::` call in a test. 130 not read.
- code-check.md: the prose of all 14 H3 under `## Mechanisms` (tables skipped); Documentation Staleness; Test the cold/create path. 23 not read.
- code-check-shell.md: none read in full (77 not read); the diff changes no script.
- code-check-spatial.md: none (101 not read); the diff touches no spatial code.
- Index, diff and changed files read from file.

## Clean

No issues found.

What was checked beyond the diff:

- **Install and check routes.** The shared check and pkgdown workflows at `v1` install through `setup-r-dependencies` with Posit's repository, which lists lt 1.0 and xfun 0.64 for noble. `CITATION.cff` carries no dependency list. A code search for `DESCRIPTION` files naming chef returned only chef's own. The README install line needs nothing but CRAN for lt. lt 1.0 needs no compiler and asks R >= 4.1.0. Where CRAN has no lt 1.0 binary (R 4.4 on Windows and macOS), it builds from source; the xfun 0.64 requirement there is the same as with lt's GitHub head, so this is not new.
- **CRAN's lt 1.0 against chef.** The full suite on a `git archive` copy of HEAD, with lt 1.0 and xfun 0.64 from CRAN in a scratch library (R 4.5.2): fail 0, error 0, skip 1, pass 1003.
- **Issue bodies.** The lt sentences in fpr#143 and staticimports#23 hold before and after the merge.
- **Private text in the added lines.** Searched for home paths, host names and private repository names. No private repository pointer. Home-relative checkout paths: planning/active/progress.md, two lines in the resume block (no user name in them; reported as information only, the same kind already sits in archived planning files on main).

One note, not a finding: planning/active/findings.md says CI has already run lt 1.0's code. That holds for the R files, which are identical between CRAN's tarball and the GitHub release commit, but not for the JavaScript and CSS: CRAN's tarball ships them minified (lt's build step does that). CI on main therefore ran different assets from the ones a CRAN install gets. The suite run above passed with the CRAN assets, so nothing breaks, but that sentence should not be carried into the PR body as it stands.
