# Code check, round 7 (2026-12-01)

Scope: `git diff 141a4ed...HEAD` at c7545c3, testing the revised enumeration in `findings.md`
("Enumeration: every assumption the frozen columns make about the page as drawn (revised after rounds
5 and 6)") for completeness and truth, and c7545c3 as a fix. Measured in headless Chrome through the
suite's own helpers (`render_page()`, `render_web_book()`, `local_browser()`, `twin_chunk()`,
`settled_js()`), in a detached worktree of HEAD, since removed. lt 0.5.32.

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); 0 standalone headings read in full.
- code-check-r.md: "Shiny serves a dependency's whole `src`", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`expect_gt()` and friends take no `info` argument"; the rest not read.
- code-check-shell.md, code-check-spatial.md: no heading read (no shell or spatial code in the diff).
- index, diff and changed files read from file.

## Findings

Ranked by how likely a reader of a report's web book or a Shiny app meets each.

- **[severity: bug]** inst/chf_lt/chf_lt.js:158-171, with R/chf_lt.R:93 (`cols_freeze_left = 3`) and :209-223. **No row covers this: the frozen columns are assumed to leave room in the box.** When the first k columns are wider than the box together, the frozen cells cover the whole visible box at every scroll position, and the columns after them can never be seen. chef freezes k columns whatever the box's width. On a phone that is the common case.
  Measured with the bundled test data (`pscis_assessments.csv`, rows 1-40, names as the file holds them, as in the roxygen example) and `chef::chf_lt(dat)` at the default k = 3. I scrolled the box from 0 to its end in 20 px steps and recorded which body cells `elementFromPoint` hit across the box. In the web book (`render_web_book()`, gitbook), Chrome 420 px wide: box `clientWidth` 375, frozen width 376, scroll range 1473 px, cells seen `0 1 2` only. Columns 4-13 never appear. In the plain page (`render_page()`), Chrome 375 px wide: box 345, frozen 330, so a 15 px strip is all the rest of the table gets. Every browser test runs at 700 px with labels that wrap at spaces (`read_pscis()`), where the frozen columns fit. So no test can reach this.
  Not among the documented limits. Row 2 ("k, fixed by the caller, as intended") is about how many columns, not about whether they fit. DT's FixedColumns in the removed `chf_dt()` behaved the same way, so this is old behaviour, not a regression. But this is the enumeration's own mechanism: the box width is a fact of the page as drawn, and k fixes the frozen width in advance.
  The fix is the author's call. Either read the box width live, for example freezing nothing (or fewer columns) while the frozen width is more than a set share of `wrap.clientWidth`, which needs the ResizeObserver on the wrapper too, since the box can narrow while the table does not; or document it as a limit.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" (the defect itself has no checklist heading; candidate rule: a frozen region is checked against the live scrollport)

- **[severity: bug]** R/chf_lt.R:222 (frozen header cells `zIndex = 3`) with lt-interactive.css `.lti-cols .lti-menu { position: absolute; z-index: 1 }`. **Row 14 is incomplete: lt's own popup menus sit inside the same sticky `thead`, at z-index 1, under the frozen header cells.** The column menu (lt's eye button) drops from lt's control row over the label row. Where it crosses frozen label cells, they cover it.
  Measured with `chef::chf_lt(dat) |> lt::lt_interactive(search = FALSE, pager = 10, hide = NA, download = "csv")` at 700 px, after clicking the eye button. With no search box, lt puts the button at the left of its bar, so the open menu sits at x 15-173 px from y 110 px. `elementFromPoint` at each of its first six items: `stream crossing id -> th chf-frz`, `stream name -> th chf-frz`, `road name -> th chf-frz`, then `menu` for items 4-6. The checkboxes for the three frozen columns are hidden behind those columns' own labels and cannot be clicked. With lt's search box on, the button moves to the right of the bar and the menu reaches frozen cells only on a narrow table or box.
  chf_lt()'s roxygen names lt's column menu among its limits, so a reader is told it exists. Round 3 measured a filter panel's top ~10 px under frozen header cells and recorded "no control is hidden"; here whole controls are hidden. One remedy is to keep frozen header cells below lt's popups, for example by giving lt's `.lti-menu` and `.lti-pop-panel` a z-index above 3 through `lt_css()`. That is the author's call.
  - **Rule:** none

- **[severity: fragile]** inst/chf_lt/chf_lt.js:142-147 (c7545c3) with inst/chf_lt/chf_lt.css:10-12. **Row 9 is false for the footer: the colour measured from the table's body up is also given to every `tfoot` row.** A colour the page gives the body (`tbody`), but not the footer, now shows in a frozen table's pager row, grand summary row, footnotes and source notes. An unfrozen table shows the page colour there. This came in with c7545c3's move from `behind(wrap)` to `behind(tbl.tBodies[0])`.
  Measured with `.lt-table tbody { background: rgb(230, 240, 255) }` and `twin_chunk()`: the frozen table's first `tfoot` row (`lti-pager-row`) shows `rgb(230, 240, 255)` on the `TR`; the unfrozen copy's shows `rgb(255, 255, 255)` from `BODY`. Low likelihood, since neither gitbook nor Bootstrap colours `tbody`. The new test colours the whole table (`.lt-table`), which is the same behind the body and the footer, so it cannot tell the two apart. One remedy is to measure `tfoot` rows from the `tfoot` up, as a second variable.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## c7545c3 as a fix

- **The table drawn hidden.** The ResizeObserver on the table, together with the early return while no label cell is on show, freezes the table once it is shown. Without the fix, the test's `settled_js(3)` reads `NaN` offsets and fails, so it would catch the defect (from reading the test).
- **Marks.** Every cell of every column row is marked, re-marked or unmarked, with cells off show unmarked. The new check that `cells[3]` is no longer `chf-frz` fails on the old add-only `mark()`.
- **The colour.** It is now read from the body up, plus again on `transitionend`. Mutation check: I deleted the `document.addEventListener("transitionend", onEase)` line and ran the theme-switch test's steps. `--chf-bg` stayed `rgb(255, 255, 255)` and the wait for `rgb(20, 20, 20)` returned FALSE. The test catches that defect. With the line in place, the suite's run is the control. The table-colour test fails on `behind(wrap)`, since the rows would take the page's white and the twin would show the table's grey. It cannot see the footer case above.
- **Scale.** The width ratio, treated as 1 when within 1% of 1, is fixed correctly. Without the division, `stuck_js()`'s gap check fails, because the frozen cells overlap by a quarter of their width at `scale(0.75)` (from reading the test).
- No test added by c7545c3 passes with the defect it targets put back.

## Does the enumeration stand?

**No.** Rows 1-8, 10-13 and 15-24 are true against the code and lt 0.5.32. I re-read row 3's, 4's, 5's and 6's citations against lt.js (label row built last; control row at position 0 by lt-interactive.js:446; group cells `th.lt-row-group`; wide rows `colspan`; plot-foot fillers `<td>`). Row 14 is true as far as it goes, but it leaves out lt's popups, which share the `thead`'s stacking context (finding 2). Row 9 is false for `tfoot` rows (finding 3). And one assumption has no row: that the frozen columns fit in the box (finding 1).

Two more assumptions have no row. Neither is likely in these reports:

- Writing direction is left to right. The offsets are summed from the left and set as `left`, so on a `dir="rtl"` page the wrong columns freeze.
- The box that scrolls is lt's wrapper (lt.css `.lt-wrap { overflow-x: auto }`). A page that overrides it changes the scroll container `left` refers to.

No private references in added lines.
