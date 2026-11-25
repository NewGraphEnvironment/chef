# Code-check round 4 for #70 (branch diff `464956b...826472d`)

Reviewer run 2026-11-24, 20:39 to 20:56 UTC. Everything marked "measured" below was printed in a
detached worktree of `826472d` under `/tmp` (removed afterwards), one print at a time, on pagedown
with paged.js 0.1.43 and headless Chrome on macOS. "Base handler" is
`git show 464956b:inst/chf_kable/chf_kable.js` copied over the file in that worktree; "HEAD" is the
committed file, copied back before each HEAD print. Nothing in this checkout was edited but this
file.

## Checklist read

- `code-check.md` (38 rule headings): the prose of all 14 headings under `## Mechanisms`, table
  rows skipped. 24 not read past the index line.
- `code-check-r.md` (132 heading lines): in full, "One very long table cell hangs paged.js, and it
  presents as a Chrome timeout", "chromote waits on a private event loop, and a throw inside a
  paged.js hook hangs `chrome_print()`", "`pagedown::chrome_print()` in a test leaves Chrome's
  scratch directories in `$TMPDIR`", "testthat counts an uncaught error under `error`, not
  `failed`". The rest not read past the index line.
- `code-check-shell.md` (75 headings): none past the index; the diff holds no shell, git or `gh`
  code.
- `code-check-spatial.md` (98 headings): none past the index; the diff holds no spatial code.

The index file: its R and general sections were read line by line. Its shell and spatial sections
were read as the project's `CLAUDE.md` carries them (the same headings and first sentences); the
index file's copy of those two was not compared with it line by line.

## The mechanism

Round 3's mechanism was "why, read from where". The fix for it (826472d) stopped reading a reason
and took a licence instead: `kept()` may act because `moved()` returned nothing. The mechanism this
round is in that licence:

**A decline from a guard written for one question is reused as the answer to another.** `moved()`
declines when moving would be unsafe. Its last `return undefined` (`chf_kable.js` 141-142) asks
"did `contentBefore()` find a text node or an image-like element before the table", a conservative
stand-in that this branch's own enumeration records as differing from "something prints before it"
(row 14). Read by `moved()`, an error in it picks "leave the table", the outcome before the
branch. Read by the new order in `onOverflow` (553-570), the same decline means "paged.js's own
break is known to fail here", which it does not mean, and the outcome is new (finding 1).

The second half of the same licence: "the default fails here" was taken to make `kept()`'s own
outcome right "whatever put the row off the page". It makes it different from the default, and
the checks it was held to (each id once, consecutive pages, one caption) cannot tell a table
printed one row to a page from a table printed well (finding 2).

Every place a step in this handler is licensed by another step's decline, or by a mark another
party wrote:

| # | place | licence | sound? |
|---|---|---|---|
| a | `onOverflow` runs `kept()` after `moved()` returns nothing, `moved()` 109: no overflow, no page | `kept()` 76 asks the same | yes: both return |
| b | the same, `moved()` 111 first half: no `table.chf-kable` at the overflow's start | `kept()` 77-78 asks the same | yes: both return |
| c | the same, `moved()` 111 second half: `data-split-from` on the table | paged.js's own mark (`rebuildAncestors()`, on every ancestor of the page's start node) | yes: there the default break is the source `tbody`, a restart, in every shape read (start at `TBODY` or at the first `TR`, page begun at a `TR` or at the `TBODY`) |
| d | the same, `moved()` 113: a row stays | `kept()` 80 asks the same | yes: both return |
| e | the same, `moved()` 141-142: `contentBefore()` finds nothing before the table | a text-or-image scan standing in for "the table opens its page" | **no: finding 1** |
| f | `moved()` 141-143, the table-alone branch | the same scan, twice | as before the branch: a wrong reading leaves the table where it is |
| g | `unskipped()` 501-510 | `data-undisplayed`, `data-previous-break-after`, `data-break-after`: paged.js's own marks | yes, with the limits accepted in round 2 |
| h | `kept()` 86 and 94, `fits()` | a measurement of what would print for row 1 | yes for row 1; says nothing of the pages after it (finding 2) |

So the mechanism reaches one new place in the code (e), and one in what the step was checked
against (h).

## Findings

- **[severity: bug]** `inst/chf_kable/chf_kable.js:553-570` (the order in `onOverflow`), through
  `:141-142` (`moved()`'s last return) and `:33-43` (`contentBefore()`) — `kept()` still cuts a
  table a report keeps whole after its first row, where what stands before the table on its page
  holds no text and no image: a rule, a spacer, a box drawn in CSS. `moved()` returns nothing
  there ("nothing prints before it"), the table is not resumed and does not open its page, and
  paged.js's own break does **not** fail: the overflow starts at the table tag, the break token is
  the table, the page began at the box, and the table moves whole. `kept()` now runs, finds that
  row 1 fits with the others hidden, and starts the overflow after row 1. Narrow (it needs the
  report's rule on the table tag and a text-less box opening the page), and it is rounds 2 and 3's
  bug in the one window the round 3 fix left, with a different outcome from before the branch.
  Measured in the tests' book, the 13-column table's first 6 rows with comments cut to 200
  characters, `before = '<div class="pb"></div>'`, the report's stylesheet given
  `.pb { break-before: page; height: 680px; }` and one rule more:

  | rule added | text before the table on its page | base handler | HEAD |
  |---|---|---|---|
  | `table { break-inside: avoid; }` | none | box alone on its page; caption and rows 1 to 6 on the next | caption and row 1 below the box; rows 2 to 6 on the next page |
  | `table { break-inside: avoid; }` | `Spacermarker.` after the box (660 px) | whole on the next page | the same |
  | `tbody { break-inside: avoid; }` | none | rows 1 to 6 on the next page, **no caption anywhere** | caption and row 1 below the box; rows 2 to 6 on the next page |
  | none | none | caption and row 1 below the box; rows 2 to 6 on the next | the same |

  The third row is the default failing as #34 describes (the caption left behind and hidden), and
  there HEAD prints better than base. The first row is the default printing correctly and HEAD
  changing it. The test added for round 2, "a table a report keeps whole moves whole, and is not
  cut after its first row", cannot reach it: its fixture puts `Spacermarker.` between the spacer
  and the table (`tests/testthat/test-chf_kable.R` 1883-1885), so `moved()` always moves the table
  and `kept()` is never asked. The statements that this state does not exist are in
  `chf_kable.js:64-67`, `research/table-engine.md:596-599` and `:610`, and
  `planning/active/review-enumeration.md` rows 8 and 14 and the paragraph after the table. What
  separates the first row from the third without reading a reason is which node the overflow
  starts at: at the table tag, with the table not the page's first node, paged.js's token is the
  table and the default moves it whole (`createBreakToken()`, 1502 on). Offered as what was
  measured, not as a prescription; `findings.md` records that a table-tag check was written and
  dropped in round 2.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `inst/chf_kable/chf_kable.js:75-104` (`kept()`), with the statement at
  `:64-74` and `planning/active/findings.md:215` — under `tbody { break-inside: avoid; }` on a
  table longer than a page, `kept()` fires on every page, and each page holds one row until what
  is left of the tbody fits a page. The tbody is the box that leaves the page, row 1 always fits
  with the others hidden, and the next page meets the same state as a resumed table. No id is
  lost or printed twice and nothing warns. The base handler is worse: the PDF ends at the table
  with rows lost and no caption, so this is not a regression. It is the state in which "starting
  the overflow after the first row is right whatever put the row off the page" does not hold, and
  `findings.md` records its 20-row print as "8 pages, caption and each id once", which is true and
  does not say that three of those pages hold one row each. Measured in the tests' book, table
  right after the intro sentence:

  | table | rule | base handler | HEAD |
  |---|---|---|---|
  | 20 rows | `tbody` | 5 pages: a blank page, then rows 1 to 17 with no caption, and the PDF ends (3 ids missing) | 8 pages: caption and row 1; row 2; row 3; rows 4 to 20 |
  | 120 rows | `tbody` | 5 pages, the same end (103 rows not printed) | 123 pages in 15 s: 120 pages of one row each, each id once |
  | 20 rows | `table` | 5 pages: the table moves whole, rows 1 to 17 and 18 to 20 | the same |
  | 120 rows | `table` | 16 pages, each id once | the same, page for page |
  | 120 rows | none | 16 pages, each id once | the same, page for page |

  Under the `table` rule `kept()` is never reached: the table moves whole once (`moved()`), then
  stands first in its column, where Chrome breaks it in place and a row stays on every page.
  `moved()` and `kept()` do not hand a table back and forth in any print made: `moved()` acts at
  most twice for one table (with a heading, then alone; "Checked" below), and never on a resumed
  table.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** Statements against the code and the prints at HEAD:
  - `planning/active/review-enumeration.md:41-44`: "Each now says where the step acts (a table
    resumed from an earlier page, or one that opens its page) and that a table with no header row
    breaks its row across two pages", of six texts. Walked per text: where the step acts is said
    in `chf_kable.js`, `chf_kable.css`, `CLAUDE.md` and `research/table-engine.md`, and not in
    `?chf_kable` or the vignette; the header-less table is said in `?chf_kable` (and its `.Rd`) and
    `research/table-engine.md` only. `chf_kable.js:57-59` ("Kept whole, it leaves the page with its
    tbody") is still unconditional; round 3 measured that a resumed row in a table with no header
    row does not leave, and is cut in place.
  - `chf_kable.js:61-62`, `research/table-engine.md:592-594` and
    `tests/testthat/test-chf_kable.R:1399-1401`: on a table that opens its page the break "is the
    break the page began at, and paged.js ends the layout there". Measured on the base handler
    with `late_tab(400, at = 1)`, and in the committed `results_page_layout_464956b.csv`
    (`late1_400_word`: `p3 TABLE | p4 TBODY | p5 TBODY`): the page the table opens began at the
    table and breaks at the tbody, which is not the same token, so that page prints blank (its
    caption and header hidden) and the layout ends on the page after, which began at the tbody
    and breaks at it again. The conclusion (the PDF ends at the table) holds; the sentence folds
    two pages into one.
  - `research/table-engine.md:605-606`: reading the reason from the row's box "was wrong three
    times (code-check rounds 1 to 3)". `chf_kable.js:68-69` says "code-check rounds 2 and 3",
    which is what the round files show: round 1's finding was the `display` on the table tag.
  - `review-enumeration.md` row 14, last sentence ("Its new use (row 13) then leaves the table
    where it is, the outcome before this branch") and the paragraph after the table ("rows 1, 2,
    11 and 14 are limits of code this branch did not change"): row 14's scan is also what row 8
    rests on, and there its error gives an outcome the branch introduced (finding 1).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

The 19 rows of `planning/active/review-enumeration.md`, each against `chf_kable.js` at `826472d`
and paged.js 0.1.43. "Read" is from the two sources; "measured" is a print listed in this file.

1. holds. Read against `findOverflow()` (1637 on: `range.selectNode()` of the first node at or
   past the column's end, or of the node before it where that node carries
   `data-break-before`/`data-previous-break-after` of `avoid`) and `createBreakToken()`; `TABLE`
   and `TBODY` starts are in the committed CSVs' breaks. Start nodes were not logged this round.
2. holds (read): a caption-only tag has no body row, `kept()` returns at 80, `moved()` moves from
   the piece. Accepted limit.
3. holds (read): the four `findBreakToken()` calls in `renderTo()` pass `Layout.bounds`; on the
   ResizeObserver path the `bounds` slot holds the page's start token, `false` on the first page
   (`breakToken = startAt || false`, 2737), so `hasOverflow()` compares against `NaN`, finds no
   overflow, and `kept()` returns at 76.
4. holds.
5. holds (read; not measured again).
6. holds (read against `findOverflow()`'s own two comparisons).
7. holds: with the later rows hidden the row's box lies in the page's column, and after the cut
   the row printed on that page in every print where the step acted (tbody 20 and 120 rows, the
   text-less box under both rules, `late_tab(400, at = 1)` with and without a heading).
8. does not hold: two states, both measured. (i) `moved()` also returns nothing where a text-less
   box stands before the table on its page; there the table is neither resumed nor first on its
   page, paged.js's own break moves a table kept whole correctly, and `kept()` cuts it after row 1
   (finding 1). (ii) In the two places the row names the default does fail in every shape read
   and printed, but "acting is right whatever put the row off the page" does not follow: under a
   tbody kept whole `kept()` acts on every page and prints one row to a page (finding 2). The
   row's cited check holds: with `kept()` put before `moved()` in a copy, "a table a report keeps
   whole moves whole" fails 4 of 4 expectations, and passes 4 of 4 as committed (20:52 UTC). Its
   "at the break the page began at (the end)" is one page off (third finding).
9. holds: no id missing or printed twice in the eight HEAD prints where the step acted.
10. holds (read: `rebuildAncestors()` 708-755, called from `append()` only for a node whose parent
    is not yet on the page, which is the page's first node).
11. holds for a heading (read); the caption piece is the accepted limit.
12. holds (read).
13. holds: measured with a level-2 heading before `late_tab(400, at = 1)` and a table of
    contents (the heading alone on its page, the caption and row 1 on the next). The mutation the
    row cites was not run again.
14. does not hold as written: the scan differs both ways, as the row says, but its last sentence
    names only row 13's use. Row 8 rests on the same scan, and there the error is not "the outcome
    before this branch" (finding 1).
15. holds (read against `nodeAfter()`, `elementAfter()` and `displayedElementAfter()`, 626-696).
16. holds (read: `UndisplayedFilter` writes `data-undisplayed`, 30372 and 30381).
17. holds (read against `processBreaks()` 28813-28826); not printed again.
18. holds (read); the mutation the row cites was not run again.
19. holds (read: paged.js's own handlers head `registeredHandlers`, 30876; `registerHandlers()`
    appends, 30890; `Hook.trigger()` runs them in that order; chef's script loads after
    `hooks.js`, which a test asserts).

The paragraph after the table ("Nothing sits above its source of truth in the lines this branch
added, outside the stated exceptions") does not hold: row 8 is a line this branch added and it
sits above row 14. The prose paragraph ("Each now says ...") does not hold per text (third
finding).

### Sentences about what the handler does, at `826472d`

| where | the sentence, in short | verdict |
|---|---|---|
| `chf_kable.js` 1-6 | tables measured before layout; a `break-after: avoid` put on the element after a table is taken off, a forced break left | holds |
| 6-18 | a table whose first row does not fit below its caption and header moves whole; a heading and the section it opens move with it; where they open the page the table moves alone | holds |
| 18-23 | moves no table that is first on its page, resumed, or with a row staying | holds; "first on its page" is the text-or-image scan |
| 24-26 | where no table moves, and the table is resumed or opens its page, a first row that fits only without the rows after it keeps the page | holds in those two places; the step also acts in a third (finding 1) |
| 55-59 | rows are laid out after a row before overflow is looked for (a budget, then every node); a later row's word can narrow the row's column | holds (`renderTo()` 1342-1361; `Layout` reads `settings.maxChars` from a bare number, so 1,500) |
| 59-62 | kept whole it leaves with its tbody; resumed, the break is the source tbody's start and the layout loops; on a table that opens its page it is the break the page began at | the loop holds (the base CSV); the header-less table is not said; the last clause is one page off (third finding) |
| 64-67 | the step runs only after `moved()` declined, which leaves two places where paged.js's own break is known to fail | **does not hold** (finding 1) |
| 67-72 | it asks what would print: with the later rows hidden, does the first lie in the page's column | holds |
| 72 | nothing is marked and nothing warns, since nothing breaks | holds for a crowded row; under a tbody kept whole 120 rows print on 120 pages with no warning (finding 2) |
| 72-74 | a table lower on its page moves whole first and meets this step at the top of the next page | holds, measured |
| 478-490 | "Skipped by paged.js" | holds (read; unchanged since round 3) |
| `chf_kable.css` 4-7 | paged.js would start the table again or end the PDF; chef gives the row the page where the table is resumed or opens its page | holds, with finding 1's third place |
| `R/chf_kable.R` 131-135, `man/chf_kable.Rd` | both measures lay a row out alone; the row gets the page to itself, whole; in a table with no header row it breaks across two pages | holds; no earlier form left |
| `R/chf_kable.R` 136-139 | headings are kept with the table except where they open the page and row 1 does not fit below them | holds, measured |
| `vignettes/chef.Rmd` 170-173 | the two limits, shorter | holds |
| `CLAUDE.md` 34-44 | the #38 step; a table moves alone where its headings open the page; only where no table moves, a first row gets the page; "asks what would print, never why" | holds, with finding 1's third place |
| `research/table-engine.md` 461-464 | 1,500 characters, then every node | holds |
| 581-594 | #66 read from the breaks; on a first row "the break is the one the page began at" | holds, the last clause one page off |
| 596-603 | acts only where paged.js's own break is known to fail | **does not hold** (finding 1) |
| 605-610 | three wrong readings "(rounds 1 to 3)"; "acting only where the default fails needs none of them" | rounds 2 and 3; finding 1 |
| 610-612 | a header-less table breaks the row in place; the step is not reached | holds (round 3's print; not printed again) |
| 1067-1090 | #38's two steps, the first remedy and why it was dropped | holds (read) |
| `findings.md`, "Code-check round 3" | `kept()` reads no reason; the fixtures table; the mutation table | holds, but for the 20-row tbody row (finding 2); one mutation re-run (row 8 above), the others not |

No sentence in the texts named above still describes a third measure, `kept()` running first, or
a `display` on the table tag as current: the three places that name them say they were tried and
dropped (`chf_kable.js` 68-69 and 489-490, `research/table-engine.md` 605-610 and 1077-1082).

## Checked, and not flagged

- **The path "moved whole, then kept"**, measured at HEAD with a table of contents.
  `late_tab(400, at = 1)` at 9 px: the intro alone on the chapter's first page, the caption and
  row 1 on the next, rows 2 to 18 and 19 to 20 after; one caption, each id once, no blank page
  between. With `## Crossingsheading` before the table: the heading moves with the table, opens
  the next page, and the table then moves again, alone; the heading prints alone on its page
  (the contents give it page 2, where it prints), the caption and row 1 on the page after. That
  is `moved()` acting twice for one table and is the outcome `?chf_kable` states and round 3
  accepted. The base handler ends the PDF in both.
- **What `kept()` hands paged.js**, read: the range starts before the second body row inside the
  tbody; `createBreakToken()` resolves it to that row in the source; `extractContents()` leaves
  the table, caption, header and row 1 on the page; pagedown's `hideEmptyTables()` finds a body
  row whose first cell is not the break token and hides nothing; the table's ref goes on
  pagedown's split list, so the header repeats on the next page.
- **A `break-after: avoid` chain that starts the overflow at the table tag** (the element after
  the table first past the page's end): on a resumed table, or one that opens its page, `kept()`
  returns at 86 because the first row fits. paged.js's own outcome there is unchanged by the
  branch.
- **A wrapper kept whole around the table**: the overflow starts at the wrapper, `tableAt()`
  finds no table (`closest()` looks up, not down), and neither step acts. Read, not printed.
- **Going public**: no host, client, project or private-repo name in an added line; the one
  upstream item is in backticks; the links added to `?chf_kable` are to this repo's issues.
- Outside the diff, seen while reading: `research/table-engine.md` 1006-1007 says the handler
  moves "the caption-only tables a caption of several pieces leaves in front", and round 3 read
  that they stay behind (accepted as a limit of unchanged code). Not flagged; the sentence
  predates the branch.
- The accepted items were not re-flagged.
