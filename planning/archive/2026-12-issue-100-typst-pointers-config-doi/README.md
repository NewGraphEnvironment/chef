## Outcome
Backlog move 12, two batches in one PR. `CLAUDE.md` now points at `research/table-quarto-typst.md` for what chef would supply to print through Typst, and at `research/table-functions.md` for the function names; the bodies of #12 and #36 were edited on GitHub to match (#96). `DESCRIPTION` names chef's Zenodo concept DOI as `Config/DOI` (#99). One lesson from review: the sentence listing which closed issues and PRs still cite the old section was wrong once and short once, because it was written from the records the plan had already met. It was cut to name none.

## Measurement
- Pointers in the bodies of #12 and #36, read from GitHub by a script: 2 headings missing before the edit, 0 after.
- `citation("chef")` from scratch installs: no `doi` from `origin/main` at 7f8872c, `10.5281/zenodo.24839797` from the branch, printed by `toBibtex()`.
- The citation workflow's recipe (flows `v1`) on a scratch copy with cffr 1.3.0 wrote the DOI into `CITATION.cff` (`doi`, `message`, `preferred-citation`), and the file validated.
- Zenodo, 2026-12-18: the concept DOI resolves to the v0.4.1 release.
- `devtools::test()` with `NOT_CRAN=true`: 1017 expectations, 0 failed, 0 errors, 1 skipped, 13 warnings.

## Owed
- After the merge, once the citation workflow has run on `main`, confirm `CITATION.cff` carries `doi: 10.5281/zenodo.24839797` (`git fetch` then read `origin/main`'s file; the workflow's bot commit starts no run of its own).

Closed by: the pull request for branch 100-backlog-move-12-typst-pointers-and-confi
