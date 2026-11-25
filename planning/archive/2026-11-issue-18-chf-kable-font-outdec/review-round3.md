# Code-check round 3: #18 (`git diff fb0527c...HEAD -- R tests`)

## Checklist read

- **code-check-r.md**: read in full 7 headings: "A library call that dispatches on a global option is not a pure function"; "Verify a float-formatting fix in its consumer, not through `as.numeric()`"; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names"; "Tests that silently do not run"; "`paste()` with a zero-length argument returns length ONE, not zero"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". Not read: 115 (index line only).
- **code-check-shell.md**: none read in full (the diff has no shell). Not read: 71.
- **code-check-spatial.md**: none read in full (no spatial code). Not read: 94.
- **code-check.md**: read the prose of every H3 under `## Mechanisms` up to "The probe is broken before the world is" (10 of 14: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things). Not read: 4 Mechanisms H3s (The probe is broken before the world is, Written data outlives the fix, Serialization loses meaning silently, One fact derived twice), and every heading under "Rules that stand alone", Security, and Spreadsheets and PDFs.

## The mechanism

The plan-review defect and the one below have the same cause. The code assumes the
`font_size` handed to `kable_styling()` goes to the renderer named by the kable it is given,
`attr(out, "format")`. kableExtra 1.4.0 does not work that way. For `"pipe"` and
`"markdown"` it re-parses the table (`md_table_parser()`), and that calls
`kbl()` with no `format`. `kbl()` then picks `"latex"` whenever `knitr::is_latex_output()`
is TRUE, and `"html"` otherwise. So the renderer that reads `font_size` is decided
**after** the guard has looked, by a global (`opts_knit$get("rmarkdown.pandoc.to")` /
`out_format()`) the guard never reads. The guard tests the input format, a proxy. The
property it needs is the renderer that `kable_styling()` dispatches to.

### Every format `out` can carry, and every font_size reader

knitr 1.52's `kable_format()` resolves NULL to `getOption("knitr.table.format")`. If that is
NULL too, it falls back to the output default: `"pipe"` in any rmarkdown knit unless
`kable.force.latex` is set, and pipe, latex or html outside one. It calls a function-valued
option, and it maps `markdown` to `pipe` and `pandoc` to `simple`. So `attr(out, "format")`
is always one of html, latex, pipe, simple, rst, jira or org (`markdown` never survives).
Only two places in kableExtra read `font_size`:
`htmlTable_styling()` (`paste0(font_size, "px")` when numeric, otherwise used as given) and
`pdfTable_styling()`, which goes through `styling_latex_font_size()` (`font_size + 2`, so it
must be numeric). `footnote()`, `column_spec()` and `scroll_box()` do not read it. The
`kable_styling_font_size` option is read only when `font_size` is NULL.

Measured with `chf_kable(dat, format = <f>, font = <10 | 10.5 | "12px">)`, HEAD against fb0527c,
outside a knit and with `knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")`:

| format given | attr(out) | renderer outside a LaTeX knit | renderer in a LaTeX knit | HEAD, numeric font | base, numeric font |
|---|---|---|---|---|---|
| "html" (default) | html | html | html | right (`10.5px`, even under OutDec ",") | 10,5px under OutDec "," (the issue) |
| "latex" | latex | latex | latex | right (number kept) | same |
| "pipe" | pipe | html (re-kbl) | **latex** (re-kbl) | outside: right; **LaTeX knit: error** | works both |
| "markdown" | pipe | html | **latex** | same as pipe | works |
| NULL / unset option | pipe in a knit | html | **latex** | same as pipe | works |
| `knitr.table.format` fn returning "latex" | latex | latex | latex | right | same |
| fn returning "pipe" | pipe | html | **latex** | same as pipe | works |
| "simple", "pandoc", "rst", "jira", "org" | simple/rst/jira/org | none (kableExtra warns, returns input; font unused) | none | right (no effect) | same |

A string `font` ("12px") fails on base wherever LaTeX renders, so that is out of scope as
accepted.

## Findings

- **[severity: bug]** R/chf_kable.R:103-105: the guard
  `!identical(attr(out, "format"), "latex")` turns a numeric `font` into `"<n>px"` for a
  `"pipe"` kable. That covers a caller's `format = "pipe"`, `"markdown"` or `NULL`, and any
  `knitr.table.format` setting that resolves to pipe. In a LaTeX knit (`is_latex_output()`
  TRUE: a `pdf_document`, beamer or Rnw), kableExtra re-parses that table into a **LaTeX**
  kable. `styling_latex_font_size()` then does `"10px" + 2` and `chf_kable()` stops with
  `non-numeric argument to binary operator`. On fb0527c the same calls returned a LaTeX table
  with `\fontsize{10}{12}`, for integer and fractional sizes alike. So this is a regression
  from working to an error, and it is the same assumption the plan review found
  (one renderer, read off the input kable) one step further down kableExtra's dispatch.
  Measured on kableExtra 1.4.0, knitr 1.52. The default `format = "html"` and a caller's
  `"latex"` are unaffected.
  Two fixes, recommended first:
  1. Do not decide the renderer at all: pass `font` unchanged and run
     `kable_styling()` with `OutDec` pinned to `"."`
     (`op <- options(OutDec = "."); on.exit(options(op), add = TRUE)`, or
     `withr::with_options()` if withr moves to Imports). paste0() reads `OutDec` and
     not `digits` (it formats to 15 significant digits), so this gives the same string as the
     sprintf and holds whichever renderer kableExtra picks. As a side effect it also fixes
     the fractional LaTeX case that was accepted as out of scope.
  2. Key the conversion to the renderer, positively: convert only when the renderer is
     html, resolving pipe the way kableExtra does
     (`fmt <- attr(out, "format"); if (fmt %in% c("pipe", "markdown")) fmt <- if (knitr::is_latex_output()) "latex" else "html"`,
     then `identical(fmt, "html")`). This copies kableExtra internals, so it can go stale
     when kableExtra changes.
  Either way, a test that sets `knitr::opts_knit$set(rmarkdown.pandoc.to = "latex")`
  (restored on exit) and calls `chf_kable(dat, format = "pipe", font = 10)` shows the
  failure on HEAD and passes on base.
  - **Rule:** code-check.md "A proxy is not the property"

## Checked and right

- `sprintf("%.15g", x)` matches paste0()'s 15 significant digits (0.1+0.2 gives "0.3" in both).
  It accepts integer input (`10L` gives "10"), and NA, Inf and vectors behave as they did on
  base ("NApx", "Infpx", one style per element). So it is no worse on any numeric input.
- The two new tests reach their failure modes. The OutDec test fails on base ("10,5px"). The
  `format = "latex"` test errors if the guard is removed (`"10px" + 2`). `withr` is in
  Suggests and is guarded by `skip_if_not_installed()`.
- Not a finding, under the accepted tradeoff: `font = NULL` lets kableExtra read
  `getOption("kable_styling_font_size")`, and a fractional value there still follows OutDec.
