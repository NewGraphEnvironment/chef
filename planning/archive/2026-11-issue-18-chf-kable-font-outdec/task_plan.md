# Task: chf_kable(): a fractional font size follows OutDec, so 10.5 reaches the CSS as "10,5px" (#18)


`chf_kable()` passes `font` to `kableExtra::kable_styling(font_size =)`, and kableExtra 1.4.0 writes the CSS with `paste0(font_size, "px")`. `paste0()` follows the session's `OutDec`, so a fractional size is written with the session's decimal mark:

```r
options(OutDec = ",")
chef::chf_kable(data.frame(a = 1), font = 10.5)
#> ... style="font-size: 10,5px; ..."
```

A browser drops `10,5px` without a word, so the table prints at the page's own size. Whole-number sizes, the defaults 9 and 11 among them, are unaffected. The same happens with `chef.font_paged = 10.5` or `chef.font_web = 10.5` read through `chf_font()`.

`chf_dt()` (#8) had the same defect and writes the size with `sprintf("%.15g", x)`, which ignores `OutDec` and `digits`.

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-15.

- **Base branch `scaffold`, not GitHub's default `main`**: the repo's CLAUDE.md says each
  issue's branch is cut from `origin/scaffold` and its PR opens into `scaffold`.
- **Format numbers only, inline in `chf_kable()`**:
  `font_size = if (is.numeric(font)) paste0(sprintf("%.15g", font), "px") else font`.
  Any other value (a string, `NULL`) still goes to kableExtra unchanged. Not routing it
  through `chf_css_size()`: that helper refuses `NULL`, non-positive and non-finite sizes,
  which `chf_kable()` accepts today, so it would change `chf_kable()`'s contract beyond
  this issue. The comment points at `chf_css_size()` so the two stay in step.
  **Superseded by code-check rounds 2 and 3 (2026-11-15):** formatting the size in chf_kable()
  needs to know which renderer kableExtra will use, and kableExtra picks it after
  chf_kable() looks (a pipe or markdown table in a LaTeX knit becomes LaTeX). The landed fix
  passes `font` unchanged and sets `OutDec = "."` only while `kable_styling()` runs, restored
  on exit. Any value still goes to kableExtra unchanged, so the contract is as approved.
- **No NEWS line**: `chf_kable()` has not been released (NEWS is still "development
  version"), so the bug never reached a user. The existing `chf_kable()` entry stays as is.

## Phase 1: Test that fails on the current code

- [x] In `tests/testthat/test-chf_kable.R`, add a test under
  `withr::local_options(OutDec = ",", digits = 1)` with `chf_output` mocked to `"paged"`:
  `font = 10.5` writes `font-size: 10.5px`, `font = 12.75` writes `font-size: 12.75px`,
  and `chef.font_paged = 10.5` read through `chf_font()` writes `font-size: 10.5px`
- [x] Run the file with `NOT_CRAN=true` and record in `progress.md` that it fails on the current code

## Phase 2: Fix

- [x] In `R/chf_kable.R`, format a numeric `font` with `sprintf("%.15g", font)` plus `"px"`
  before `kable_styling()`, with a one-line comment on why (`OutDec`, as in `chf_css_size()`)
- [x] Plan correction (Plan review, Blocker): leave the number as is when a caller's
  `format = "latex"` in `...` reaches `kable_styling()`, whose LaTeX path adds to it
  (`row_height <- font_size + 2`); test that `format = "latex", font = 10` still returns a
  `knitr_kable`
- [x] Code-check correction (rounds 2 and 3, Bug, reproduced): the format guard let a
  pipe or markdown table in a LaTeX knit through, which errors. Replaced the guard with
  `OutDec = "."` scoped to `kable_styling()`; tests for the caller's OutDec coming back
  (also when styling errors) and for `\fontsize{10.5}` in a LaTeX table and in a pipe or
  markdown table in a LaTeX knit
- [x] The new test passes, and the existing `"font-size: 7px"` / `"12px"` assertions still pass
- [x] Put the old line back to confirm the new test goes red, then restore the fix

## Owed at the end (reported, done after merge)

- [ ] Close #18 by hand after the merge into `scaffold`: closing keywords do nothing there

## Validation

- [x] Tests pass (`devtools::test()`, FAIL and ERROR counts)
- [x] `lintr::lint_package()` adds nothing on the touched files
- [x] `devtools::document()` changes nothing (no roxygen edit expected)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion, then `/gh-pr-push` with the PR opened into `scaffold`

How each change is proved: the issue's own reprex
(`options(OutDec = ","); chf_kable(data.frame(a = 1), font = 10.5)`) printed before and
after, with `10,5px` before and `10.5px` after; the new test going red with the fix reverted.
