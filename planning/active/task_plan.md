# Task: chf_output(): read whether the knit is the paged PDF, the web book or Shiny (#6)

`chf_output()` returns `"paged"`, `"web"` or `"shiny"`, read from the knit itself. It replaces the reports' `gitbook_on` switch and the script that rewrites it in `index.Rmd`.

## Context

Reports switch between the web book and the paged PDF by hand: a `gitbook_on` line in
`index.Rmd` that a render script rewrites, read by over 200 chunk headers. `chf_output()`
reads the output from the knit itself, so the switch and the rewrite script go away. It is
chef's first function and the base `chf_kable()` (#7) needs for its scroll and type-size defaults.

What exploration found:

- **The work lives on `scaffold`, not `main`.** `origin/main` is the initial commit alone;
  PRs #2 and #5 merged into `scaffold` (the SRED pattern in `r-packages.md`, main ← scaffold).
  The branch is cut from `origin/scaffold` and the PR targets `scaffold`.
- **CI on `scaffold` is red only because the package is empty**: "no parsed files found" and
  `test_dir()` erroring with no tests (run 43378983455). The first function and test fix it.
  The shared flows workflow runs `setup-pandoc` and installs Suggests, so a render test runs in CI.
- `research/table-engine/probe_output.R` already renders a one-chapter book both ways through
  `bookdown::render_book` and greps `knitr::opts_knit$get("rmarkdown.pandoc.args")`.
- `pagedown::html_paged` adds its filters as `--lua-filter <system.file("resources/lua/…", package = "pagedown")>`
  (`pagedown:::lua_filters`, pagedown 0.24); every pagedown format goes through `html_paged`.
- `rmarkdown::render` restores `opts_knit` on exit, so the pandoc args should not leak past a
  render; a test confirms it rather than trusting the read.

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-13.

- Base and PR target: `scaffold` (repo practice, above), not `main` as `/planning-init` defaults to.
- Detection: an argument starting with pagedown's own Lua directory,
  `system.file("resources", "lua", package = "pagedown")`, not `grepl("pagedown")`. A substring
  match fires on any path containing the word (a project folder named `pagedown-…`); the
  directory survives pagedown renaming a filter. No pagedown installed means never paged.
- Order as the issue gives it: paged, then shiny (`requireNamespace("shiny") && shiny::isRunning()`), then web.
  Outside any knit the answer is `"web"`.
- No override option (`options(chef.output =)`): not asked for.

## Phase 1: Tests first
- [x] `tests/testthat/test-chf_output.R`, a helper writing a one-chapter book to a temp dir
      whose chunk prints `chef::chf_output()` (shape of `probe_output.R`, `new_session: no`)
- [x] Renders with `pagedown::html_paged` → `"paged"`, with `bookdown::gitbook` → `"web"`
- [x] Outside a knit → `"web"`; `shiny::isRunning` mocked TRUE → `"shiny"`
- [x] After a paged render returns, `chf_output()` in the calling session → `"web"` (no leak)
- [x] A pandoc-args value holding a path with `pagedown` in a folder name but not pagedown's
      Lua dir → not `"paged"` (set through `knitr::opts_knit` and restored)
- [x] Skips: `skip_if_not_installed()` for bookdown, pagedown, rmarkdown, withr, shiny;
      `skip_if_not(rmarkdown::pandoc_available())`
- [x] Confirm the tests fail before the function exists

## Phase 2: chf_output()
- [x] `R/chf_output.R`: roxygen with `@return`, `@export`, a runnable `@examples`
      (prints `"web"` at the console, plus the chunk-header use as a comment)
- [x] DESCRIPTION: `Imports: knitr`; `Suggests:` shiny, bookdown, pagedown, rmarkdown, withr;
      `testthat (>= 3.2.0)` for `local_mocked_bindings(.package =)`
- [x] `devtools::document()`; NAMESPACE exports `chf_output`
- [x] `dev/dev.R` step 7: record `usethis::use_package("knitr")`

## Phase 3: Package checks and docs
- [ ] `devtools::test()` green (count `failed` and `error`), `lintr::lint_package()` clean
- [ ] `pkgdown::check_pkgdown()`, `devtools::check()` 0 errors / 0 warnings
- [ ] NEWS.md: the first function, replacing the `gitbook_on` switch
- [ ] `research/table-engine.md`: note that `chf_output()` now carries the probe's test

## Validation
- [ ] Tests pass
- [ ] `/code-check branch` clean (three-round floor)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion; `/gh-pr-push` with base `scaffold`

Verification: the render tests are the guard on each pagedown release (the issue's own
words); restore the substring match and the folder-name test must go red; CI on the PR goes
green for the first time on this repo.

