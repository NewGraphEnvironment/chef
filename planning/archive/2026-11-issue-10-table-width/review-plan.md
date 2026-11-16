# Plan review — #10 (Plan agent, spawned 2026-11-15T23:55Z, delivered after Phase 1 landed)

Condensed from the agent's reply; verdicts after each item are ours, checked against Phase 1's
Chrome measurements (`findings.md`).

## Blocker

- **B1** A whitespace-only split warns on both printed configurations (624, 628 px with padding
  and bold headers). Use the ICU line breaker, `stringi::stri_split_boundaries(type = "line")`
  (installed through kableExtra → stringr). *Confirmed by Chrome (road name 62.7 px, not 119).
  Phase 2 compares ICU with the regex per column against Chrome and keeps the closer.*
- **B2** `par(ps = 6.75)` reads 6. *Confirmed independently in Phase 1; the helper scales with `cex`.*
- **B3** chromote would run paged.js and could hang. *Done: Phase 1 disabled page scripts.*
- **B4** Existing tests call `chf_kable()` in paged output with `format = "latex"`, `"pipe"` and
  `"markdown"` under a LaTeX knit (`test-chf_kable.R:147-166`); xml2 cannot read those. Check only
  when the styled table is HTML; a `format = "pipe"` in an HTML knit loses the `chf-kable` class.
  *Folded into Phases 3 and 4: measure the styled HTML, add the class to whatever class
  attribute the table has, and the rule does not depend on `chf-kable`.*

## Gap

- **G1** Headers bold. *Confirmed in Phase 1; the helper measures `th` bold.*
- **G2** Padding comes from the report's CSS. *Stated as an assumption in the roxygen and Limits;
  pinning it (S1) changes the look and is not taken.*
- **G3** `footnote()` writes a `tfoot` cell with `colspan="100%"`; the caption counts too.
  *The helper reads `thead` and `tbody` only, and measures before the footnote. Caption noted.*
- **G4** `col_width_min` unmeasured. *Phase 2 adds a configuration with it.*
- **G5** `font` may be a string (`"12px"`, `"0.8em"`, `"small"`) or `NULL` (body 10 pt). *Phase 4
  rule: a number or `"<n>px"` / `"<n>pt"` is measured; `NULL` is 13.33 px; anything else skips the
  check. Tested.*
- **G6** knitr writes the warning into the document, and drops it under `warning = FALSE`; the
  print test cannot see a warning from inside `render_book()`. *Documented as for the scroll
  message; the print test asserts on the PDF and sets `chef.font_paged = 12` with withr.*
- **G7** Device side effects: evaluate stops capturing plots when another device is current.
  *The helper restores the caller's device; tests cover no device open and a non-last device
  current.*
- **G8** `<br>` under `escape = FALSE` runs words together; characters outside Latin-1 measure
  narrow. *`<br>` read as a break; non-Latin-1 characters measured as "M". Tested.*
- **G9** Reuse the scroll message's caption naming; validate `chef.width_paged` in paged output
  only. *Folded.*
- **G10** With `lang: en`, Chrome hyphenates and the table narrows. *Errs toward warning; noted in
  Limits.*
- **G11** Helvetica assumed. *Roxygen and Limits.*

## Assumption

- **A1** Phase 1 cannot locate the hang threshold. Bracket it with `run_engines.R` at widths just
  over 589 (`ncol=10` ≈ 596, `ncol=11`, `font=10`, `font=11`). *Added to Phase 2.*
- **A2** 589 px is right; confirm from paged.js. *Arithmetic stands (8.5 in − 60 mm); not re-measured.*

## Ordering / Acceptance / Scope

- **O1** Compare per column, not only totals. *Done in Phase 1 diagnostics; Phase 2 records it.*
- **O2** Guard the default (13 columns, 9 px, 574 px): the existing print test asserts no warning
  text and no `chf-kable-wrap`. *Added to Phase 3.*
- **O3** stringi to Imports if used. *Phase 4.*
- **AC1** Bound the estimate's error against Chrome per configuration. *Phase 2.*
- **AC2** Test the cut-to-300 configurations too. *Phase 3.*
- **AC3** Revise item 3, the Width bullet and Limits. *Phase 5.*
- **S1** Pin cell padding in `chf_kable.css`. *Not taken: changes the look, needs the owner.*
- **S2** `sub()` on the styled HTML keeps the attributes; measure after `column_spec()`.
  *The helper takes `col_width_min` directly instead.*
