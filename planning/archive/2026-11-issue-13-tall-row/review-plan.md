# Plan review — #13 (Plan agent, delivered 2026-11-17)

Read-only review of the plan against the issue, the code and pagedown's paged.js. Verdicts are
the session's, checked against the code or the probe data.

| # | kind | finding | verdict |
|---|---|---|---|
| B1 | Blocker? | paged.js reads computed `break-inside` per node, so a class on one `tr` overrides `.chf-kable tr`; probe the mixed-class print first | Agreed; the threshold probe prints every hanging length with the class, the go/no-go |
| B2 | Blocker? | Column widths must be the page's (header + the row), not the whole table's | Already the basis: `probe_row_height.R` and `chf_kable_height()` lay each row out alone with the header |
| G1 | Gap | Probe the threshold with a fixed-height cell too, mid-table and as row 1 | Taken: a fixed-height probe (td `height`) stepping 700-900 px, row 5 and row 1 |
| G2 | Gap | Header height in the same narrowed layout; `<br>` headers | The estimate lays the header out with the row; `<br>` handled by G5 |
| G3 | Gap | Row 1 shares the first page with the caption | Taken into the fixed-height probe (row 1) |
| G4 | Gap | Tables marked `chf-kable-wrap` need their own branch, after the wrap decision | The estimate has a `wrap` branch; wiring runs it after the width decision |
| G5 | Gap | `<br>` is a forced break, a plain newline is a space | Taken: the height estimate distinguishes them |
| G6 | Gap | Greedy wrapping needs space-vs-hyphen breaks | Handled: words split at spaces, then at `chf_unbreakable()` breaks with no space |
| G7 | Gap | Block HTML under `escape = FALSE`, an em/keyword font, the tfoot, `col_width_min` | Documented as limits; `col_width_min` carried into the layout |
| G8 | Gap | Mark only tbody rows of the main table; say how the warning names a row; cap the list | Taken |
| G9 | Gap | State the threshold as height − header − spacing − margin, from the probe's error spread | Taken |
| A1 | Assumption | The fixed-layout hang of #1 may have a second cause | Stays a limit (chef ships no fixed layout); not this issue |
| A2 | Assumption | Count `.pagedjs_page` to call a hang early | Not needed: the threshold probe is under 15 min |
| A3 | Assumption | Line height depends on the font | pagedown sets `line-height: 1.3`, a number, so it is the type size's; the font changes widths, not line height; noted for Linux CI |
| A4 | Assumption | A split row may lose its id | Owner accepted; the render test asserts the PDF builds, the end marker and the other ids, not that row's id |
| Acc | Acceptance | Tests at `pscis_9` 12 px, `font = NULL` and `chef.width_paged = 800` will warn on height | Taken into Phase 2: changed on purpose, pinned to the observed print outcomes |
| Acc | Acceptance | Keep near-threshold prints out of the suite; use the 8,986-character row in the render test | Taken |
| Scope | Scope | `chef.height_paged` validated like `chef.width_paged` | As planned |
