# Findings — Backlog move 16: chf_lt() filters on a pkgdown page and over HTML cells (#120)

## Issue context

**If we do it:** a reader of a `chf_lt()` table can open a column's filter on a pkgdown page however few rows are left, and a column shown as HTML is settled by the gate in batch 21: either chef's script makes its filter's checklist and expression filter read the words it shows, or `chf_lt()`'s documentation names what lt's filters still read from the source; its CSV reads as text once lt's next release reaches CRAN and chef requires it, under either choice. **If we never do:** on a pkgdown page the filter's box is cut off once a filter leaves few rows, and a column shown as HTML lists and matches its tags in the filter with nothing in chef's documentation saying so, so a report gives up that column's links or code font where readers filter it.

Sections 20 and 21 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 16, and places it nowhere in `planning/backlog.md`.

**Waits on:** no other move.

## Batch 20: A filter box on a pkgdown page

**Why here:** one stylesheet rule for the table pkgdown turns into a scrolling block, checked in a browser with the frozen columns, beside batch 21 in the same test file

**Touches:** `inst/chf_lt/chf_lt.css`, `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `tests/testthat/helper-render.R`, `research/table-functions.md`, `NEWS.md`

#116: pkgdown's Bootstrap 5 stylesheet makes every table in an article a scrolling block (`main table { display: block; overflow: auto; }`), and lt opens a column's filter inside the table's header, so the filter's box is clipped to the table's height: 293 px of box in 129 px of table once a filter leaves a row or none, and cut off sideways near the right edge of a narrow screen. The issue's direction: in chef's stylesheet, keep the table from being the scrolling block (`display: table; overflow: visible` on `.lt-wrap.chf-frozen > table`) and let the wrapper scroll sideways, or give the table a minimum height while a filter is open; then check the frozen columns. In a knit, chef's script adds `chf-frozen` to every `chf_lt()` table, frozen columns or none, so that selector reaches a table with no frozen columns too; it misses a page without chef's script. The batch adds: the frozen columns stick to whichever box scrolls, so moving the scroll from the table to the wrapper is checked with frozen columns and without; `R/chf_lt.R` and `man/chf_lt.Rd` change only if a rule moves into `lt_css()` or the documentation gains a limit; the Bootstrap 5 page the tests render (`tests/testthat/helper-render.R`) does not carry pkgdown's `main table` rule, so the helper or the test adds it. `NEWS.md` opens with the 0.4.4 release, so the bullet goes under a new development heading. Done when a browser test on a page carrying pkgdown's rule shows the whole filter box of a column after another filter leaves no row, at a wide and a narrow width, with and without frozen columns, and the frozen columns stay put when the box scrolls sideways; and chef's own Get started article, whose one live `chf_lt()` table freezes the default three columns, shows the same for frozen columns in a local `pkgdown::build_article()` run after installing the branch, since pkgdown renders an article against the installed package and the PR's pkgdown job publishes no page to open (the case with none is the browser test's alone). No gate: which of the two remedies is mechanism, decided by the move's plan. Members: #116.

| issue | title |
|---|---|
| #116 | chf_lt(): on a pkgdown page the filter box is cut off when few rows are left |

## Batch 21: HTML cells in the filter and the CSV

**Why here:** the same filter popover and test file as batch 20, and one browser check of a `chf_lt()` page for both

**Touches:** `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`, `DESCRIPTION`; `inst/chf_lt/chf_lt.js` only if chef reads the cells' text itself

#115: a column shown with `lt::lt_html()`, which `chf_lt()` documents, reads well, but its filter's checklist lists each cell's HTML source (`<a href='https://example.com'>b</a>`, not `b`), an expression filter matches a word that appears only in a tag, and the downloaded CSV carries the tags. All three are lt's own behaviour. lt's development version (1.0.3, its NEWS headed 1.1, not on CRAN) already writes raw-HTML cells to its CSV and RTF exports as text, through an lt pull request merged on 2026-12-24 after an lt issue reported the tags in exports; that change is to lt's export script, which the download button calls, and not to its filters, so the move's plan re-tests the checklist and the expression filter against lt's development version before deciding. `DESCRIPTION` changes only to raise the floor to the first lt release on CRAN that carries the export fix, once it is there. Gate: (a) chef leaves the filters to lt: `chf_lt()`'s documentation lists the filters' reading of the source as a limit, and the finding is kept as an `upstream-draft` issue in the conventions repo, as there is no fork of lt. Readers then still see the tags in the checklist, and a word in a tag still matches, until lt changes, so a report still gives up a column's links or code font where readers filter it; the CSV reads as text from lt's next release. Or (b) chef's own script makes the checklist and the expression filter read the cells' text now: readers see the words at once, but the script reaches into how lt builds its filters, which an lt update can break, and the CSV still waits on lt's next release. Either can be changed later: (a) can become (b) at no cost, and (b) is removed once lt does it. Posting a report to lt is the owner's word either way. Done when the issue's reprex, read in a browser against the lt the PR requires, shows what the checklist, an expression filter and the CSV hold for the HTML column, and the result matches the choice: under (a) the documentation names each part lt still reads from the source, and an `upstream-draft` issue in the conventions repo holds the reprex; under (b) the checklist and an expression filter read `a` and `b`, not the tags. Members: #115.

| issue | title |
|---|---|
| #115 | chf_lt(): a column shown as HTML puts its tags in the filter and the CSV |


## Measured while planning (2026-12-27)

lt 1.0 (CRAN), lt 1.0.3 (its GitHub `main`, commit `b9a4ed9`), pkgdown 2.2.0, headless Chrome. A 12-row table, `id` filtered to no row, then another column's checklist opened (293 px tall).

**The box is cut on every page, not only pkgdown's.** Height of the wrapper on show against its content, and how many of 25 points over the box a pointer reaches, for a middle column at 700 px, `cols_freeze_left = 3`:

| page | wrapper shows | content | points reached |
|---|---|---|---|
| pkgdown's `main table` rule | 146 px | 146 px (the table clips) | 5 of 25 |
| no such rule | 131 px | 357 px | 5 of 25 |
| the rule, with the table un-scrolled and the wrapper given room | 358 px | 358 px | 25 of 25 |

Un-scrolling the table alone (`display: table; overflow: visible`) leaves the wrapper showing 131 px of 357: `.lt-wrap` is `overflow-x: auto`, so `overflow-y` computes to `auto`.

**The prototype.** The stylesheet rule, plus a `MutationObserver` on `hidden` inside the wrapper that sets the wrapper's `min-height` to the open box's bottom and shifts the box into the wrapper's width. All 25 points reached for the middle column and for the last column with its funnel in view, at 700 and 375 px, with 3 and 0 frozen columns; the frozen columns kept their offsets with the wrapper scrolled 120 and 335 px; the wrapper went back to 131 px once the box closed; no script error. A bug to avoid: the prototype cleared only `margin-left` before measuring, so a `margin-right` left from the last opening put a box out of view. Clear both.

**A frozen column's own box is partly covered** with 3 frozen columns: 21 of 25 points at 700 px, before and after the prototype, and 25 of 25 with none frozen. The top strip lies under the neighbouring frozen header cells, each a stacking context at `z-index: 3`, so the box's own `z-index: 4` does not help.

**HTML cells.** The issue's reprex, `what` holding `<code>a</code>` and `<a href='https://example.com'>b</a>`:

| read | lt 1.0 | lt 1.0.3 |
|---|---|---|
| checklist | the tags | the tags |
| typed `href`, a word only in a tag | 6 of 12 rows | 6 of 12 rows |
| typed `x == 'b'` | 0 rows | 0 rows |
| CSV | the tags | `a`, `b` |

**lt can already name a checklist's choices.** A filter given as `list(type = "checklist", choices = <values, named by their labels>, box = FALSE)` lists `a` and `b` and filters by them in both versions, piped through `lt::lt_interactive()` with chef's `search`, `pager` and `download` repeated and `"auto"` for the other columns; the pager and the CSV button stayed. lt's book names `choices`; its R help page does not. With `box = FALSE` there is no typed filter to match a tag.

**From the plan's review (probed 2026-12-27).** With a box open over no rows (every choice unticked), a press on a link just below the table closed the box, the wrapper gave its height back while the button was down, the link moved from 473 to 238 px, and the click missed it. Raising the frozen header cell with `:has()` took a frozen column's box from 21 to 25 of 25 points at 700 px. Unticking every choice from inside an open box kept it whole (358 of 358 px) when the height was set whether or not the box fitted. Measuring inside the box's own `ResizeObserver` raised no error in this Chrome, but the spec allows one, so the plan defers it.

## Measured while building Phase 1 (2026-12-28)

lt 1.0, pkgdown 2.2.0, headless Chrome through chromote.

- **The new tests fail on `main`'s script and stylesheet and pass on the branch.** On pkgdown's rule the middle, last and frozen columns' boxes reach 15, 12 and 6 of 25 points at 700 px (`main`), 25 on the branch. Each part taken out alone fails a test: the table rule (12 failures across the tests), the rule raising a frozen header cell (frozen column, 2), the script's height (24), the press wait (the link test: the click misses), the resize path (the growing box), and the sideways shift (the wide-box test: 20 of 25).
- **The sideways shift matters only for a box wider than about half the wrapper.** At chef's type size a range or short checklist box is 154 to 197 px on a 345 px wrapper at 375 px; lt turns a box to its cell's right edge only when it would pass the wrapper's right, so such a box never starts past the left edge. A checklist of ~37-character labels (which do not wrap) is about 250 px, and then does.
- **A typed condition hides the checklist** (lt sets the widget `hidden` when the typed text is not a checklist expression): the box shrinks, 101 to 65 px. It grows when the condition is cleared.
- **The Get started article, built by pkgdown against the installed branch:** every column's box 25 of 25 at 700 and 375 px over no rows; `main` 8 to 22 for seven or eight of ten columns. The wrapper scrolls sideways (134 px at 700, 300 at 375) with the table's own scroll 0, frozen columns in place, box open or closed. The table's layout is the same as on `main` (wrapper 2719 px, same column widths).
- **Limits checked:** lt's own page with no chef script, 8 to 15 of 25; a filtered detail table nested in a row (`detail = lt::js(...)` returning a spec with `interactive`), 20 of 25.

## Errors that cost a retry

- **Chrome's debugging port not open after 10 s** in one unchanged test of a full `test-chf_lt.R` run, with the load average at 22: it passed alone. A transient start-up failure under load, not the code.
- **A pkgdown build wrote the site into the source tree.** `SITE=... ` written after `Rscript -e '...'` is an argument, not the environment, so `destination = Sys.getenv("SITE")` was `""`. Put the variable before the command and refuse an empty one (`stopifnot(nzchar(...))`). The stray files are untracked and were never staged.
- **A probe on a pkgdown page measured mid-scroll.** Bootstrap 5 sets `scroll-behavior: smooth` on the page, so `scrollIntoView()` and `scrollBy()` animate and a measurement straight after reads the old position; set `document.documentElement.style.scrollBehavior = 'auto'` in a probe. At 375 px the article also has a sideways page scrollbar, so the visible height is `document.documentElement.clientHeight`, not `innerHeight` (`hit_js` uses it).

