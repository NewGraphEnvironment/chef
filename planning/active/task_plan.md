# Task: Backlog move 16: chf_lt() filters on a pkgdown page and over HTML cells (#120)

A reader of a `chf_lt()` table should be able to open a column's filter however few rows are left (#116), and a column shown as HTML should either be filtered by the words it shows or have its limits documented (#115). One phase per batch, one PR.

## Decided at the gate

No one approved this plan in the session that wrote it; the coordinator's plan gate reads it. Mechanisms decided here, 2026-12-27:

- **#116, both remedies are needed, not one.** The issue offers "let the wrapper scroll" or "give the table a minimum height while a filter is open". The first alone does not work: lt's wrapper is `overflow-x: auto`, which makes its `overflow-y` compute to `auto` too, so it clips the box as the table did (131 px on show of 357). So the stylesheet stops the table being the scrolling block, and chef's script gives the wrapper the height an open box needs, and takes it back when the box closes.
- **The fix is not only for pkgdown.** A page without pkgdown's rule (`main table`) cuts the box the same way, in the wrapper (measured, `findings.md`), so the script's part acts on every `chf_lt()` table with chef's script, and NEWS says so.
- **The script also moves a box sideways into the wrapper.** lt flips a box from left to right when it would pass the right edge, and on a narrow screen that can put its left side out of reach. The offset is the script's, reset each time the box opens.
- **A box of a frozen column goes above the other frozen header cells.** Its top strip is covered by them today (21 of 25 points on show): the box sits inside a header cell of `z-index: 3`, and so do its neighbours. One rule raises the header cell whose box is open (measured: 25 of 25).
- **The wrapper gives its extra height back only after a press ends.** lt closes a box on `pointerdown`; giving the height back at once moves the page under the pointer, and a click on a link just below the table missed it (measured in the review of this plan: the link moved 235 px).
- **No change to `lt_css()` rules or to `chf_lt()`'s arguments.** The rules sit in `inst/chf_lt/chf_lt.css` and the measuring in `inst/chf_lt/chf_lt.js`, which reach a knit and `chf_lt_output()` alike.
- **#115, the export half waits for a release.** lt's development version (1.0.3) writes an HTML column's cells to the CSV as text; lt 1.0 is still the CRAN release, so `DESCRIPTION` keeps `lt (>= 1.0)` in this PR.

## Open decisions

1. **What should a reader see in the filter of a column shown as HTML?** Today the checklist lists the tags (`<a href='https://example.com'>b</a>`, not `b`), and a word that is only in a tag matches. lt's development version does the same, measured 2026-12-27. The CSV reads as text from lt's next release under either answer.
   - (a) Recommended: chef leaves the filters to lt and documents it. Readers still see tags unless the report names the words itself, through a filter setting lt already has; the help page shows how (measured to work: the checklist then reads `a` and `b`). That suits a column with few different values, and it takes away the typed filter on that column. A column with many different links, such as a column of issue numbers, would get a long checklist, or keep a typed filter that matches the tags. The finding is written up as a draft report to lt, kept in our own repo; nothing is posted. Can become (b) later at no cost.
   - (b) chef's script makes the checklist and the typed filter read the words. Every report gets it with no work, for columns with many different links too, but the script reaches into how lt builds its filters, which an lt update can break without a warning. Can be removed once lt does it; nothing is deleted or published by it beyond chef's next release.
   If not answered: the build does (a).

## Phase 1: Batch 20, a filter box on a pkgdown page (#116)

- [ ] Before building: the backlog's members re-check for batch 20, as /planning-init step 4 gives it
- [ ] Write the browser tests first, in `tests/testthat/test-chf_lt.R`, and see them fail on the unchanged code. The page is `render_page()` with `main table { display: block; overflow: auto; }` and the table inside `<main>`, added by the test (no change to `helper-render.R` unless a second test needs it). The table is wider than its box at 375 px (unwrapped names), so it scrolls sideways
  - [ ] Filter one column to no row, open another column's checklist, and hit-test a grid of points over the whole box (`document.elementFromPoint`), at 700 px and 375 px, with `cols_freeze_left = 3` and `0`, for a middle column, the last column, and a frozen column. Open a box only where its funnel is in view, as a reader would
  - [ ] The same on a page without pkgdown's rule
  - [ ] The frozen columns stay put when the wrapper scrolls sideways on the page with the rule, box closed and box open: the table's own `scrollLeft` stays 0 and the wrapper's moves (reuse `edges_js()` and `stuck_js()`)
  - [ ] Each case checks its own premise: at least one frozen label cell where columns are frozen (a short first column, since only columns that fit in half the box freeze), and a table that scrolls well over 100 px at 700 px as well as at 375 px
  - [ ] Open a box with every row on show, then untick every choice in that same box: it stays whole over no rows. This is the common path, and a box that fitted when it opened is the case an early exit would miss
  - [ ] A box that grows while open (a typed condition adds a line under the box) stays whole
  - [ ] Closing the box gives the wrapper its height back. With real mouse events (`Input$dispatchMouseEvent`), a press on a link just below the table, box open over no rows, reaches the link; Escape gives the height back at once
  - [ ] lt's column menu (`hide = NA`), which hangs in the same header, is whole over no rows
- [ ] `inst/chf_lt/chf_lt.css`: `.lt-wrap.chf-frozen > table { display: table; overflow: visible; }`, specific enough to win over `main table`; and a rule raising the frozen header cell that holds an open box over its neighbours, `.lt-wrap.chf-frozen thead .chf-frz:has(.lti-pop-panel:not([hidden])) { z-index: 4; }`, with the same for a frozen group cell (`chf-frz-g`). lt's own stylesheets already use `:has()`
- [ ] `inst/chf_lt/chf_lt.js`: while a filter box or lt's column menu in this wrapper is open, whether or not it fits, set the wrapper's `min-height` to reach its bottom, plus the wrapper's border and sideways scrollbar (`offsetHeight - clientHeight`), and shift it sideways into the wrapper's visible width
  - [ ] Shift with one property (`transform: translateX()`), cleared before measuring and on close; do not clear `min-height` before measuring, since shortening the page can move the reader's scroll position
  - [ ] On opening, act inside the `MutationObserver` callback, so no vertical scrollbar shows for a frame and no column unfreezes; on a box's resize, act in `requestAnimationFrame`, as `scheduleMark()` does
  - [ ] When a press closes the box, give the height back after the press ends (`pointerup` or `pointercancel`, then the click), unless another box has opened; otherwise at once
  - [ ] Ignore a detail table's own boxes nested in a row, disconnect with the table's other observers in `gone()`, and update the header comment
- [ ] `tests/testthat/test-chf_lt.R`: the existing frozen-column, narrow-screen, detail-table and removed-table tests still pass unchanged
- [ ] Check chef's Get started article: install the branch into a scratch library, run `pkgdown::build_article("chef")` against it with the site written to a scratch folder, and repeat the hit-test and the sideways scroll there at both widths. Remove anything the build leaves in the source tree
- [ ] `R/chf_lt.R` and `man/chf_lt.Rd`: name what is left, checking each first: on a page without chef's script (plain `lt::lt_output()` in Shiny, the console viewer) the box is still cut, and so is a box in a table nested in a row's detail
- [ ] `research/table-functions.md`: why un-scrolling the table was not enough, with the numbers; its **Verified** line; the frozen-columns paragraph names the filter box
- [ ] `CLAUDE.md`, above the conventions: the sentence on what `chf_lt.js` decides names the room for an open filter box
- [ ] `NEWS.md`: a bullet under a new `# chef (development version)` heading, for every page and not only pkgdown's, saying that what follows the table moves down while a box is open; no version change

## Phase 2: Batch 21, HTML cells in the filter and the CSV (#115)

Written for (a); items that differ under (b) say so, and under (b) the documented limit names only what is left.

- [ ] Before building: the backlog's members re-check for batch 21, as /planning-init step 4 gives it
- [ ] Read the owner's answer to the open decision, then check CRAN for a new lt. If a release with the export fix is there, raise the floor in `DESCRIPTION` to it and drop the CSV from the documented limits; if not, leave the floor and say the CSV carries the tags under lt 1.0
- [ ] Read the issue's reprex once in a browser against the lt the PR requires (`id`, `what` with `<code>a</code>` and a link, piped to `lt::lt_html(~ what)`): the checklist's labels, a typed filter's count for a word only in a tag, and the CSV's text. It goes in `research/table-functions.md`, not in a test: an lt release that fixes it should not turn chef's tests red
- [ ] The permanent browser test
  - [ ] Under (a) it covers the documented recipe: the checklist reads `a` and `b`, unticking one leaves the other's 6 rows, the other column still has its filter, and chef's pager and CSV button are still there
  - [ ] Under (b) it asserts that the checklist and a typed filter read `a` and `b`, not the tags, and the work moves to `inst/chf_lt/chf_lt.js`
- [ ] `R/chf_lt.R`: a limit naming each part lt reads from the source (the checklist, a typed filter, the CSV under lt 1.0), and the recipe for giving a column's checklist its words, with what it costs (no typed filter on that column). Piping `lt::lt_interactive()` a second time replaces chef's settings, so the recipe repeats `search`, `pager` and `download`, and its filter is `list("auto", what = list(type = "checklist", box = FALSE, choices = c(...)))`: without the unnamed `"auto"` every other column loses its filter. Write it as a runnable example. Then `devtools::document()`
- [ ] Under (a): file the `upstream-draft` issue in the conventions repo, with the reprex, both lt versions, the lines, and that it blocks nothing. Search that repo first for one already filed. Post nothing to lt
- [ ] If no lt release with the export fix is on CRAN: file a chef issue naming move 16 for raising the floor and dropping the CSV limit, and place it nowhere in `planning/backlog.md`. This PR closes #115, so nothing else would carry it
- [ ] `research/table-functions.md`: what each lt version reads in the checklist, the typed filter and the CSV, dated, and which answer was built
- [ ] `NEWS.md`: a bullet under the same heading

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **#116:** the new tests fail on the unchanged script and stylesheet and pass on the branch. Then take out each part alone (the table rule, the rule raising a frozen header cell, the script's height, its sideways shift, its wait for the press to end) and see a test fail for each.
- **#115:** the reprex read in Chrome against the lt the PR requires, and against lt's development version in a scratch library.
- **The package:** `devtools::test()` split by file into parallel runs, `lintr::lint_package()` compared with `origin/main`, `devtools::document()` leaving no diff, `pkgdown::check_pkgdown()`, `R CMD check`.
- **PR body:** `Bump: patch`; closes #115, #116 and #120.
