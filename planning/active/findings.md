# Findings — Backlog move 6: how paged.js lays a table out across a page (#70)

## Issue context

**If we do it:** chef's paged.js handler is checked against the two page-layout faults still open: a row that prints taller beside its page-mates than alone, and a table after a page-opening heading that prints its caption and first rows twice. Each is fixed in chef or, if the fault is pagedown's, reported upstream from our fork. **If we never do:** a row a few lines short of a page can still hang `chrome_print()` with no warning, and a table straight after a chapter's heading can print twice, after a blank page.

Backlog move 6 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR into `scaffold`.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 6, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` folds it into another move.

## Batch 7: How paged.js lays a table out across a page (#66, #38)

**Why together:** both are faults in how paged.js places a `chf_kable()` table on a page, seen only in a print, and both need the same instrument: a probe that prints a book through chef's handler and reads each row's page and height back from the laid-out pages (`research/table-engine/probe_browser_fit.R` and `probe_caption_low.R` already do half of it), plus print tests through the tests' render helper. #66 is a bound the handler must learn; #38 may not be chef's at all.

**Touches:** `inst/chf_kable/chf_kable.js`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`, `research/table-engine/`, `research/table-engine.md`

**Decide at the gate:**
- #66: which bound the handler measures a row against. Measuring inside the whole table caught the hang and marked rows that print whole (row 119 of the plain test table), so it was declined at move 3. Candidates: the rows that can share the row's page, laid out together; or each column's widest unbroken run among the following rows only.
- #38: whether it needs chef's stylesheet or happens with a plain `knitr::kable()` table too. If the latter, it is pagedown's: fix it on our pagedown fork and draft the upstream report there, as #34's was (one draft is already open in the fork, about a first row that misses its page).

| issue | title |
|---|---|
| #66 | chf_kable(): a row that prints taller beside a later row's long word than alone can still hang the paged PDF |
| #38 | chf_kable(): a table right after a heading that opens a page prints its caption or first rows twice |

## What the probe showed (2026-11-24, 17:10 to 17:20 UTC)

`research/table-engine/probe_page_layout.R`, on the handler as it was at 464956b. pagedown 0.24
(its `inst/resources/js` and `css` are the same in 0.25, by `git diff v0.24 main` on our fork),
paged.js 0.1.43, headless Chrome on macOS.

### #66 is a loop in paged.js, not a hang in Chrome

`late_400_word` and `late_600_word` laid out 465 and 447 pages in 32 s and never finished (the
committed run; an earlier one, with a longer cap, made 476 to 557).
Read from the log of breaks:

1. Page 3 holds rows 1 to 5. Row 5 does not fit below rows 1 to 4, so the break is at row 5.
2. Page 4 resumes the table with row 5, alone: 691.6 px (656.5 at `n = 400`), and it fits.
3. Row 6 is appended, with its 50-letter word. Row 5 now reads 829.2 px, the whole page area: it no
   longer fits below the repeated header. Kept whole, it leaves the page, and the first node past
   the page's end is the `tbody`.
4. paged.js makes the break at the source `tbody`, offset 0: the start of the table's body, row 1.
   This token is not the one the page began at (row 5), so paged.js's own stop does not fire.
5. Page 5 lays out rows 1 to 5 again, and breaks at row 5. Back to step 2.

Without the word (`late_400`, `late_600`) row 5 grows by 11.7 px beside row 6, one line, and prints.
paged.js calls its `onOverflow` handlers at step 3 with the range starting at the `tbody`, so the
remedy can act there. On a table's first row (`late1_400_word`) the break at step 4 equals the one
the page began at, and paged.js ends the layout: the PDF stops at that table.

### #38 is paged.js's, and has two parts

| case | captions | ids twice | table pages |
|---|---|---|---|
| `h2_chef`, `h2_chef_nojs`, `h2_chef_nocap` | 2 (pages 3 and 5) | 3 | a blank page between |
| `h2_plain_styled` (no chef, inline style on the table) | 2 (pages 3 and 5) | 3 | a blank page between |
| `h2_plain`, `h2_plain_whole` (no inline style) | 1 | 0 | consecutive |
| `h2_chef_noavoid` (headings' `break-after: avoid` off) | 1 | 0 | consecutive |

- **paged.js 0.1.43 sets aside every element with an inline style.** `UndisplayedFilter.filter()`
  marks each `[style]` element `data-undisplayed` unless its inline style names a `display` other
  than `none` (`removable()`). kableExtra writes a style on the table tag.
- **The heading's rule then skips the table.** `processBreaks()` gives a `break-after: avoid`
  element's rule to the next element not set aside (`displayedElementAfter()`). In the chef book
  the paragraph after the table carries `data-previous-break-after="avoid"`; in the plain book the
  table does. Read back by the probe's `marks`.
- **A paragraph kept with "the element before it" restarts the table.** When that paragraph is the
  first node past a page's end, `findOverflow()` starts the overflow at the node before it, the
  table. On page 4 that is the table resumed from page 3, and the break token is the source table,
  offset 0: page 4 is emptied and page 5 starts the table again from its caption.
- Upstream `main` of paged.js changed `removable()` on 2026-01-12 (commit 40cc1c8) to set aside
  only an inline `display: none`. No release holds it (the newest tag, v0.4.3, is from 2023-07-06),
  and pagedown bundles 0.1.43.

The chapter-heading shape (`h1_*`) is both faults at once. Row 1 fits below the heading, caption
and header alone (679.9 px) and not beside row 2 (703.2 px): #66's fault on a table that starts
its page. It leaves with its `tbody`, the part left behind holds no row, and pagedown hides it with
the caption. Then the paragraph after the table restarts the table as above.

`headings_open`, the test fixture where three headings open the page before the table, printed
**no caption** on the handler as it was: `moved()` declines when nothing prints before the headings
that would move with the table, the part of the table left on their page holds no row, and
pagedown hides it. The test asserted only that the text after the table printed.

### What each state gets now

| the overflow paged.js finds | before | now |
|---|---|---|
| takes every body row of the table on the page, nothing at all standing before the table there (as on every resumed page); the first row fits with the others hidden | loop (resumed table) or the PDF ends (table starts its page) | the overflow starts after the first row (`kept()`) |
| takes every body row; the first row fits no part of this page; something prints before the table and its headings | table and headings move (#34) | the same |
| the same, but the headings open the page | nothing moves; caption lost | the table moves alone (`moved()`) |
| the same, but the table opens the page | nothing moves | the same; a row that fits no page is marked before layout (#48) |
| starts at the paragraph after a table that follows a heading | the table starts again | paged.js breaks at the paragraph: the heading's rule is taken off it (`unskipped()`; first `shown()`, replaced in round 1) |

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The plan said paged.js's character budget is the running average of the last four pages. | It is 1,500 on every page: the chunker passes the average as a bare number and `Layout` reads `.maxChars` of it (Plan review F2). |
| The plan said the fork's draft report for #34 was unposted. | It was posted upstream on 2026-11-19; the fork issue's own comment says so. Read the comments, not only the body's first line. |
| The first chapter-heading test asserted the heading prints on the page before the table. | At 1,600 characters row 1 fits below the heading alone; the case is #66's fault at the top of a page, and the test now checks row 1 shares the heading's page and row 2 starts the next. |
| `rows_split()` on the 9-column table: it reads columns that table does not hold. | Dropped from the #66 tests; each id once and the row's end marker on the row's page cover it. |

## Each new step, disabled in turn (2026-11-24, 17:27 to 17:33 UTC)

Run in a copy of the repo (`git worktree`), one step of `chf_kable.js` disabled at a time, the five
new print tests under each. A cell says what the test did.

| test | no `kept()` | no `shown()` | no table-alone in `moved()` | as committed |
|---|---|---|---|---|
| a row that fits its page alone, and not beside a later row's long word, keeps the page | **error**: the print timed out at 120 s | pass | pass | pass |
| a first row that fits its page only without the row after it keeps the page | **fail**: the PDF ends at the table, 19 ids and the closing sentence missing | pass | pass | pass |
| a table whose headings open the page moves alone, and keeps its caption | pass | pass | **fail**: no caption | pass |
| a table right after its chapter's heading prints once, with its caption | **fail**: row 1 on the page after the heading's | pass | pass | pass |
| a table after a heading, whose next paragraph starts a page, prints once | pass | **fail**: 2 captions, 3 ids twice, a page between | pass | pass |

The chapter-heading test first passed under every column: at 1,600 characters row 1 has 24 px left
below it, more than the 23 px it gains beside row 2, so nothing was at stake. At 1,630 (13 px left)
it needs `kept()`, and the test now fails "fixture did not reach the case" at 20 px or more.

## After the change (2026-11-24, 17:37 to 17:40 UTC)

`results_page_layout.csv`, the same 22 cases on the handler as committed. Every chef case lays out
and prints once: one caption on the table's first page, no id missing or twice, one blank page (the
verso before the chapter). The two that looped finish in 5 pages with 3 breaks. `h2_chef_nojs`,
`h1_chef_nojs` and `h2_plain_styled` still print the fault, as they should: it is paged.js's.
Every page logs a character budget of 1,500.

## The chef-free reprex (2026-11-24, 17:41 to 17:45 UTC)

A single `pagedown::html_paged` document: a heading, a 60-row `knitr::kable()` table with
`style="width: 100%;"` on its tag, then a 7 in figure. `chrome_print()` did not finish in 40 s or in
90 s; with the style removed it prints in 6 pages; with a 3 in figure or 45 rows it prints. Filed as
the `upstream-draft` stub `NewGraphEnvironment/pagedown#2`. Upstream's own tracker already holds our
report for #34, posted 2026-11-19 with no reply, so this one waits behind it.

## Code-check round 1 (2026-11-24, 17:51 to 18:21 UTC), and what replaced `shown()`

`review-round1.md`. Two bugs and three fragile items, all but one from the first remedy for #38.

| finding | verdict | what was done |
|---|---|---|
| With the table tag given a `display`, paged.js writes the heading's rule on the table; where the table tag is first past a page's end the overflow starts at the heading, `tableAt()` finds no table, and `kept()` and `moved()` return nothing. A table a report keeps whole, after a heading, ended the PDF. | Real. Read in `findOverflow()`: an element past the end with `data-previous-break-after="avoid"` starts the overflow at the node before it. | `shown()` removed. `unskipped()`, in `afterParsed`, takes the misplaced rule off the element after the table instead, and the table stays set aside, so an overflow that starts at a table, or at a heading before one, starts where it did at 464956b; the one at the paragraph after the table now starts at the paragraph, which is the point. |
| The same route at chef's defaults: a heading with less room below it than the caption needs kept the chapter's page number in the table of contents, and a nested outer heading stayed behind. | Real, and reproduced: with the first remedy put back, the new test reads 0 pages between the two contents numbers where 1 is right. | The same change, and a print test at a 635 px spacer (61 px below the marker; the state holds from 45 to 76). |
| `display: table` inline overrode a report's `display: none` on the table tag. | Real; gone with `shown()`. | Nothing sets a `display` now. |
| Four statements the code no longer supported (two comments on what paged.js marks, the first-row test's comment, the plan's order of the two steps). | Real. | The two comments are true again with the table set aside; the test comment and the plan line are corrected. |
| "476 to 557 pages in 30 to 40 s" is an earlier run than the committed CSV; the plan still proved #66 by "row 5 marked". | Real. | Both files now quote the committed run (465 and 447 pages in 32 s); the plan's proof line is corrected. |

Each step disabled in turn, 18:29 to 18:40 UTC, in a copy of the repo, six tests under each:

| test | first remedy put back | no `unskipped()` | no table-alone in `moved()` | no `kept()` | as it stands |
|---|---|---|---|---|---|
| a row that fits its page alone, and not beside a later row's long word, keeps the page | pass | pass | pass | **error**: timeout at 120 s | pass |
| a first row that fits its page only without the row after it keeps the page | pass | pass | pass | **fail**: the PDF ends at the table | pass |
| a table whose headings open the page moves alone, and keeps its caption | pass | pass | **fail**: no caption | pass | pass |
| a table right after its chapter's heading prints once, with its caption | pass | pass | pass | **fail**: row 1 on the page after the heading's | pass |
| a table after a heading, whose next paragraph starts a page, prints once | pass | **fail**: 2 captions, 3 ids twice | pass | pass | pass |
| a heading with no room for the caption below it moves with the table, and the contents name its page | **fail**: the contents give the heading the chapter's page | pass | pass | pass | pass |

`results_page_layout.csv` was run again on the handler as it stands (18:40 to 18:47 UTC): all 22
cases lay out, and every chef case prints one caption, each id once, on consecutive pages.

## Code-check round 2 (2026-11-24, 18:49 to 19:12 UTC)

`review-round2.md`. One bug and three fragile items. Round 1's fix (`unskipped()`) held against the
paged.js source and in prints; two parts of it were held by no test.

| finding | verdict | what was done |
|---|---|---|
| `kept()` cut a table a report keeps whole (`table { break-inside: avoid; }`) after its first row: off the page as one box, its first row "does not fit beside the others and fits with them hidden" for a reason that is not its height. | Real: a proxy for the property. | A third measure: at the height the row has beside the others, it would not fit where it stands with them hidden. A print test under both `table` and `tbody` rules. A check that the overflow does not start at the table tag was also written, and dropped: with the third measure in place no fixture needed it. |
| The climb in `after()` and the exception loop in `unskipped()` were held by no test. | Real. | Two print tests: a table that closes its section before the next section's heading, and a table with a `break-after: avoid` of its own before a tall block. The render helper gains `after`. |
| `unskipped()` takes off only `avoid`; a forced break skips the table the same way. | Real, and not new: the table was set aside before this work. | Not corrected. The header comment says `avoid` only; the research file and the fork stub record the forced-break case. |
| Statements the code no longer supported (the header on when a table moves, "every overflow starts where it did", three ticked plan lines). | Real. | Corrected in place. |

Each guard disabled, 19:16 to 19:20 UTC, in a copy of the repo:

| disabled | test that goes red |
|---|---|
| the climb in `after()` (next sibling only) | a table that closes its section, before the next section's heading, prints once: 2 captions, 3 ids twice |
| the exception loop in `unskipped()` | a break-after: avoid of the table's own still keeps the table with what follows it: the table stays on the page before the block's |
| the third measure in `kept()` | a table a report keeps whole moves whole, and is not cut after its first row: under each rule, ids on two pages and the caption on the first |
| the third measure and the table-tag check, with either one left in | none: each alone held the `table` fixture, which is why the tag check was dropped and the `tbody` fixture added |

`results_page_layout.csv` was run again on the handler as it stands after round 2 (19:20 to 19:24
UTC): all 22 cases lay out, and every chef case prints one caption, each id once, on consecutive
pages.

## Code-check round 3 (2026-11-24, 19:25 to 20:04 UTC)

`review-round3.md`, with its enumeration of 21 decisions and 31 sentences. Two bugs, both inside
round 2's fix, the third measure in `kept()`:

| finding | verdict | what was done |
|---|---|---|
| The `+ 0.5` in the third measure refused a row that overshoots its page by half a pixel or less, and #66's loop came back (a foot margin of 27.26 mm, row 6's word 14 letters). | Real, reproduced on the handler at 464956b: 27.26 and 27.5 mm time out at 120 s, 27.0 prints. | The third measure is gone. |
| A table a report keeps whole was still cut after row 1 where the room left falls between row 1's height alone and beside the others (399.38 and 422.75 px; a 215 px spacer). | Real: round 2's bug narrowed, not closed. | `kept()` no longer runs where `moved()` can move the table. |
| "Keeps the page to itself, whole" was wider than the code: a table with no header row breaks the row in place. | Real. | The texts say so. |

The mechanism round 3 named: each step read **why** a node is where it is from **where** it is.
`kept()` now reads no reason. It runs only after `moved()` has declined, which leaves a table
resumed from an earlier page and a table that opens its page, the two places where paged.js's own
break restarts the table or ends the PDF; there it asks what would print (does the first row fit
with the rows after it hidden?). A table lower on its page moves whole first.

Round 3's fixtures, printed in a copy of the repo on both handlers (one run with the table below it, 20:09 to 20:26 UTC):

| fixture | handler at 464956b | handler as it stands |
|---|---|---|
| #66's shape, foot margin 27.0 mm | prints, 5 pages | prints, 5 pages |
| the same, 27.26 mm | timeout at 120 s | prints, 5 pages, each id once |
| the same, 27.5 mm | timeout at 120 s | prints, 5 pages, each id once |
| 6 rows, row 1 a 900-character comment, `table` kept whole, spacers 200, 215, 230 px | whole on the next page | the same |
| the same, `tbody` kept whole | whole on the next page | the same |
| #66's shape with no header row (`col.names = NULL`) | prints, 6 pages, each id once | the same |
| 20 rows right after the intro, `tbody` kept whole | 5 pages, no caption, ids missing: the PDF ends at the table | 8 pages, caption and each id once; rows 1, 2 and 3 each alone on a page, then rows 4 to 20 (round 4) |

Each step disabled in turn on the handler as it stands, in the same run, nine tests under each:

| disabled | tests that go red |
|---|---|
| `kept()` put before `moved()` | a table a report keeps whole moves whole (ids on two pages, under both rules); a table right after its chapter's heading (the table does not move) |
| `kept()` | a row that fits its page alone keeps the page (timeout at 120 s); a first row that fits its page only without the row after it (the PDF ends at the table) |
| `unskipped()` | a table after a heading, whose next paragraph starts a page; a table that closes its section (2 captions, 3 ids twice in each) |
| the table-alone branch of `moved()` | a table whose headings open the page (no caption); a table right after its chapter's heading |
| the climb in `after()` | a table that closes its section |
| the exception loop in `unskipped()` | a break-after: avoid of the table's own |
| nothing | none: 41 expectations pass |

The first remedy for #38 put back (round 1's run, on that handler) is what turns "a heading with no
room for the caption below it" red; nothing in the handler as it stands can be disabled to do so.

`results_page_layout.csv` was run again on the handler as it stands (20:27 to 20:29 UTC): all 22
cases lay out, and every chef case prints one caption and each id once, on consecutive pages. In
the three `h1_chef` cases with the handler the chapter's heading now stands alone on its page and
the table starts the next (the probe counts that page as blank: 2 in that column), where rounds 1
and 2 kept row 1 below the heading: the price of not reading a reason from the row's box.

## Code-check round 4 (2026-11-24, 20:39 to 20:56 UTC)

`review-round4.md`. It re-derived the 19 rows of `review-enumeration.md`: 17 held, row 8 (the one
that carried round 3's fix) did not, and row 14's verdict was incomplete.

| finding | verdict | what was done |
|---|---|---|
| `kept()` was licensed by `moved()` returning nothing, and `moved()`'s last return is `contentBefore()`'s scan for text: behind a box that holds no text, a table a report keeps whole was cut after row 1, where paged.js's own break moves it whole. | Real, reproduced by the new test with the condition removed: ids on pages 4 and 5 where 5 is right. | `kept()` has a condition of its own, read from the page's nodes: nothing at all stands before the table on its page. A print test. |
| Under `tbody { break-inside: avoid; }` on a table longer than a page, `kept()` acts on every page: 20 rows print rows 1, 2 and 3 each alone, 120 rows print on 123 pages. Before this branch the PDF ended at the table with rows lost. | Real, and better than before, and not good. | Not changed. Recorded as a limit in the handler's comment, the research file and the enumeration. Keeping as many rows as fit, not one, would fill those pages; it is a new behaviour, left for a report that needs it. |
| Sentences: the enumeration's account of which text says what; "the break the page began at" folds two pages into one; "rounds 1 to 3" for "rounds 2 and 3". | Real. | Corrected in place. |

The condition disabled, at about 21:00 UTC, in a copy of the repo:

| disabled | what happened |
|---|---|
| the whole condition | a table a report keeps whole moves whole behind a box that holds no text: **fails**, ids on two pages, the caption on the first |
| its `data-split-from` half (first written as "resumed, or opens its page") | nothing fails: the #66 tests, the chapter-heading and headings-open tests pass, since a resumed table is always the first thing on its page. That half was dropped. |

`results_page_layout.csv` was run again on the handler as it stands after round 4 (21:02 to 21:04
UTC): all 22 cases lay out, and every chef case prints one caption and each id once. The three
`h1_chef` cases with the handler leave the chapter's heading alone on its page, as after round 3.
