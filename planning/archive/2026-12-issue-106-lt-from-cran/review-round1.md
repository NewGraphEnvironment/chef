## Checklist read

- `code-check.md`: the prose of every H3 under `## Mechanisms` (table rows skipped), plus "Documentation Staleness" and "Do not write to an artifact a human is testing on"; the other headings under "Rules that stand alone", Security, and Spreadsheets and PDFs not opened.
- `code-check-r.md`: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "`load_all()` refuses an installed dependency below the `Imports:` floor", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "A `data-raw/` script must load the source tree"; the rest not opened.
- `code-check-shell.md`: "`git diff a..b` compares TIPS", "`gh` CLI" (first part); the rest not opened.
- `code-check-spatial.md`: none opened (the diff uses no spatial tool).

Index, diff and changed files read from file (the changed-files copy in part; the diff carries the rest of the planning files whole).

## Clean

No issues found.

What was checked:

- CRAN holds lt 0.1 to 0.5 and then 1.0, published 2026-12-19, which imports `xfun (>= 0.64)`. So `lt (>= 1.0)` is satisfiable, and 1.0 is the first CRAN release that meets the old floor.
- `git grep` outside `planning/` found no remaining statement that chef installs lt from GitHub, other than the historical 0.2.0 NEWS entry.
- The lt sentences in the fpr#143 and staticimports#23 bodies are true before and after the merge. `origin/main` and tags v0.2.0 to v0.4.2 carry `Remotes: yihui/lt` (so lt comes from GitHub), and a chef without the field and with the new floor takes lt from CRAN. The `pak` results quoted there are dated.
- Private text: the private-reference scan of the branch reports nothing added and nothing to review. The only local paths are home-relative checkout paths in `planning/active/progress.md`, the same kind already in archived planning files on `main`; not raised.
- Not run by this round: the test suite and the `pak::pkg_deps()` assertion recorded in the plan.
