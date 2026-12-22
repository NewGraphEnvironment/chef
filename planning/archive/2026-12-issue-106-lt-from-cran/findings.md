# Findings — Backlog move 13: lt from CRAN (#106)

## Issue context

**If we do it:** chef installs lt from CRAN, so `R CMD check` and every install read a released lt, and a commit on lt's default branch can no longer change what chef's checks see. **If we never do:** chef keeps installing lt's GitHub head, which moved on to its next version the day lt 1.0 reached CRAN, and a change there can fail chef's checks with no commit in chef, as it did on 2026-12-15.

Section 17 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 13, and places it nowhere in `planning/backlog.md`.

## Batch 17: lt from CRAN

**Why here:** lt 1.0 was published on CRAN on 2026-12-19 and carries what `chf_lt()` uses: `filter = "auto"`, the `@scope` rules of `lt_css()`, a pager size of `Inf` and `download = list(formats = "csv")`. #80 waited only on that release.

**Touches:** `DESCRIPTION` (drop `Remotes: yihui/lt`, raise the floor to `lt (>= 1.0)`; `xfun (>= 0.63)` stays, since lt 1.0 requires 0.64 itself), `NEWS.md` (a development heading, then a bullet saying lt installs from CRAN), `research/table-functions.md` (its Imports line names `Remotes: yihui/lt`). `CITATION.cff` is rewritten by the citation workflow on the merge. The fpr and staticimports forwarder issues each say chef installs lt from GitHub: both bodies are edited on GitHub before the PR merges, worded true on both sides of the merge, and the build checks both, since the diff does not show them.

**Before pushing:** nothing to wait for. Posit Package Manager, which the shared check workflow installs from beside CRAN, lists lt 1.0 as of 2026-12-20.

**Done when:** the PR's `R CMD check` passes with lt from CRAN, and `pak::pkg_deps()` on the branch resolves lt 1.0 from CRAN, so the README's install line still works.

**Decided at the gate:** nothing to decide.

| issue | title |
|---|---|
| #80 | Drop Remotes: yihui/lt once lt 0.6 is on CRAN |



## Read while planning, 2026-12-21

- **CI has already run lt 1.0's R code.** `R CMD check` on `main` at 8843a39 (run 50951804950) installed lt 1.0.1 (`github::yihui/lt@9067a5c`): `FAIL 0 | WARN 13 | SKIP 3 | PASS 992`. `gh api repos/yihui/lt/compare/5b2ce67...HEAD` (5b2ce67 is "CRAN release v1.0"): one commit ahead, touching `DESCRIPTION` (+1 -1) and `NEWS.md` (+3). Its JavaScript and CSS differ on CRAN, which ships them minified (`www/lt-interactive.js` is 28,480 bytes from CRAN, 77,951 at 5b2ce67, read 2026-12-22), so CI had not run CRAN's assets; the local test runs below did.
- **Baseline resolution from `main`** (`pak::pkg_deps("NewGraphEnvironment/chef")`, CRAN-only repos): lt 1.0.1 from GitHub (`yihui/lt@9067a5c`), xfun 0.64 from CRAN.
- **CRAN and Posit Package Manager** (noble) both list lt 1.0, which imports `xfun (>= 0.64)`; xfun 0.64 is on both.
- **An install made before this change** can hold lt 0.5.32, below the new floor, so local tests take lt from a scratch library.
- **Where the old source is named:** `DESCRIPTION` (`Remotes:`), `research/table-functions.md` (Imports bullet), `NEWS.md` (the 0.2.0 entry, historical). `README.md`, the vignette and `CLAUDE.md` do not say lt comes from GitHub.
- **Forwarders:** the open forwarder issues in the fpr and staticimports repos each say chef installs lt from GitHub until lt 0.6 is on CRAN; both repos are public, and neither has an open PR about chef.

## Probed after the Plan review, 2026-12-21

- R drops an `R_LIBS` entry that does not exist: `.libPaths()[1]` is then the user library.
- pak (`pkgdepends::installedok_remote_cran`) keeps an installed CRAN package only when its version is identical to the locked one, so a cached lt 1.0.1 from GitHub does not satisfy a locked 1.0.

## Test baseline, 2026-12-22

- Before any edit, at e037f8b, with lt 1.0 and xfun 0.64 from CRAN in a scratch library: `devtools::test(stop_on_failure = TRUE)` exit 0, `FAIL 0 | WARN 13 | SKIP 1 | PASS 1003`. CI's counts on `main` (`SKIP 3 | PASS 992`) differ because the skips depend on the machine.
