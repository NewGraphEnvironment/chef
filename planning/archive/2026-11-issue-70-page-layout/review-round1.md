# Code-check round 1 for #70 (branch diff `464956b...16138aa`)

Reviewer run 2026-11-24, 17:51 to 18:21 UTC. Everything marked "measured" below was run in a
detached worktree of `16138aa` under the temp directory (removed afterwards), one print at a time,
on pagedown 0.24 with paged.js 0.1.43, headless Chrome on macOS. Nothing in this checkout was
edited but this file.

## Checklist read

- `code-check.md` (38 headings): the prose of all 14 headings under `## Mechanisms`, table rows
  skipped; "Documentation Staleness" in full; the opening of "An assertion that matches an
  interpolated value cannot see the claim around it". 22 not read (index line only).
- `code-check-r.md` (132 headings): in full, "One very long table cell hangs paged.js, and it
  presents as a Chrome timeout", "chromote waits on a private event loop, and a throw inside a
  paged.js hook hangs `chrome_print()`", "`pagedown::chrome_print()` in a test leaves Chrome's
  scratch directories in `$TMPDIR`", "`kable()` with no `format` writes a pipe table, and
  `kable_styling()` rebuilds it without `table.attr`", "Tests that silently do not run", "testthat
  counts an uncaught error under `error`, not `failed`", "`expect_false(identical(x, y))` cannot
  fail when the two are different types", "A `pkg::` call in a test passes `devtools::test()` and
  fails `R CMD check` if `pkg` is undeclared", "A `skip_if_not()` skips only its own `test_that()`
  block"; the opening of "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package" and "`R CMD build` ships every top-level directory not in `.Rbuildignore`". 121 not
  read (index line only).
- `code-check-shell.md` (75 headings): none past the index; the diff holds no shell, git or `gh`
  code. 75 not read.
- `code-check-spatial.md` (98 headings): none past the index; the diff holds no spatial code. 98
  not read.

## Findings

Findings 1 and 2 share one cause. Since `shown()`, paged.js no longer sets a `chf_kable()` table
aside, so `processBreaks()` (paged.js 28821 to 28828) writes the heading's rule on the table tag
as `data-previous-break-after="avoid"`. Whenever the table tag is the first node past the page's
end, `findOverflow()` (paged.js 1671 to 1684) then starts the overflow at the node before it, the
heading (`range.selectNode(prev)`), not in the table. `tableAt()` (`chf_kable.js` 43 to 49) reads
the overflow's start, finds a heading and no table, and `kept()` and `moved()` both return
`undefined`: none of `moved()`'s guards runs. Before `shown()` the overflow started at the table
in this state and `moved()` handled it.

- **[severity: bug]** `inst/chf_kable/chf_kable.js:476-478` (`shown()`, called at 505), with
  `tableAt()` at 43-49 — a table kept whole by a report's own rule, right after a heading, ends
  the PDF at that heading, with no warning. Measured in the tests' book with
  `css = "table { break-inside: avoid; }"` and the 20-row `low_tab()` table (taller than a page):
  - `## Crossingsheading` right before the table, the intro sentence before it: 6 pages, no
    caption, 20 of 20 ids missing, the closing sentence missing, nothing from `chef_js()`. On the
    handler at `464956b`: caption once, 0 ids missing, the closing sentence prints (the heading
    alone on its page, the table on the next two).
  - the chapter heading right before the table (`intro = FALSE`): the same loss on the committed
    handler, a full print at `464956b`.

  paged.js moves the heading with the table; on the next page the heading opens the page, the
  table is again past the end, the overflow starts at the heading again, the break is the one the
  page began at, and paged.js ends the layout (`renderTo()`, "Unable to layout item"). This is the
  failure `moved()` refuses by its "something must print before what moves" check
  (`chf_kable.js` 125-132), reached by a route that no longer passes through `moved()`. Not
  reached at chef's defaults alone: there the table tag is first past the end only when its
  caption does not fit (the next finding). A handler step that reads an overflow starting at a
  `break-after: avoid` element whose next element is the table as the table's own would put it
  back under `moved()`'s guards.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** `inst/chf_kable/chf_kable.js:476-478`, with `tableAt()` at 43-49 and
  `moved()` at 96-136 — at chef's defaults, a heading at the foot of a page with less room below
  it than the table's caption needs. Measured in the tests' book with `toc = TRUE`, the
  `low_tab()` table, a spacer `div` and `Spacermarker.` before the heading:
  - `## Crossingsheading`, spacer 620 to 650 px (615 and 655 are outside the window): the heading
    prints on the page after the chapter's first, with the table, and the table of contents gives
    it the chapter's own page number (1, where 2 is right). At `464956b`, and on the committed
    handler with only the `shown(content)` call removed, the number is 2 at every spacer tried.
  - `## Aheading`, `### Bheading`, spacer 585 to 615 px (575 is outside the window; nothing above
    615 was tried): `Aheading` stays alone at the foot of the chapter's first page, `Bheading`
    and the table print on the next, and both contents numbers read 1. At `464956b` and without
    `shown()`, at the spacers tried in that range: both headings on the next page, both numbers 2.

  These are the two faults `moved()` was written to prevent (the section left behind with its id,
  and the outer heading left alone: `research/table-engine.md` 987-996), and `?chf_kable` now says
  "Headings right before a table are kept with it". The tests that guard them ("a heading that
  moves with the table keeps its page in the contents and running heads", "nested headings right
  before a table starting low on a page move with it") place the table with `low_before()`, which
  leaves room for the caption and header, so the overflow starts in the table and they cannot
  reach this state: both pass on the committed handler.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `inst/chf_kable/chf_kable.js:476-478` — `shown()` takes "has a style
  attribute and no inline `display`" for "is displayed", and its inline `display: table` also
  overrides a stylesheet's `display: none` on the table tag. Measured with
  `css = ".chf-kable { display: none; }"`: the committed handler prints the table (caption, 20
  ids), the handler at `464956b` leaves it hidden. A report that hides a table in print by a rule
  on the tag itself (a class passed in `table.attr`) now prints it. The comment at 474-475 says a
  report's `display` is overridden; `?chf_kable` does not, and `none` is the value that matters.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** Statements the code no longer supports:
  - `inst/chf_kable/chf_kable.js:102-104` and `research/table-engine.md:992-993`: paged.js records
    the heading's rule "not on the table, which it marks undisplayed". Since `shown()` it does not
    mark the table, and it records the rule on the table (the cause of the two bugs above).
  - `inst/chf_kable/chf_kable.js:16-18`: "It moves, with the table, a heading kept with it by
    `break-after: avoid` and the section that heading opens": not where the table tag is first
    past the page's end (finding 2).
  - `tests/testthat/test-chf_kable.R:1398-1401`: row 1 "does not fit below the chapter's heading
    and sentence, so the table moves whole to the next page (#34), where row 1 starts the page".
    That was the path at `464956b`. On the committed handler `kept()` runs first and row 1 keeps
    the chapter's first page: measured, the intro sentence, the caption, row 1 and `tallrowend`
    on page 3, row 2 on page 4; `results_page_layout.csv` agrees (`late1_400_word`: caption on
    page 3, no every-row break). So no test drives `kept()` on a page a #34 move began.
  - `planning/active/task_plan.md:137-138` (ticked): "The `moved()` step for #34 keeps running
    first". `onOverflow` runs `kept()` first (`chf_kable.js` 516-524), and `review-70.md` F6 says
    `moved()` runs after it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** Numbers in the planning files that the committed CSV does not hold:
  `planning/active/findings.md:33` and `planning/active/review-70.md:12` say the two looping cases
  laid out "476 to 557 pages in 30 to 40 s". `results_page_layout_464956b.csv` holds 465 and 447
  pages, 32 s each (695 and 668 breaks): the prose quotes the 17:17 to 17:20 UTC run, the file is
  the 17:33 to 17:37 run. `research/table-engine.md`'s "hundreds of pages in 30 s" holds for both.
  `planning/active/task_plan.md:187` still gives #66's proof as "both fixtures print with row 5
  marked", against line 86 and the code, which marks nothing.
  - **Rule:** code-check.md "Written data outlives the fix"

## Checked, and not flagged

- **`kept()`** (`chf_kable.js` 63-92), read against `findBreakToken()`, `findOverflow()`,
  `createBreakToken()` and `renderTo()`: the rows it hides are restored in `finally` on every
  path; nothing can throw out of `onOverflow` (both steps sit in `try`, and `toR()` defers its
  throw); the range it returns starts at a row element paged.js resolves to the source row, so no
  row is lost or printed twice, and the page it leaves holds what `fits()` measured with the rest
  hidden, less the `tfoot`. Each time it fires the next page starts one row further on, so it
  cannot loop. It returns `undefined` for a first row split by text (the overflow starts inside
  it), for a table of one row on the page, for a table too wide for the column, and on paged.js's
  ResizeObserver re-check, where `bounds` arrives as the page's start token and the overflow is
  `undefined`.
- **The mutation table** in `findings.md`, re-run for six of its cells: without `kept()` the
  first-row test fails (PDF ends at the table) and the chapter-heading test fails (row 1 on the
  page after the heading's); without `shown()` the heading-and-paragraph test fails (2 captions,
  3 ids twice) and the chapter-heading test passes; without the table-alone branch the
  headings-open test fails (no caption). All five new tests pass on the committed tree, and again
  with the book's body set in Arial.
- **The whole of `tests/testthat/test-chf_kable.R`** on the committed tree, 18:10 to 18:19 UTC:
  119 tests, 607 expectations passed, 0 failed, 0 errors, 1 skipped (the Linux-only temp
  directory test), 13 warnings (the accepted ones).
- **paged.js claims**: the character budget is 1,500 on every page (`Layout` reads `.maxChars`
  of a number, paged.js 1239 and 2006) and the check runs at every node after it until a break
  (1342-1361); `UndisplayedFilter.removable()` (30430-30438) and `displayedElementAfter()`
  (688-696) do what the comments say; `onOverflow` receives `(overflow, rendered, bounds, layout)`.
- **The CSVs against the prose** in `research/table-engine.md`, `findings.md` and the test
  comments: 691.6 and 656.5 px, 829.2 px, the 11.7 px line, 679.9 and 703.2 px, the #38 table
  (captions, ids twice, blank pages per case), "5 pages with 3 breaks", one blank page and one
  caption in every chef case with the handler, 1,500 in every row. All hold but the one flagged.
- **Outside claims**: the stub on our pagedown fork exists (opened 2026-11-24, labelled
  `upstream-draft`); paged.js commit `40cc1c8` is dated 2026-01-12 and touches
  `src/modules/filters/undisplayed.js`.
- **Going public**: no host, client, project or private-repo name in an added line; the one
  upstream item (`rstudio/pagedown#131`) is in backticks.
- Read from the source, not run: a `chf_kable()` table inside a wrapper that carries an inline
  style of its own (a fenced `div` with a `style`) is still skipped by the heading's rule, because
  paged.js sets the wrapper aside and `displayedElementAfter()` steps past it whole. No text in
  the diff claims otherwise.
