# Plan review — #18 (Plan agent, 2026-11-15)

- **Blocker (reproduced, fixed):** a numeric-only `sprintf()` breaks `chf_kable(dat, format = "latex", font = 10)`,
  which works on the unfixed code. kableExtra's `pdfTable_styling()` -> `styling_latex_font_size()` does
  `row_height <- font_size + 2`, so a `"10px"` string errors "non-numeric argument to binary operator".
  Fix: format only when `attr(out, "format")` is not `"latex"`; test added.
- **Assumption, verified:** every other numeric input (`9L`, `NA`, `Inf`, `NaN`, `c(9, 11)`, `numeric(0)`) writes the
  same string as `paste0(x, "px")`; only the decimal mark changes (and `1e5` becomes `100000px`, harmless).
  Strings, factors, logicals and `NULL` pass through untouched.
- **Assumption, verified:** on the HTML path only `htmlTable_styling()` reads `font_size`, and it writes a string as given.
- **Acceptance:** the Phase 1 test fails before and passes after.
- **Scope:** no doc or NEWS change needed. Left alone: a fractional size in a caller-forced LaTeX table still follows
  `OutDec` (`\fontsize{10,5}`), outside the issue since `chf_kable()` documents HTML only.
