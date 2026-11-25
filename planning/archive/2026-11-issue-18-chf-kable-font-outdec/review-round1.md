# Code check round 1: #18 (chf_kable() fractional font size vs OutDec)

Reviewed diff fb0527c...HEAD (R/chf_kable.R, tests/testthat/test-chf_kable.R), 2026-11-15.

## Checklist read

- code-check-r.md: read "A library call that dispatches on a global option is not a pure function",
  "Cross-function consistency for label/string normalization", "Tests that silently do not run",
  "Verify a float-formatting fix in its consumer, not through `as.numeric()`". Not read: the rest
  (about 150 headings), none of which names a tool or shape this diff uses.
- code-check-shell.md: read none (no shell in the diff); all headings not read.
- code-check-spatial.md: read none (no spatial code); all headings not read.
- code-check.md: read the prose of every H3 under `## Mechanisms` (table rows skipped). Read no
  headings under "Rules that stand alone", "Security" or "Spreadsheets and PDFs".

## Probes (R 4.5.2, kableExtra 1.4.0, run against load_all(), nothing in the repo edited)

- Bug confirmed on base: `options(OutDec = ","); paste0(10.5, "px")` gives `"10,5px"`.
- kableExtra 1.4.0 `kable_styling()` reads `attr(kable_input, "format")`; "pipe"/"markdown" go
  through `md_table_parser()` to HTML, so the pre-formatted string is right there too. Under
  OutDec = ",", `format = "pipe"` and `format = "markdown"` both give `font-size: 10.5px;`.
- Only `htmlTable_styling()` and `pdfTable_styling()` (via `styling_latex_font_size()`, which
  does `font_size + 2`) read `font_size`; no later step (footnote, column_spec, scroll_box) reads it.
- Integer `font = 9L`: `sprintf("%.15g", 9L)` gives `"9"`, table gets `font-size: 9px;`.
- Extremes match the old output: `1e-20` gives `1e-20px`, and `paste0()` also gave the exponent
  form. NA and NULL behave as before (NA gives `NApx`, as `paste0()` did; NULL falls through to
  kableExtra's option).
- LaTeX guard: `format = "latex"` by name or by position keeps the number. Removing the guard makes
  kableExtra fail with `font_size + 2 : non-numeric argument`, so the new latex test would go red.
  The OutDec test goes red without the fix (kableExtra writes `10,5px`).
- Evaluation order: `font` (default `chf_font()`) is forced after `html_kable()`, as before.

## Clean

No issues found.
