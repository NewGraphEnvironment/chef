# Code-check round 3 for #70 (branch diff `464956b...626feec`)

Reviewer run 2026-11-24, 19:25 to 20:04 UTC. Everything marked "measured" below was run in a
detached worktree of `626feec` under `/tmp` (removed afterwards), one print at a time, on pagedown
0.24 with paged.js 0.1.43, headless Chrome on macOS. Where `chf_kable.js` was changed to log what
`kept()` reads, or to try a change, it was changed in that copy and restored from a saved copy of
the committed file before the next run (`cmp` against this checkout's file before the full test
run). Nothing in this checkout was edited but this file.

## Checklist read

- `code-check.md` (38 headings): the prose of all 14 headings under `## Mechanisms`, table rows
  skipped. 24 not read past the index line.
- `code-check-r.md` (132 headings): in full, "One very long table cell hangs paged.js, and it
  presents as a Chrome timeout", "chromote waits on a private event loop, and a throw inside a
  paged.js hook hangs `chrome_print()`", "`pagedown::chrome_print()` in a test leaves Chrome's
  scratch directories in `$TMPDIR`", "testthat counts an uncaught error under `error`, not
  `failed`", "Numeric routines that err at their edge, and `round()`". 127 not read past the
  index line.
- `code-check-shell.md` (75 headings): none past the index; the diff holds no shell, git or `gh`
  code. 75 not read.
- `code-check-spatial.md` (98 headings): none past the index; the diff holds no spatial code. 98
  not read.

The index itself (1,059 lines) was read in full.

## The mechanism

Every finding of rounds 1 and 2 in the code, and both bugs below, have one shape: **a handler
step infers why paged.js or Chrome put a node where it is from where the node is.** The step
cannot ask Chrome "why did this row leave the column" or paged.js "who gave this element this
rule", so it reads a position, a height or an attribute and takes it for the cause. Each fix so
far added one more reading for the case in front of it (`unskipped()`'s exception loop, the
third measure in `kept()`), and each added reading is again a position standing in for a cause.
The third measure compares two numbers taken from two different layouts (the row's top with the
other rows hidden, its height with them shown) against a rectangle paged.js took earlier, with a
half-pixel allowance: it agrees with Chrome's own decision except inside that allowance (finding
1) and except where a second cause is present at the same time (finding 2). The enumeration
below lists every such decision in the six functions.

## Findings

- **[severity: bug]** `inst/chf_kable/chf_kable.js:95` (`kept()`, the third measure,
  `alone.top + beside.height <= bounds.bottom + 0.5`) — #66's loop is back wherever the row,
  beside the rows after it, overshoots its page by half a pixel or less. Chrome moves a row kept
  whole to the next column when it overshoots at all (0.23 px in the print below); the
  measure calls the row "would fit" up to 0.5 px past the page's end, `kept()` returns nothing,
  `moved()` returns nothing for a resumed table, and paged.js breaks at the `tbody` again.
  Measured in the tests' book with #66's own fixture shape (the 9-column table's first 20 rows at
  9 px, row 5 the longest comment twice and 600 more characters of it, row 6's stream name a
  14-letter word, `Abcdefghijabcd`) and one line added to the report's stylesheet,
  `@page { margin: 30mm 30mm 27.26mm 30mm; }`:
  - bottom margin 27.26 mm, the committed handler: `chrome_print()` timed out at 120 s (19:50 to
    19:52 UTC; the same on the logging copy at 19:46);
  - bottom margin 27.5 mm: 5 pages, each id once. `kept()` logged row 5 at 691.56 px with row 6
    hidden and 796.75 px beside it, 104.05 px left below it alone: it overshoots by 1.14 px, and
    the measure holds;
  - bottom margin 27.0 mm: 5 pages, each id once; the row fits beside row 6 (0.75 px to spare)
    and never leaves the page;
  - at 27.26 mm, by the same numbers (0.24 mm is 0.91 px), the row overshoots by 0.23 px;
  - bottom margin 27.26 mm with only the allowance changed in the copy, `+ 0.5` to `+ 0.02`: 5
    pages, each id once, in 12 s. Tried to show which term decides, not as a prescription: the
    five tests that drive the row step and `moved()` pass on that change (8, 4, 6, 4 and 6
    expectations, 20:02 to 20:03 UTC); the rest of the suite was not run on it.

  How often: heights sit on a lattice of lines (11.69 px a line here), so a half-pixel band is
  about 4% of the positions a lattice can take against the page's end, and which position a
  report gets is fixed by its page size, margins, header height and cell padding. On the tests'
  page the lattice sits clear of the band: 94.59 px are left below row 5 alone, 8 lines and
  1.09 px, so a row there either fits beside the next (8 lines more) or overshoots by 10.6 px (9
  lines more, the 14-letter word, measured). The suite's and the probe's resumed-table fixtures
  all print on that one page, so none can reach the band; the overshoot of 0.23 px above was
  made by moving the page's foot, and is arithmetic from the two logged prints either side of
  it, not a logged value. A report on A4, or with other margins, draws another position. When
  it lands in the band the print times out with no warning from chef, which is the fault #66
  was filed for, and `?chf_kable` and the vignette now say the row keeps its page.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** `inst/chf_kable/chf_kable.js:95` (the same line), with the statements at
  `inst/chf_kable/chf_kable.js:67-70`, `research/table-engine.md:600-603` and
  `tests/testthat/test-chf_kable.R:1885-1889` — round 2's bug is narrowed, not closed: a table a
  report keeps whole is still cut after its first row when the room left for it falls between
  the first row's height alone and its height beside the other rows. There the row "would not
  fit where it stands at the height it has beside them", so all three measures hold, though the
  table left the page as one box. Measured in the tests' book with the 13-column table's first 6
  rows, comments cut to 200 characters, row 1's comment 900 characters of the longest and
  `tallrowend`, a spacer `div` and `Spacermarker.` before the table. Row 1 reads 399.38 px with
  the others hidden and 422.75 px beside them (two lines more):

  | stylesheet rule | spacer | handler | printed |
  |---|---|---|---|
  | `table { break-inside: avoid; }` | 215 px | as committed | caption, header and row 1 on the spacer's page, rows 2 to 6 on the next |
  | `tbody { break-inside: avoid; }` | 215 px | as committed | the same |
  | `table { break-inside: avoid; }` | 215 px | `464956b`'s, put in the copy | nothing of the table on the spacer's page; caption and rows 1 to 6 on the next |
  | `table { break-inside: avoid; }` | 200 px, 230 px | as committed | caption and rows 1 to 6 on the page after the spacer's |

  By the logged positions the window is a spacer of 204 to 226 px: as wide as what the row gains
  beside the others, 23 px here. Nothing is lost or printed twice; the report's rule is ignored
  in that window, as round 2 found it ignored everywhere, and the three texts above say such a
  table "moves whole". The test added for round 2 cannot reach the window: in its fixture
  (comments of 200 characters) row 1 reads 60.44 px both alone and beside the others (logged on
  both rules), so the window is empty there, and the test's own guard only asks for room above
  the estimate of row 1 alone.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** Statements wider than the code, each checked against a print:
  - `R/chf_kable.R:131-133` (and `man/chf_kable.Rd:178-180`, the same words), `vignettes/chef.Rmd:170-171`,
    `inst/chf_kable/chf_kable.js:7-9`, `inst/chf_kable/chf_kable.css:5-6`: a row that fits its
    page only without the rows after it "keeps the page to itself, whole". Not in a table with no
    header row, resumed from an earlier page. Measured with #66's fixture (`late_tab(400)`) and
    `col.names = NULL`: nothing stands above row 5 on its page, so Chrome has no place to move it
    to and cuts it where it stands (826 px in the page's column, 165 px in the next); the overflow
    paged.js finds starts in a text node inside the row, `kept()` returns at its "a row stays"
    check, and the row prints across pages 4 and 5 (`tallrowend` on page 5). 6 pages, each id
    once, no timeout. Read, not run, at `464956b`: neither step acts there before or after this
    branch. And not in the two states of the findings above.
  - `inst/chf_kable/chf_kable.js:66-67` and `research/table-engine.md:598-600`: the third measure
    is "at the height it has beside them". What the line reads is the box around the row's
    pieces, which stops at the column's height: in #66's two fixtures row 5 is 2,164 and 2,293 px
    tall beside row 6 (measured with the page's column made tall enough to hold it), Chrome cuts
    it over three columns, and `beside.height` reads 829.22, the page's own height. The measure
    then reduces to "the row's top, alone, is more than half a pixel below the page's top", and
    it holds because the repeated header stands above the row (43 px). No fault found from this
    (see the enumeration); the sentence describes a reading the code does not make in the very
    state the step was written for.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

### Decisions in the handler

"Measured" is a print in the copy with `kept()` logging what it read; "read" is from
`chf_kable.js` and `paged.js` only.

| # | where | the property the step wants | what stands in for it | verdict |
|---|---|---|---|---|
| 1 | `tableAt()` 46-52 | this overflow is this table's: it starts in the table or at its tag | the node at the range's start has a `table.chf-kable` ancestor (or is one) inside the page | **agrees** in every state measured (the start was `TBODY` in #66's states and under `tbody { break-inside: avoid }`, `TABLE` under `table { break-inside: avoid }`, `TR` and a text node where a row stays). **Differs, read:** where a report puts `break-before: avoid` on the table tag, paged.js starts the overflow at the node before the table and no table is found (round 1's route, by a report's own rule; unchanged by this branch). |
| 2 | `tableAt()` 50 | the table is the one that holds the rows | the nearest `table.chf-kable` | **differs, read, lines not changed here:** a caption in several pieces makes caption-only `table.chf-kable` tags before the real one (`piecesBefore()`); an overflow starting at one is that tag's, with no rows. `kept()` then returns at `trs.length < 2`; `moved()` moves from the piece, which is where paged.js started anyway. No fault. |
| 3 | `kept()` 73 | `bounds` is the page's column, as paged.js measured it | `bounds` is truthy | **agrees, read:** `findBreakToken()` is called from `renderTo()` (four places, 1273, 1293, 1329, 1351) with `Layout.bounds`, the rectangle of `.pagedjs_page_content` taken when the page's layout began (1223), and from `checkOverflowAfterResize()` (2123) with the page's start token in the `bounds` slot: `false` on the first page, a `BreakToken` on the others. With a token `hasOverflow()` compares against `NaN`, finds no overflow, and `kept()` returns at `!overflow` before it reads `bounds`; with `false` it returns at `!bounds`. |
| 4 | `kept()` 77 | later rows exist that could have crowded the first | two or more body rows on the page | **agrees.** |
| 5 | `kept()` 77, `moved()` 108 | no row, whole or begun, stays on the page | no row's start lies before the range's start (`comparePoint(tr, 0) < 0`) | **agrees, measured:** `[-1, 0]` where the overflow starts in row 5's text, `[-1,-1,-1,-1,0,0]` where it starts at row 5's tag, all `0` where it starts at the `tbody` or the table. |
| 6 | `kept()` 79-81 | the first row is off the page | its box does not lie in the page's column (left of `bounds.right`, right edge within it, some height) | **agrees, measured:** false for a row moved whole to the next column (left 950 against an end of 721) and for a row cut across columns (right edge past the end). |
| 7 | `kept()` 82-95, `fits(alone)` | the row fits its page without the rows after it | with every later body row of this table set to `display: none`, the row's box lies in the page's column | **agrees** in the states measured (656.5, 691.56, 609.75 and 399.38 px rows). The rows are hidden, not removed, and the `tfoot` and anything laid out after the table stay, as round 1 noted; none of that moved a verdict. |
| 8 | `kept()` 95, third measure | the row left the page because of its own height beside the others, and not because something around it is kept whole | `alone.top + beside.height > bounds.bottom + 0.5`: the row's top with the others hidden, plus the height of the box around its pieces with them shown, against the page's bottom as paged.js took it when the page began | **differs, measured, three ways.** (a) The row overshoots by 0.5 px or less: refused, and the print loops (finding 1). (b) Something around the row is kept whole and the row is also taller beside the others than the room left: accepted, and the kept-whole table is cut (finding 2). (c) `beside.height` is not the row's height when the row is taller than a column: it reads 829.22 for rows of 855 to 2,293 px. The verdict still **agrees** there, measured in six prints, because the row's top alone is 43 px below the page's top (the header pagedown repeats in its `layout` hook, which runs before the overflow check). Where nothing stands above the row Chrome does not move it at all (the header-less print above), so the reading at the page's very top is not reached. |
| 9 | `kept()` 95, the same line | the row would stand, beside the others, where it stands alone | `alone.top` | **differs, read; not reproduced.** If the header is taller beside the later rows than with them hidden, the row stands lower beside them than `alone.top` says, and a row pushed off by header and row together can be refused: a band as wide as the header's growth. Measured growth of the header: 0 px in every print that logged it (the 9-column table, row 6's word at 12 to 50 letters, and four longer labels on two columns). The long-text column that makes a row tall leaves the other columns at their narrowest already, so their header cells cannot wrap further. Left as a state the code does not allow for and no table tried reaches. |
| 10 | `kept()` 95, the same line | the two tops and the page's bottom are one coordinate space | all three are viewport coordinates, taken at two times: `bounds` when the page's layout began, the row now | **agrees, measured, in a print:** the page area's top now equals `bounds.top` and `scrollY` is 0 in every call that logged them (eight prints). **Differs, read, outside a print:** in a browser window, if the reader scrolls between the two times. paged.js only awaits inside a page's layout for an image that has not loaded (`waitForImages()`), so it needs such an image on the table's page. paged.js itself compares only left and right, which a vertical scroll does not move; this line is the first to compare tops. |
| 11 | `kept()` 96-98 | the rows after the first start the next page | the range restarts before `trs[1]`, the next body row in the table in document order | **agrees, measured:** the break lands on row 6 (or row 2), each id once, in every print where `kept()` acted. |
| 12 | `moved()` 106 | the table is resumed from an earlier page | `data-split-from` on the table tag | **agrees, read:** `rebuildAncestors()` (726) sets it on every ancestor of a page's start node and never on the start node itself. |
| 13 | `moved()` 118-123 | this element is kept with the table by its own `break-after: avoid` | the previous element sibling carries `data-break-after="avoid"` | **agrees** for a heading (the tests). **Differs, read, lines not changed here:** a caption piece before the table carries the rule on its `caption`, not on its tag, so the walk stops at the piece and the pieces stay behind when the table moves. |
| 14 | `moved()` 124-129, `contentBefore(up, start)` | what moves is the first content of its parent | no text and no image-like element precedes it inside the parent | **agrees** for a heading that opens its section (the tests). Same limits as row 16. |
| 15 | `moved()` 136-139 | the headings that would move with the table open the page (so moving them would start the next page where this one started), and the table itself does not | nothing prints before `start`, and something prints before the table | **agrees, measured by the branch's test** ("a table whose headings open the page moves alone") and read: the next page starts at the table, a token the page did not begin at, so the layout goes on. |
| 16 | `contentBefore()` 33-43 | something prints on the page before this element | a non-blank text node, or an `img`, `svg`, `canvas`, `video`, `iframe`, `object` or `embed`, precedes it | **differs, read, both ways; the function is unchanged, its second use at 137 is new.** A box that prints with no text (a rule, a sized empty `div` like the tests' own spacer, a bordered block, generated content) reads as nothing: the table then does not move, the old outcome. Text that does not print (inside `display: none`) reads as something: the table moves and leaves a page with nothing visible. Neither loses rows; at 137 either error picks the other of two outcomes the handler already has. |
| 17 | `after()` 489-494 | the element paged.js's `elementAfter()` returns | the next element sibling, or that of the nearest ancestor that has one | **agrees, read** against `nodeAfter()`, `elementAfter()` and `displayedElementAfter()` (626-696): paged.js steps over text and comments one node at a time and never descends; both stop at the fragment. |
| 18 | `unskipped()` 496 | paged.js set this table aside | `data-undisplayed` on the table | **agrees:** it is paged.js's own mark. |
| 19 | `unskipped()` 497-499 | the rule on `next` is one that skipped this table | `next` is the first element not set aside after the table and carries `data-previous-break-after="avoid"` | **agrees** in the shapes rounds 1 and 2 measured. Only `avoid` (accepted). |
| 20 | `unskipped()` 502-504 | no element asked for that rule on `next` itself | no element among `next`'s previous sibling and the last-element chain inside it carries `data-break-after="avoid"` | **agrees, read:** those are exactly the elements whose `elementAfter()` is `next`. The exotic shape round 2 recorded (a styled heading, then another styled element, then `next`) is accepted. |
| 21 | `afterParsed` 539 | paged.js has written its rules | chef's handler is registered after paged.js's own | **agrees, read** (round 2's check of `Hook.trigger()` stands; 358-379). |

### Sentences about what the handler does

| where | the sentence, in short | against the code at `626feec` |
|---|---|---|
| `chf_kable.js` 1-3 | each table is measured before layout and marked where R's estimate missed it | holds (unchanged code). "Two handlers" is one registered class with three hooks. |
| 3-6 | a `break-after: avoid` paged.js put on the element after a table by skipping it is taken off; a forced break is left | holds; the exception (an element that asks for it itself) is in the section comment. |
| 7-9 | a row that fits its page alone, and not beside the rows after it, keeps the page to itself | **wider than the code:** findings 1 and 2, and the header-less table (third finding). |
| 9-12 | a table whose first row does not fit below its caption and header moves whole to the next page | holds, with the three limits listed at 23-26. |
| 14-18 | if the overflow takes every body row and the first is not one the step above keeps, the overflow starts before the table | holds. |
| 19-21 | a heading kept with the table and the section it opens move with it; where they open the page they stay and the table moves alone | holds (rows 13 to 15). |
| 21-26 | does nothing outside paged.js; moves no table that is first on its page, resumed, or with a row staying | holds. |
| 55-57 | paged.js lays rows out after a row before it looks for overflow: after a budget of characters, then at every node | holds (`renderTo()` 1342-1361; 1,500 on every page). |
| 57-61 | kept whole, the row leaves the page with its tbody; paged.js starts the next page at the tbody's first row; a resumed table loops | holds, measured (`TBODY` at the overflow's start; the timeout in finding 1 is this loop). |
| 61-64 | where the first row is off the page because of its own height beside the others, the overflow starts after it; nothing is marked, nothing warns | holds except in findings 1 and 2. |
| 65-67 | three measures; the third is "at the height it has beside them" | the reading is the box around the row's pieces, capped at the column's height (third finding). |
| 67-70 | a table or tbody kept whole fails the third and moves whole, as it did | **false in the window of finding 2.** |
| 71 | the test of fit is paged.js's own for an element | holds (`findOverflow()` 1662, 1727). |
| 146-164 ("The browser's fit") | unchanged by this branch | not re-read against prints. |
| 473-480 | paged.js sets aside every element with a `style` that names no `display`, and gives a `break-after: avoid` to the next element not set aside | holds (`removable()` 30430-30438, `processBreaks()` 28821-28828). |
| 480-483 | the paragraph first past a page's end is kept with the table by restarting the table | holds (rounds 1 and 2, measured). |
| 483-485 | the rule on the first element not set aside after each table is taken off, unless an element right before it asks for it itself | holds (rows 19, 20). |
| 485-488 | the table stays set aside, so the overflow still starts at the table, and `moved()` keeps the heading with it | holds, measured by the branch's test at a 635 px spacer. |
| `chf_kable.css` 5-6 | a row that fits its page only without the rows after it would leave with its tbody; `chf_kable.js` gives it the page | as 7-9. |
| `R/chf_kable.R` 130-134, `man/chf_kable.Rd` | both measures lay a row out alone with the header; where it fits its page only without the rows after it, it keeps the page, whole | as 7-9. The first half holds (`fitOf()`). |
| `R/chf_kable.R` 135-138 | headings right before a table are kept with it, except where they open the page and row 1 does not fit below them | holds (row 15). |
| `vignettes/chef.Rmd` 170-171 | the same as the roxygen, shorter | as 7-9. |
| `vignettes/chef.Rmd` 172-173 | headings that open a page above a table whose first row does not fit stay there | holds. |
| `CLAUDE.md` 35-39 | paged.js sets the styled table aside, the heading's rule lands on the paragraph, the script takes it off and leaves the table set aside, since `moved()` depends on the overflow starting at the table | holds. |
| `CLAUDE.md` 39-42 | a row that fits its page only without the rows after it gets the page to itself, where paged.js would loop; a table moves alone where its headings open the page | as 7-9 for the first half; the second holds. |
| `research/table-engine.md` 461-464 | a budget of 1,500 characters, then every node; the running average is handed over in a form the layout does not read | holds (`Layout` 1236-1239, `Page.layout()` 2006). |
| 581-595 | #66 read from the breaks: 691.6 px of 829.2; the row leaves with its tbody; the two breaks alternate | holds, measured (691.56 of 829.22). |
| 596-603 | three measures; a kept-whole table "moves whole, as before" | **false in the window of finding 2**; the third measure's wording as 65-67. |
| 603-606 | the row keeps the page; nothing is marked; a measure before layout was declined | holds except in findings 1 and 2. |
| 989-993 | the #34 step, with the #66 exception | holds. |
| 1060-1083 | #38's two steps, what `chf_kable.js` takes off, the first remedy and why it was dropped, forced breaks left | holds; "`planning/archive/` holds the run" is true once this branch's planning is archived. |
| `results_page_layout.csv` | 22 cases; chef cases one caption, no id missing or twice | holds as read (5 pages and 3 breaks for the five `late` cases; 1,500 in every row). |

## Checked, and not flagged

- **`kept()` under the test suite's states**, logged: `late_tab(400)` and `(600)` (resumed, start
  `TBODY`, two rows on the page, sum 4229.22 against a bottom of 4186.16) and `late_tab(400, at = 1)`
  (not resumed, sum 3270.95 against 3111.27). The rows hidden are restored in `finally`; nothing
  throws out of `onOverflow`.
- **The new tests' code** (`test-chf_kable.R` 1843-1921) and the helper's `after` argument: the
  fixture checks fail loudly where a word is on no page or on two; `expect_moves_whole()` passes
  `env = parent.frame()`, the test's own frame, so its files live to the test's end; every call
  of `render_chf_kable()` names its arguments, so the new one before `env` moves none.
- **The whole of `tests/testthat/test-chf_kable.R`** on the committed tree, 19:53 to 20:02 UTC:
  123 tests, 620 expectations passed, 0 failed, 0 errors, 1 skipped (the Linux-only temp directory
  test), 13 warnings (the accepted count; not read one by one).
- **The CSVs against the prose** in `research/table-engine.md` and `findings.md` after the re-run
  at `626feec`: every chef case one caption on the table's first page, no id missing or twice,
  one blank page; `h2_chef_nojs`, `h1_chef_nojs` and `h2_plain_styled` still print the fault;
  1,500 in every row.
- **Going public**: no host, client, project or private-repo name in an added line; the fork is
  named as `NewGraphEnvironment/pagedown`; the one upstream item is in backticks; the two links
  added to `?chf_kable` are to this repo's own issues.
- The accepted items were not re-flagged: forced breaks, the exotic `unskipped()` shape, the
  styled wrapper, the 13 warnings, the dated planning records.
