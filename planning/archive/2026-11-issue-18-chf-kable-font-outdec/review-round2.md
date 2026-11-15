# Code-check round 2 for #18

Diff: `git diff fb0527c...HEAD -- R tests` at 90fdbd6. kableExtra 1.4.0.

## Checklist read

- **code-check-r.md:** read "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A library call that dispatches on a global option is not a pure function", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". 7 read; the rest not read (about 140), from the index only.
- **code-check-shell.md:** none read. The diff has no shell.
- **code-check-spatial.md:** none read. The diff has no spatial code.
- **code-check.md:** read the prose of all 14 H3s under `## Mechanisms`, without the table rows. Nothing read under "Rules that stand alone", "Security" or "Spreadsheets and PDFs".

## Findings

- **[severity: bug]** R/chf_kable.R:104 (the `!identical(attr(out, "format"), "latex")` guard). The guard reads the kable's format before `kable_styling()` runs, but kableExtra picks the format it styles after that. When `attr(kable_input, "format")` is `"pipe"` or `"markdown"`, `kable_styling()` first calls `md_table_parser()`, which rebuilds the table with `kbl()` and no `format`. `kbl()` then picks `"latex"` whenever `knitr::is_latex_output()` is TRUE. So a caller who passes `format = "pipe"` (or `"markdown"`) in `...` during a LaTeX knit gets a `"pipe"` kable, which passes the guard. `font` becomes the string `"10px"`, `pdfTable_styling()` -> `styling_latex_font_size()` does arithmetic on it, and the call errors. Before this branch the number went through and the call succeeded. To reproduce: `knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")`, then `chf_kable(dat, format = "pipe", font = 10, scroll = FALSE)`. At fb0527c this returns `ok latex`, for pipe and markdown and for both 10 and 10.5. At HEAD all four return `non-numeric argument to binary operator`. The default `font = chf_font()` hits it too. The `format = "latex"` case the branch protects comes out fine. This is the same failure reached by a second route: the guard asks "is the kable LaTeX now?" when the property it needs is "will kableExtra style it as LaTeX?" One fix that mirrors kableExtra's own decision: keep the number when `fmt == "latex" || (fmt %in% c("pipe", "markdown") && knitr::is_latex_output())`, where `fmt <- attr(out, "format")`. Outside a LaTeX knit, pipe and markdown become HTML and should still get the string.
  - **Rule:** code-check.md "A proxy is not the property"

Probed and found unchanged from before the branch, so not findings: `numeric(0)` (both versions write `"px"`), `Inf`/`NA` (`"Infpx"`/`"NApx"` in both), very large or very small sizes (`sprintf` writes `1e+20`, `1e-05`, which CSS accepts; the old `paste0()` also followed `scipen`), `font = NULL` (passed through, so kableExtra's `kable_styling_font_size` option still applies), `format = NULL` in a LaTeX knit (gives a `"latex"` kable directly, and the guard catches it). `withr` is in Suggests, as the new test needs.
