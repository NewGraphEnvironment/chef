# Code-check round 2, #46 (branch diff against origin/scaffold, merge-base 2b894f9, HEAD b86a1a5)

## Checklist read

- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms`, skipping the `|` rows: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. For everything else I read only the index. Not read in full: 27 headings (the stand-alone rules, Security, and Spreadsheets and PDFs).
- **code-check-r.md**: read in full: `$` on a list partial-matches, so a longer sibling key answers for a missing one; A `function(...)` mock hides arguments the real callee no longer accepts; Tests that silently do not run; `on.exit()` at a script's top level never fires; `system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires; One very long table cell hangs paged.js, and it presents as a Chrome timeout; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared. Index only for the rest. Not read in full: 119.
- **code-check-shell.md**: index only. No heading names a tool or shape this diff uses: the probe's `system2()` calls fall under the R file. Not read in full: 72.
- **code-check-spatial.md**: index only. Nothing in the diff is spatial. Not read in full: 94.

## Checks run

- I ran `test-chf_kable.R` whole in a detached worktree of b86a1a5, with `NOT_CRAN=true`, Chrome present and `testthat::test_file` as the runner. Result: 94 blocks, 0 failed, no errors, 1 skip. The print tests are among the passes: chef's 9 pt bold caption with 6.75 pt text, a report's 14 pt caption rule winning, and a body `line-height: 1.6` not reaching the cells. So the `:where(.chf-kable-paged > caption)` rule survives paged.js's stylesheet processing and applies. The 1.3 × 12 assertion after the `local({ local_mocked_bindings(chf_kable_type = ...) })` block also passes, which shows the mock is undone when the `local()` exits.
- I ran `roxygen2::roxygenise()` in the worktree and it changed nothing, so `man/` matches the roxygen. `^planning$` and `^research$` are both in `.Rbuildignore`. Every package the new tests call with `::` is declared (`pdftools` is in Suggests).
- In-memory paged HTML:
  - A caption in two pieces puts `chf-kable-paged` on both table tags, and neither caption keeps an inline style.
  - A `format = "pipe"` or `"markdown"` kable is rebuilt with no chef class, so no class is added and kableExtra's `initial !important` caption stays.
  - In both cases the estimate's caption type agrees with what prints: 12 px bold where `chf-kable-paged` is present, 16 px regular where it is not.
- Round 1 fixes:
  1. The 16 px fallback in `chf_kable_height()` uses the same signal (`chf-kable-paged`) as the code that removes the inline size and as the CSS selector. The two places that use the type are `chf_kable_height()`'s caption and `chf_kable_fit()`'s `tall` margin, and the margin uses only `line_height`, which is 1.3 on both paths. I found no other caller that assumes 16 px or 1.3: `chf_kable.js` reads the DOM, and `chf_kable_width()` does not use the caption.
  2. `:where(.chf-kable-paged > caption)` has specificity (0,0,0), as the CSS spec defines it. pagedown's `default-page.css` sets a `caption` rule for breaks only, with no font property. Among pagedown's templates, only `thesis.css` (`table > caption`) would size the caption, and a report rule winning is the intended behaviour.
  3. The probe refuses any print run on a tree that has `chf_kable_type()`. At a2ddc45 that function does not exist, so the guard lets a run there through. The web run is allowed, and it reads only web output, which this branch leaves unchanged.
- Research tables against `results_type_scale.csv`: every page count, wrap mark and split mark matches.

## Clean

No issues found.
