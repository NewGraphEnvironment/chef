# Findings — Backlog move 8: chf_dt() on lt (#79)

## Issue context

**If we do it:** `chf_dt()` runs on lt, a maintained engine, before forwarders and outside users depend on `...` reaching DT. **If we never do:** chef stays on a maintenance-only DT and keeps its `OutDec` workaround indefinitely, and a later switch breaks callers who pass DT options.

From `planning/backlog.md`, move 8. Run `/planning-init <this issue>`. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 8.

## Batch 9: chf_dt() on lt

- **Why here:** DT is maintenance-only (#75's verdict, in `research/table-engine.md`, "lt as the engine"); the switch costs least before outside users exist.
- **Touches:** `R/chf_dt.R`, `tests/testthat/test-chf_dt.R`, `DESCRIPTION`, `vignettes/chef.Rmd`, `research/table-functions.md`, a new `inst/chf_dt/chf_dt.js`.
- **Decided at the gate:** keep the name `chf_dt()` or rename it with a forwarder; what `...` (passed to `DT::datatable()` today) becomes; how the frozen-column script and stylesheet reach a Shiny app.
- **First:** measure the three gaps #75 left: a filter on a text column, the CSV download in Shiny, and column alignment.

| issue | title |
|---|---|
| #76 | Move chf_dt() from DT to lt for the web book and Shiny |


## Member #76

## Why

DT, the engine behind `chf_dt()`, is maintenance-only. #75 measured lt (yihui/lt) as its successor; the results are in `research/table-engine.md`, "The web engine after DT". lt does what `chf_dt()` gives a reader in the web book and Shiny. Frozen columns and the numbered caption would be chef's to write. The Excel button and reader-dragged column order are dropped (decided on #75).

Print stays on kableExtra. lt prints the long table only under the same paged.js rules chef already carries, so moving print would save little (#75).

## What #75 measured that this must keep

- **Under a comma `OutDec`** (and with a negative `scipen`):
  - sliders build for numeric and Date columns, and nothing is thrown
  - cell values are unchanged
  - a slider filters, and the CSV download holds exactly the filtered rows

  This needs xfun >= 0.63, where `tojson()` stopped following `OutDec`. lt itself asks for 0.62. The `OutDec` pin in `chf_dt()` would go.
- **`auto_format = FALSE`.** lt's default writes 197380 as `197 380`, with a no-break space as the thousands mark.
- **The numbered caption is written by chef beside the table**, as `chf_dt()` does now with `chf_caption()`. bookdown does not number a label inside `lt_header()`, and the cross-reference then points at nothing. lt isn't an htmlwidget, so `htmlwidgets::prependContent()` isn't available: the caption has to reach the page another way.
- **Frozen left columns (`cols_freeze_left`, default 3):** `position: sticky !important`, a `left` offset and an opaque background on each frozen column's cells. `!important` is needed because lt's resize handle sets `position: relative` on header cells. Each `left` must come from the measured widths, re-measured with a `ResizeObserver`: fixed offsets left gaps of 25–112 px and overlapped after a resize drag. That took 4 CSS rules and 16 lines of script (`research/table-engine/probe_lt_frozen.R`). A row group's label row scrolls with the table. A spanner row needs its own rule: `:nth-child()` counts a row's cells, not its columns, so a spanner row's cells don't line up with the frozen columns.
- **Type size:** `lt_css()` sets `chf_font()`'s web size (11 px). lt's `lt_css()` rules use `@scope`.
- **Page length:** `pager = c(5, 10, 25, 50, Inf)`. The all-rows entry is drawn `∞`, not "All".
- **HTML in cells:** `lt_html()` replaces `escape = FALSE`.
- **Not measured by #75:** a filter on a text column, which `chf_dt()` gives every column (the probes filtered numbers and dates); the CSV download in Shiny; `chf_dt()`'s column alignment (`col_align`, centred by default).
- **Shiny:** `lt_output()` and `render_lt()` replace `DT::renderDT(server = FALSE)`. They draw and filter under both decimal marks.

## Open at the plan gate

- Keep the name `chf_dt()`, or a new name with a forwarder?
- What happens to arguments passed through `...` to `DT::datatable()`?
- Whether a chef stylesheet or script for the frozen columns reaches a Shiny app, given that chef's stylesheet and script reach a document only through `chf_kable()` in a knit.





## Found while planning (2026-12-01)

- lt on CRAN is 0.5; 0.5.32 (r-universe, toward 0.6) has `filter = "auto"`, `@scope` in `lt_css()` and the pager's ∞. xfun 0.63 is on CRAN.
- `lt:::lt.default(data, auto_format, auto_label, show_types, ...)` silently drops unknown names: `lt::lt(data.frame(a = 1), escape = FALSE)` returns a table, no error.
- A class prepended to an `lt_tbl` survives piping `lt::lt_html()` afterwards.
- `knit_print.lt_tbl` writes raw HTML (`knit_asis`), not htmltools tags, and adds lt's assets once per document. `render_lt()` ships `x$css` (a path becomes its content) but no script, so a chef script reaches Shiny only from the UI side.
- Across local report checkouts, the ~40 `my_dt_table()` calls pass `cols_freeze_left` (41), `escape` (29), `page_length` (25), `font_size` (2); `escape = FALSE` is the only argument that goes through `...`.
- Nothing in `R/` but `chf_dt.R` uses DT or htmlwidgets. `chf_dt()` is called in `test-chf_caption.R:103`, `test-chf_kable.R:2180`, `README.Rmd:62`, `vignettes/chef.Rmd`, `_pkgdown.yml`.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Phase 1: the three gaps (2026-12-01, lt 0.5.32, Chrome 158)

- `probe_lt_gaps.R` → `results_lt_gaps.csv`; `probe_lt_shiny.R` → `results_lt_shiny.csv`. All pass under `OutDec` `.` and `,`, nothing thrown.
- Text filter: many-valued text column → funnel with an expression box ("Stratton" kept 2 of 2 expected, CSV 2 rows); ≤10 values → checklist (unticking "Barrier" kept 29 of 29, NA included).
- `lt_align(names, "center")` centres every column-label `th` and every body `td`.
- Pager: the first size is the start, and the menu keeps the given order (`10 5 25 50 ∞`). chf_lt() writes `c(page_length, the rest ascending)`. lt has no separate "starting size"; a possible upstream offer, cosmetic, not filed.
- Shiny CSV: 12 rows unfiltered (not the page of 5), 1 row (id 197391) filtered.
- `chf_caption()`'s default tip (click a sort arrow before scrolling) is DT-only: lt's last column is in view after scrolling with no click. Phase 4 files an issue for the default text.
- lt's `auto_label` writes `stream_name` as `stream name`, in the header and the CSV. chf_lt() keeps lt's default; `auto_label = FALSE` passes through `...`.
- Probe snags: column headers are labelled in the browser, so the probe finds cells by position; the CSV header carries the labels too.

## Phase 2: chf_lt() (2026-12-01)

- lt stores `auto_format` only when FALSE; `show_types = TRUE` lands as `types`.
- Under `scipen = -5` xfun 0.63 writes `1.25e+00` into the spec: valid JSON, the same number. Only `OutDec` leaves the spec byte-identical.
- lt marks its assets written in `knitr::opts_knit` (`knit_once`). Calling `knitr::knit_print()` outside a knit sets that flag for the rest of the session, so the next document got no lt CSS/JS. A test that prints outside a knit must restore `opts_knit`.
- lt builds `.lt-wrap` and the table in the browser; the saved page holds lt's CSS, its JS and the spec (with `"data-chf-freeze"`), not the table markup.
- `xfun` is in `Imports` for its floor only; `@importFrom xfun tojson` keeps R CMD check's "Imports not used" note away.

## Phase 3: frozen columns (2026-12-01)

- lt replaces the whole `tbody` on every redraw (`show()`, lt-interactive.js:399), so offsets live on the wrapper as `--chf-left-j` and the sticky rules are per-table `lt_css()` rules (lt scopes them with `@scope` to the wrapper and ships them to Shiny).
- lt keeps a `window.LT.onMount` list it finds before loading (lt.js:834), and pushes plugins onto it after; chef's script registers there and scans tables already drawn.
- Measured offsets equal the column starts once lt's layout settles (58.19, 116.09 px on the test table); the first read can come before the ResizeObserver catches up, so the browser test waits on the property with a deadline rather than reading the first frame.
- Page 2 changes the column widths; the offsets follow (ResizeObserver), and the check is against the cells' own header cells, not page 1's positions.
- Mutation: with the script's `setProperty` removed, the frozen-column test fails 8 times; restored, it passes.
- `options(scipen = -5)` set in a knit chunk outlives `rmarkdown::render()` in the same process, and chromote then writes its own numbers in e-notation: `Target.createTarget` times out. The test page restores the options in a later chunk.
- Shiny (`probe_lt_shiny.R`, `results_lt_shiny_frozen.csv`): with `chf_lt_output()`, the box scrolls, the free cell moves -300 px, the frozen cells 0 px, gaps 0 0.
- Plan review decisions (all in `review-plan.md`): `auto_label = FALSE` and `search = FALSE` by default (`chf_dt()` parity); caption kept from pandoc with `htmlPreserve()`; `caption_text` before `...` kept (a DT-era `caption =` becomes the numbered caption); `Remotes: yihui/lt` left unpinned.

| Error | Resolution |
|-------|------------|
| chromote `Target.createTarget` timed out on the second browser test | the first page's `options(scipen = -5)` outlived the render; restore it in a later chunk |

## Phase 4 and validation so far (2026-12-01)

- Filed #80 (drop `Remotes: yihui/lt` once lt 0.6 is on CRAN), #81 (`chf_caption()`'s default tip is DT-only), #82 (try pkgdown `as_is: true` now that `chf_lt()` is not an htmlwidget). #17 and #56 bodies now name `chf_lt()` and the forwarder's translations (`escape = FALSE` → `lt::lt_html()`, `"dt-center"` → `"center"`, arguments by name).
- Full suite (`devtools::test()`, 17:45–17:48 UTC): 177 tests, 0 failed, 0 errors, 1 skipped ("a paged print leaves nothing in the temp directory", Linux only). The chromote and web-book tests ran.
- Lint against `origin/main` (worktree): main 0 lints, branch 1 (`outputId` in `chf_lt_output()`), renamed to `output_id`; now 0.
- `devtools::check()` at d0c475b (17:50–17:54 UTC): 0 errors, 0 warnings, 1 note ("unable to verify current time", the check's clock probe, not the package).
- pkgdown article built from a worktree of d0c475b with the branch installed: one lt table, drawn with its pager (10 of 120 rows), chef's script linked and its offsets set, the caption as lt's title (unnumbered on the site, #44), nothing thrown.

## Code check, round 1 (2026-12-01)

- Finding 1, confirmed and fixed: in lt's rowspan mode (a grouped data frame, or `lt_group()` with labels of 20 characters or fewer) the label row opens with the group heading and only a group's first rows open with a group `<th>`, so `td:nth-child(j)` froze a different column from row to row. Rules now count data cells (`td:nth-of-type()`, `:nth-child(j of :not(.lt-row-group))`); the script measures data headings and, with exactly one group heading, marks the wrapper `chf-frozen-group`, freezes that column at the left edge and starts the offsets after it. The browser test gained a rowspan and a separator case; with the old selector restored it fails 4 times on the rowspan case.
- Finding 2, confirmed: a `task_plan.md` checkbox carried a private repository's script path, copied from the planning skill. Scrubbed from every commit on the branch (unpushed), so the history the repo publishes never held it; the commits after the baseline have new SHAs.

## Code check, round 2 (2026-12-01)

- Round 1's rowspan fix held (reviewer probed sorting by group and data column, Shiny re-renders).
- Finding, confirmed and fixed: the sticky rules travel with the table's spec to any page, but only chef's script sets `--chf-left-j`; without the script every frozen column fell back to 0 px and stacked. Every freeze rule now starts `&.chf-frozen`, a class the script adds after setting the offsets. New browser test on lt's own page (no chef script): every column scrolls, none covers another; with the gate removed it fails twice. Not inside round 1's fix: the rules date from Phase 3.

## Code check, round 3 (2026-12-01)

- Mechanism (reviewer): R wrote the freeze rules once, at knit time, from a fixed picture of a page only the browser sees (which cell is column j, that offsets are set, which rows hold data cells, what colour lies behind a cell), and the CSS selectors and the script's measurement had to agree with it by coincidence.
- Two more instances, both confirmed: `background: Canvas` hid row stripes and `lt_style(rows =)` colours and made the frozen columns white under gitbook's night theme; `<tfoot>` (the `lt_summary()` grand row, the plot footer row) was never frozen.
- Fixed at the mechanism: `chf_lt.js` now marks the frozen cells in every row itself (`chf-frz`, `data-chf-col`, `chf-frz-g`), sets the offsets, paints each cell with the colour behind it (composited from its own and its ancestors' backgrounds, chef's paint taken off first), and adds `chf-frozen`; R's rules only style marked cells under that class. Re-runs on table mutations, label resizes and page class/style changes outside any frozen wrapper (so two tables cannot repaint each other forever).
- New browser tests: a footer summary row stays under its frozen columns; in the web book's day and night themes every frozen body cell carries the colour behind its row. Mutations: plain white paint fails the night test twice; skipping `<tfoot>` fails the summary case once.
- f497e82 itself held. Not inside a previous fix: both instances date from Phase 3.

## Code check, round 4 (2026-12-01)

Five findings, all inside round 3's fix (25541b7), all confirmed:
1. `paint()` wiped a colour lt writes on a frozen cell (`lt_color()`, `lt_style(columns =, bg =)`): on the second run the cell's inline colour equalled chef's stored one and was cleared.
2. The theme observer listed `class`, `style`, `data-theme`, missing `data-bs-theme` (bslib dark mode, pkgdown's switch) and stylesheet swaps: round 3's mechanism again, a fixed list standing in for "the page's colours changed".
3. A detail table lt nests in a row is inside the outer frozen wrapper, so `closest()` set it up and it wrote the outer table's offsets (to 0, at lt's hidden presize).
4. No teardown: replaced tables (Shiny re-render) kept page-wide observers and re-ran on every class change.
5. Every page class or style change repainted every frozen cell: 63,009 `getComputedStyle` calls, about 270 ms, on a 3,000-row table at ∞.

Fixed by taking the painting out of the script: frozen cells `background-color: inherit` (lt's inline cell colours win), rows take `--chf-bg` through a zero-specificity rule (page and lt stripes and row colours win), the script measures one value (`--chf-bg`, the colour behind the table) on any attribute or node change outside a frozen wrapper, sets up only a table whose own parent is the frozen wrapper (scan: `wrapper > .lt-table`), writes only what changed, and disconnects once its table is detached. New browser tests: an `lt_color()` column keeps its colour after a redraw; a `data-bs-theme` switch updates `--chf-bg` and the frozen cells follow; a row's detail table leaves the offsets settled before and after opening; a removed table makes no `getComputedStyle` call on later page changes. Round 3's script fails the new tests (1 and 3 failures); the new script passes all 27.

## Enumeration: every assumption the frozen columns make about the page as drawn (revised after rounds 5, 6 and 7)

The mechanism rounds 1–4 named: a fact about the page as the browser draws it, fixed in advance (by R at knit time, or by a list in the script) where it has to be read from the live page. The candidate set is every place `chf_lt_freeze()` (R/chf_lt.R), `inst/chf_lt/chf_lt.js` or `inst/chf_lt/chf_lt.css` reads or assumes something about the page, taken from the code line by line. Round 5 found rows 9-11 false as first written (dc75af3) and two assumptions missing (now 21, 22); the rows below are as revised. Each row: what is assumed, and where it comes from now.

| # | assumption | source now | live? |
|---|---|---|---|
| 1 | which table to set up | `tbl.parentElement` matches `.lt-wrap[data-chf-freeze]` (onMount and scan `wrapper > .lt-table`) | DOM |
| 2 | how many columns, k | `data-chf-freeze` (R) | fixed by the caller, as intended |
| 3 | the column-label row | last `thead` row: lt inserts its control row at position 0 and spanner rows above the labels (lt.js:625-646, lt-interactive.js) | DOM |
| 4 | group cells in a row | `th.lt-row-group` (lt.js:644, 680, 682) | DOM, per row |
| 22 | cells on show | a cell with no client rects (a column hidden through lt's column menu) is skipped: k counts columns on show | DOM, per row |
| 25 | the frozen columns fit | of the k, only as many as fit in half the box are frozen; ResizeObserver on the box | measured |
| 26 | the page reads left to right, and lt's wrapper is the box that scrolls | not handled: a `dir="rtl"` page freezes the wrong side; open, unlikely in these reports | open |
| 23 | the table is on show | a table drawn hidden (a tab) sets nothing and is measured when shown: ResizeObserver on the table | measured |
| 24 | a mark stays right | every cell of every column row is marked, re-marked or unmarked on each run, so showing a hidden column again moves the marks back | DOM, per run |
| 5 | rows that are no column | any cell `colSpan > 1`: separators, detail, no-match, notes, pager (lt.js:709, 774) | DOM, per row |
| 6 | footer plot row's group fillers | first nGrp `<td>`s of `tr.lt-plot-foot` (lt.js:779-780) | DOM, from lt's markup |
| 7 | where each column starts | label cells' measured widths, single group heading first, divided by the table's drawn-to-layout ratio (a `transform: scale()`; a ratio within 1% of 1, from the rounded `offsetWidth`, is none) | measured; ResizeObserver on those cells and on the table |
| 8 | the body after a redraw | MutationObserver on the table (childList, subtree): lt replaces the body | DOM |
| 9 | the colour behind the table's rows | `--chf-bg` measured from the table's first body upward (a colour on the body, table or wrapper counts), composited, and for the footer's rows `--chf-bg-foot` from the footer up; any notation read through a one-pixel canvas; with no opaque layer, the browser's `Canvas` at that spot (follows `color-scheme`) | measured; any attribute or node change outside a frozen wrapper, `prefers-color-scheme`, a `background-color` transition ending |
| 10 | a cell's own colour | `chf_lt.css`, outside lt's `@scope`: frozen cell `background-color: inherit` inside `:where()` (no specificity), so a colour by class, element or inline style wins | CSS cascade |
| 11 | a row's colour | `chf_lt.css`: `:where(.lt-wrap.chf-frozen > table > tbody > tr, … tfoot > tr)` at no specificity, outside lt's `@scope` (where `&` counts as a pseudo-class and wins by proximity), so any stripe or row colour wins | CSS cascade |
| 12 | the header's colour | `thead tr` inherits lt's `thead { background: Canvas }` | CSS cascade |
| 13 | sticky beats lt's `position: relative` | `!important` | CSS |
| 14 | stacking | lt `thead` z-index 2; frozen cells 1; frozen header cells 3; lt's column menu and filter popovers 4 (`chf_lt.css`), over the frozen header cells | CSS |
| 15 | the script ran | every rule under `&.chf-frozen`, added last | DOM |
| 16 | the table is still on the page | `isConnected`; observers disconnected once not | DOM |
| 17 | other frozen tables | page changes inside any frozen wrapper ignored; each table its own observers | DOM |
| 18 | load order of chef's script and lt | `LT.onMount` list kept by lt either way, plus a scan | DOM |
| 19 | Shiny | `chf_lt_output()` brings the script; `render_lt()` carries rules and `wrap` | measured (`results_lt_shiny_frozen.csv`) |
| 20 | pages without the script | nothing frozen (row 15); documented | tested (lt's own page) |
| 21 | a row's colour is opaque, and the page colour changes only with the page | not assumed: a partly transparent row colour lets what scrolls under a frozen cell show through, a gradient or image behind the table shows in the rows as one colour, and a page colour that changes with no change to the page (a media query other than the colour scheme, `:hover`) is read at the next change; documented limits | documented |

Rows still fixed rather than read: 2 (by design), 21 (documented limits) and 6 (lt's markup for a footer plot row; a change in lt would show as a misaligned plot footer, not a hidden column). Rows 3–5 rest on lt's markup too, read live per row. Known limits, documented: spanner rows are not frozen; two or more rowspan group columns scroll away.

## Code check, round 5 (2026-12-01)

The enumeration did not stand: rows 9, 10, 11 false, two rows missing, each the mechanism again, inside round 4's fix. All confirmed:
1. Inside lt's `@scope{:scope{}}` the row rule's `&` is a pseudo-class: (0,1,2), and proximity wins ties, so frozen tables lost a page's stripes everywhere.
2. The frozen cell's `inherit` at (0,3,0) beat a cell colour by class (lt's documented `lt_style(class =)` pattern) or element.
3. `--chf-bg` started above the wrapper, read only `rgb()`, and fell back to white: a dark `color-scheme` with no colour set, `oklch()`, a colour on the wrapper.
4. A partly transparent row colour made the frozen cell see-through (no row covered it).
5. A column hidden through lt's column menu counted toward k (no row covered it).
6. `same_bg_js()` compared against chef's own rule (verification reading its own output).

Fixed: colour rules moved to `inst/chf_lt/chf_lt.css` (in the dependency, with the script), inside `:where()`, outside lt's scope; `--chf-bg` from the wrapper, any notation via canvas, `Canvas` probe as the floor; hidden cells skipped; 4 documented as a limit with gradients. Tests compare each frozen cell with the same cell of an unfrozen copy of the table on the page; new cases: page stripes and a cell coloured by a page rule (columns 1-3), a dark scheme with no colour set, a hidden column. Round 4's code (dc75af3, in a worktree) fails the new tests 6 and 2 times; the new code passes all 29.

## Code check, round 6 (2026-12-01)

The revised enumeration did not stand: rows 7, 9 and 22 incomplete, five rows missing. Five findings, confirmed; 1 and 2 inside round 5's fix (skipping hidden cells):
1. A table drawn hidden (a tab) set no offsets and marked nothing, but took `chf-frozen`; shown, nothing re-ran. Regression from 0cd5ac2.
2. Marks were only added: hiding a column and showing it again left the fourth column marked as the third.
3. A colour on the table or body was painted over: `--chf-bg` was read from the wrapper up.
4. A theme switch that eases `background-color` was read at the switch and kept.
5. Under `transform: scale()`, offsets came from drawn widths while `left` is laid out unscaled.

Fixed: ResizeObserver on the table and nothing set while no column is on show; every cell of every column row marked or unmarked on each run; `--chf-bg` from the first body up; `transitionend` for `background-color` re-reads it; widths divided by the table's drawn-to-layout ratio (within 1% of 1 counts as 1, after the rounded `offsetWidth` nudged offsets on an unscaled page in the first try). New tests for each; round 5's code (0cd5ac2, worktree) fails them 2, 1, 2 and 3 times; the new code passes all 30. Documented with row 21: a page colour that changes with no change to the page (a media query other than the scheme, `:hover`).

## Code check, round 7, and how the loop ended (2026-12-01)

Round 7 judged round 6's fix sound (it re-ran the transition test's steps with the listener removed and saw it fail). Three findings, none inside round 6's fix, all confirmed:
1. Frozen columns can take the whole box: the bundled table's raw names at the default k = 3 in a 420 px web book left columns 4-13 out of reach (as DT's FixedColumns did; not a regression).
2. lt's column menu (z-index 1) opens inside the sticky header under the frozen header cells (z-index 3): the boxes for the frozen columns could not be clicked.
3. Footer rows took the colour read from the body.

Fixed: only as many of the k columns as fit in half the box are frozen (ResizeObserver on the box), documented in the roxygen; lt's menus and popovers at z-index 4 in `chf_lt.css`; footer rows from `--chf-bg-foot`, read from the footer up. New tests for each (the narrow one with the table's raw names at 375 px, the menu one with the reviewer's call); round 6's code fails them 3 and 1 times; the new code passes all 31.

Open, not fixed: a right-to-left page freezes the wrong side, and the code assumes lt's wrapper is the box that scrolls (enumeration row 26).

**The loop did not reach its stopping rule.** Rounds 4, 5 and 6 each found defects inside the previous fix, so only an enumeration that holds ends it, and round 7 found the enumeration incomplete again (rows 9, 14, a missing 25). After round 6 the owner chose one more round, then the PR, with what remained listed as open (answer recorded 2026-12-01). Spend: one plan review and seven code-check rounds, eight reviewer agents, against a bound of about five. Every round found real defects; all after round 1 were in the frozen-column script, narrowing from a wrong column frozen to scaled slides and eased theme switches.

## The look change (after the PR opened, owner's request, 2026-12-02)

Owner: options 1 (lt's header in the page's colour, not `Canvas`) and 2 (DT's look). Review rounds on the change: `review-look-round*.md`.

Enumeration: every rule chef writes that colours or rules a cell, and what it must win or lose against (after round 2 of the look change).

| rule | where | specificity | must win over | must lose to |
|---|---|---|---|---|
| bold labels `thead tr:last-child th` | lt_css (scoped) | (0,1,3), (0,2,3) with the scope | lt `th { font-weight: normal }` (0,1,1) | nothing |
| cell rules `&.chf-frozen tbody tr td` (+ `:first-child`) | lt_css, waits for the script | (0,2,3) | lt `.lt-table tbody :not(:last-child) :is(td, th)` (0,2,2) | a page border rule of higher specificity (accepted) |
| base row colour `tbody > tr`, `tfoot > tr` | chf_lt.css `:where()` | 0 | nothing | any page or lt row colour |
| odd-row shade, hover | chf_lt.css `:where()`, after the base rule | 0 | the base row rule (order) | any page or lt row colour |
| header row `thead > tr` inherit | chf_lt.css `:where()` | 0 | — | — |
| header `thead` background `var(--chf-bg-head)`, measured from the table up | chf_lt.css | (0,3,2) | lt `.lt-table thead { background: Canvas }` (0,1,1) | a page `thead` rule above (0,3,2) (accepted) |
| frozen cell inherit | chf_lt.css `:where()` | 0 | — | a cell colour by class, element or inline style |
| sticky, `left`, z-index | lt_css, waits for the script | ≥ (0,2,0) | lt `position: relative` on resize handles (`!important`) | — |

Every colour rule waits for `chf-frozen`, so a page without chef's script keeps lt's look; `--chf-bg` is measured from the body, `--chf-bg-foot` from the footer, `--chf-bg-head` from the table (round 3 of the look change found the header taking the body's colour).

Look change review: round 1 four findings (k = 0 froze a group; shades white without the script; lt's border won; tests compared chef with chef), round 2 two (shades outranked page row colours; two tests still chef against chef), round 3 two (header took the body's colour; a regex test could not match). Each fixed, each new test shown to fail on the commit before it. Round 3 checked the enumeration above and found it complete, and true with two corrections, now applied; the loop ended on that enumeration.
