# Plan review — #26 (Plan agent, delivered 2026-11-17)

Reviewed the plan and the work through the uncommitted Phase 3. Findings, with the verdict
from probing each one (pandoc 3.9.0.2, kableExtra 1.4.0):

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Gap | The pattern misses `#. one` (ordered list), `(@) one` / `@. one` (example lists), `[1]: x` (reference definition: the cell's text and `</td>` vanish), `[^1]: x` (footnote definition: the rest of the table vanishes), `> q` under `escape = FALSE` (blockquote). Offers (a) wrap every cell not starting with `<`, or (b) extend the pattern. | Reproduced every case; a span fixes each. Took (b): wrapping every cell would put a span around `escape = FALSE` cells holding block HTML after text. |
| 2 | Gap | `format = "pipe"` / `"markdown"` skip the escape, then `kable_styling()` rebuilds them as HTML with `- a` intact, even outside a knit. | Reproduced (format attr `html`, cell `- a`). Escape moved after `kable_styling()`. |
| 3 | Gap | Cells added after `chf_kable()` returns: `add_header_above()` labels, and `column_spec(link =)` drops the span. `pack_rows()` and `footnote()` start with a tag, so are safe. | Documented as limits. |
| 4 | Gap | A caption like `1. Sites` outside bookdown can still become a list. | Documented as a limit. |
| 5 | Gap | Lazy match closes the span inside a nested table in an `escape = FALSE` cell. | The pattern now stops at `<table`, so such a cell is left as it was. |
| 6 | Ordering | Same as 2. | Done with 2. |
| 7 | Assumption | Evidence from pandoc 3.9.0.2 only. | Spot-checked under RStudio's bundled pandoc (findings.md). |
| 8 | Assumption | Span survives `row_spec`, `column_spec(italic/bold/width_min)`, `collapse_rows`; not `column_spec(link =)`. | Folded into 3. |
| 9–10 | Scope | Plan text out of date (`- - -` → `<span>-</span>`; abbreviation-join line moot; `-<b>x</b>` is in the tests, not the probe). | Plan text corrected. |
| 11 | Acceptance | `test-chf_kable.R`'s pipe test asserts the defect. | Replaced: latex → no span, pipe and markdown → span. |
| 12 | Acceptance | Add the constructs of 1 to `md_marked`, and `[^1]: x` to the render table. | Done. |
| 13 | Acceptance | The width test passes with or without the escape; don't count it toward the no-op check. | Agreed; the span and render tests are the guard. |
| 14 | Acceptance | Render the footnote as text; probe's `as_written` whitespace. | Footnote checked in the render test; the probe already collapses whitespace (reviewer read an earlier copy). |
