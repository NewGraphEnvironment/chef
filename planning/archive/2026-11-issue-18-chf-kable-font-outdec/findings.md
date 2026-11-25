# Findings — chf_kable(): a fractional font size follows OutDec, so 10.5 reaches the CSS as "10,5px" (#18)

## Issue context

## What

`chf_kable()` passes `font` to `kableExtra::kable_styling(font_size =)`, and kableExtra 1.4.0 writes the CSS with `paste0(font_size, "px")`. `paste0()` follows the session's `OutDec`, so a fractional size is written with the session's decimal mark:

```r
options(OutDec = ",")
chef::chf_kable(data.frame(a = 1), font = 10.5)
#> ... style="font-size: 10,5px; ..."
```

A browser drops `10,5px` without a word, so the table prints at the page's own size. Whole-number sizes, the defaults 9 and 11 among them, are unaffected. The same happens with `chef.font_paged = 10.5` or `chef.font_web = 10.5` read through `chf_font()`.

`chf_dt()` (#8) had the same defect and writes the size with `sprintf("%.15g", x)`, which ignores `OutDec` and `digits`.

## Done when

- [ ] `chf_kable()` hands kableExtra a size that `OutDec` cannot change, such as `sprintf("%.15g", font)` for a number
- [ ] A test under `options(OutDec = ",", digits = 1)` that fails on the current code

## Exploration (2026-11-15)

- kableExtra 1.4.0 `htmlTable_styling()`: `if (is.numeric(font_size)) font_size <- paste0(font_size, "px")`,
  then writes `font-size: <font_size>;`. A character `font_size` is written as given, with no `px` added.
- Reproduced at fb0527c: `options(OutDec = ",", digits = 1); chf_kable(data.frame(a = 1), font = 10.5)`
  writes `font-size: 10,5px;`. `sprintf("%.15g", 10.5)` gives `"10.5"` under the same options.
- `chf_css_size()` (`R/chf_dt.R`) already formats with `sprintf("%.15g", x)` for `chf_dt()` (#8).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `chf_kable(dat, format = "latex", font = 10)`: `non-numeric argument to binary operator` after formatting the size as `"10px"` (plan review) | kableExtra's LaTeX path does `font_size + 2`; first guarded on `attr(out, "format")` |
| Same error for `format = "pipe"`/`"markdown"` in a LaTeX knit (code-check rounds 2 and 3) | kableExtra re-parses pipe/markdown with `kbl()`, which picks LaTeX when `knitr::is_latex_output()`, after the guard looked. Replaced the guard: `font` passed unchanged, `OutDec = "."` while `kable_styling()` runs |

## Where kableExtra reads font_size (kableExtra 1.4.0, code-check round 3)

- `attr(out, "format")` after `knitr::kable()` is one of html, latex, pipe, simple, rst, jira, org.
- Only `htmlTable_styling()` (`paste0(font_size, "px")` for a number) and `pdfTable_styling()` via
  `styling_latex_font_size()` (`font_size + 2`) read it. pipe/markdown are rebuilt by `md_table_parser()`
  with `kbl()` and no format, so they become HTML, or LaTeX in a LaTeX knit. simple/rst/jira/org: kableExtra
  warns and returns the table unstyled, as on the base commit.
- Pinning `OutDec = "."` around `kable_styling()` also fixes `\fontsize{10,5}` in a LaTeX table, which
  the plan had left out of scope.
