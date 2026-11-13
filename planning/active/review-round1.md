# Review round 1: #6 `chf_output()` (branch vs origin/scaffold, merge-base 2fcebf8)

## Checklist read

- **code-check-r.md** (read by heading): "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`expect_gt()` and friends take no `info` argument"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "A `function(...)` mock hides arguments the real callee no longer accepts"; plus "pak Behavior" and "Reproducibility" (adjacent in the read). About 170 headings not read: no tool or shape they name appears in the diff (no DBI, arrow, glue, xml2, sf, yaml, CSV, etc.).
- **code-check.md**: the prose of all 14 H3s under `## Mechanisms`, tables and evidence blocks skipped. None of "Rules that stand alone", Security or Spreadsheets and PDFs read in full (about 20 headings): nothing in the diff matches them.
- **code-check-shell.md**: 0 headings read in full (index only). The diff has no shell.
- **code-check-spatial.md**: 0 headings read in full (index only). The diff has no spatial code.

## What I ran (in a detached worktree of HEAD, since removed)

- `devtools::test()` with `NOT_CRAN=true`: 8 blocks, 8 pass, 0 skip, 0 error.
- `tools::checkRd("man/chf_output.Rd")`: clean. `tools:::.check_packages_used_in_tests()`: empty.
- `rcmdcheck(args = c("--no-manual", "--as-cran"))` with `NOT_CRAN=true` (CI's `setup-r@v2` exports that,
  `setup-r/src/installer.ts:829`): 0 errors, 0 warnings, testthat `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 8 ]`.
  The notes are the pre-existing NEWS one, the URL 404s (private repo) and the clock.
- Checked first, then dropped: whether the render tests skip in CI. With `NOT_CRAN` unset, R CMD check
  skips all three (`SKIP 3`, "On CRAN"). But `r-lib/actions/setup-r@v2` exports `NOT_CRAN=true`, and
  neither rcmdcheck nor `callr::rcmd_safe_env()` removes it, so they run in CI. Not a finding.
- Checked: pagedown sets the option in `html_format()` (`fmt$knitr$opts_knit[["is.paged.js"]] = TRUE`), so every
  paged.js format sets it. rmarkdown restores `opts_knit` after `render()`, and test 3 passes.

## Findings

- **[severity: fragile]** R/chf_output.R:27-29 (and DESCRIPTION `Suggests: pagedown (>= 0.21)`):
  with pagedown older than 0.21, a paged.js render reads `"web"` and nothing says so. A `Suggests`
  floor is not checked at run time. The thing it constrains is the pagedown in the *report's*
  library, which chef does not install or check. pagedown 0.20 was the CRAN release from
  2022-12-13 to 2024-10-11 (CRAN archive), so a report repo with an renv lockfile from those 22 months
  carries it. In such a repo, every `eval = chef::chf_output() != "paged"` chunk (the web/DT branch)
  runs inside the paged PDF, and every `== "paged"` chunk is dropped. The build still succeeds, and the
  PDF holds the web content: the scroll-box and over-wide tables that `CLAUDE.md` says clip rows or hang
  `chrome_print()`. "Not supported" and "not paged" give the same answer. A cheap
  separating fact: when `"pagedown"` is in `loadedNamespaces()` with `packageVersion("pagedown") < "0.21"` and
  the option is unset, chf_output() cannot tell, and could say so (warn or abort) instead of returning
  `"web"`. pagedown is loaded during a paged render, since its format function ran. The render tests cannot
  catch this: CI always installs current pagedown.
  - **Rule:** code-check.md "A guard that fails toward pass"

No other issues. The tests pass under R CMD check `--as-cran` from the check temp dir against the
installed package, every `::` in the tests is declared, and the Rd parses.
