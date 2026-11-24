# Code-check round 2 for #70 (branch diff `464956b...35eedd8`)

Reviewer run 2026-11-24, 18:49 to 19:12 UTC. Everything marked "measured" below was run in a
detached worktree of `35eedd8` under the temp directory (removed afterwards), one print at a time,
on pagedown 0.24 with paged.js 0.1.43, headless Chrome on macOS. Where a step of `chf_kable.js`
was changed to measure something, it was changed in that copy and restored from a saved copy of
the committed file before the next run. Nothing in this checkout was edited but this file.

## Checklist read

- `code-check.md` (38 headings): the prose of all 14 headings under `## Mechanisms`, table rows
  skipped; "Documentation Staleness" in full; the opening of "An assertion that matches an
  interpolated value cannot see the claim around it". 22 not read (index line only).
- `code-check-r.md` (132 headings): in full, "One very long table cell hangs paged.js, and it
  presents as a Chrome timeout", "chromote waits on a private event loop, and a throw inside a
  paged.js hook hangs `chrome_print()`", "`pagedown::chrome_print()` in a test leaves Chrome's
  scratch directories in `$TMPDIR`", "Tests that silently do not run", "testthat counts an
  uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own
  `test_that()` block"; the opening of "A `pkg::` call in a test passes `devtools::test()` and
  fails `R CMD check` if `pkg` is undeclared". 125 not read (index line only).
- `code-check-shell.md` (75 headings): none past the index; the diff holds no shell, git or `gh`
  code. 75 not read.
- `code-check-spatial.md` (98 headings): none past the index; the diff holds no spatial code. 98
  not read.

## Findings

- **[severity: bug]** `inst/chf_kable/chf_kable.js:64-93` (`kept()`, called first at 544) — a
  table a report keeps whole (`table { break-inside: avoid; }`) is now split after its first row
  wherever the table does not fit the rest of its page. `kept()` takes "the first row does not
  fit beside the others, and fits with them hidden" for "a later row narrowed its column". A table
  kept whole sits past the page's end as one box, so its first row does not fit; with the other
  rows hidden the table is short enough to fit, so the test passes for a reason that has nothing
  to do with column widths, and the overflow starts after row 1. Measured in the tests' book with
  that one rule added, a 6-row table (comments cut to 200 characters; chef's estimate: caption 16
  px, header 37, rows 61 and 37 each) and a 510 px spacer before it:
  - on the committed handler: the caption, the header and row 1 on the spacer's page, rows 2 to 6
    on the next;
  - with only the `kept()` call taken out, and the same on the handler of `464956b` itself
    (`git show 464956b:inst/chf_kable/chf_kable.js` put in the copy): nothing of the table on the
    spacer's page, the caption and rows 1 to 6 together on the next;
  - without the report's rule, on the committed handler: rows 1 and 2 on the spacer's page.

  So the rule a report writes to keep its tables whole now leaves one row under the caption at
  the foot of a page, a row fewer than the print with no rule at all. One case was measured; by
  the test's own terms the same holds for any kept-whole `chf_kable()` table of two or more rows
  that meets a page's end with room for its caption, header and first row. Before this branch
  `moved()` took the table whole to the next page. Nothing is lost or printed twice. One change
  was tried in the copy, not as a prescription: `kept()` returning `undefined` when the overflow
  starts at the table tag itself (`overflow.startContainer.childNodes[overflow.startOffset] ===
  table`), which is where paged.js starts it for a box that left the page whole; in #66's states
  it starts at the `tbody`. With it the 6-row table moves whole again, a 20-row table kept whole
  after a heading prints every row once (the heading alone on its page, as round 1 measured at
  `464956b`), and the three tests that drive `kept()` pass (8, 4 and 6 expectations). The rest
  of the suite was not run on that change, and a report's `tbody { break-inside: avoid; }` would
  still be split.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `inst/chf_kable/chf_kable.js:483-500` (`after()` and `unskipped()`),
  `tests/testthat/test-chf_kable.R:1827-1841` — two parts of the round 1 fix are held by no
  test. The one test that goes red without `unskipped()` ("a table after a heading,
  whose next paragraph starts a page, prints once") places the paragraph as the table's next
  sibling in the same section, so it reaches neither the climb in `after()` (the next sibling of
  an ancestor) nor the exception loop at 496-498. Measured: with `after()` cut to
  `node.nextElementSibling` and the exception loop deleted, that test passes, 5 of 5. The climb
  is what a table that closes its section needs, with the next section's heading after it. Measured with `## Crossingsheading`, the 20-row `low_tab()` table and then
  `## Nextheading`:
  - on the committed handler: one caption, each id once, pages 3 and 4, `Nextheading` on page 5;
  - with the `unskipped(parsed)` call taken out, and the same with only the climb and the
    exception taken out: page 4 blank, the heading `Crossingsheading`, the caption and rows 1 to
    5 printed again on page 5 (paged.js gives the heading's rule to the next section's `div`, and
    restarts the whole section that holds the table).

  So the committed code is right in that shape, and by this measure only: a later edit that
  loses the climb leaves the suite green and the fault back in that shape.
  `planning/active/findings.md:149-158` ("each turns its test red") holds for the step as a
  whole, not for these two parts of it.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `inst/chf_kable/chf_kable.js:489-500`, and the header comment at 3-5 —
  `unskipped()` takes off only the value `avoid`. paged.js writes every value of `break-after`
  the same way (`processBreaks()`, paged.js 28821-28828), so a forced break on the element before
  a `chf_kable()` table also skips the table and lands on the element after it, where
  `shouldBreak()` reads it (`needsPreviousBreakAfter()`, paged.js 823-838: `always`, `page`,
  `left`, `right`, `recto`, `verso`). Measured with `<div class="brk"></div>` before the chunk
  and `.brk { break-after: page; }` in the report's stylesheet, a 6-row table: the caption and
  all six rows print on the intro sentence's page, and the page break falls after the table,
  before "After the table". Not this branch's doing (the table was set aside at `464956b` too),
  and no text says forced breaks are handled; but the header comment's "a rule it put on the
  element after a table, by skipping the table, is taken off" reads wider than the code, and
  this is the fault of the same kind that is left alone. The two other attributes paged.js writes
  through the same skip are written and never read: `data-next-break-before` (28841) and
  `data-after-page` (28849) have no reader in `paged.js` or `hooks.js` (grep of both names, in
  attribute and `dataset` spelling), so neither can misplace anything.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** Statements the code no longer supports:
  - `inst/chf_kable/chf_kable.js:13-15` and `research/table-engine.md:984-986`: "if the overflow
    takes every body row of the table on the page, it starts the overflow before the table
    instead". Since `kept()` runs first (542-545), not where the first of those rows fits with
    the others hidden: there the overflow starts after that row and nothing moves.
  - `inst/chf_kable/chf_kable.js:19-24`: "It does nothing: ... when the table is the first thing
    on its page ...; for a table resumed from an earlier page". Both are `moved()`'s limits. A
    table resumed from an earlier page, with its tall row first on the page, is the state
    `kept()` was written for and acts in: `results_page_layout.csv`, `late_400_word`, last break
    `p4 TR t1r6+0`, on the page that resumes the table at row 5.
  - `planning/active/findings.md:143`: with `unskipped()` "every overflow starts where it did at
    464956b". Not the one this step exists to change: an overflow at the paragraph after the
    table started at the table at `464956b` and starts at the paragraph now (line 93 of the same
    file says so). And not the ones `kept()` moves.
  - `planning/active/task_plan.md:130-135` (ticked): Phase 2 is still headed "a row paged.js
    cannot place is split where it stands", and its first box says "`chef_js()` holds one warning
    naming the table and row 5". The tests fail their fixture on any warning from `chef_js()`
    (`test-chf_kable.R:1381-1384`, the fixture check), and nothing is split. Line 104 (ticked) has the probe
    "appended to the book's copy of `chf_kable.js`"; the probe's header and `render_case()`
    append it to pagedown's `hooks.js`. Lines 151-152 (ticked) assert "no page holding only the
    running head"; the tests assert the table's pages are consecutive (review-70 F11). "Changed
    after the gate" records the first of these; the boxes themselves still read as done.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, and not flagged

- **`unskipped()` against `elementAfter()`** (paged.js 668-696, with `nodeAfter()` 626-643 and
  `nextSignificantNode()` 1159-1164): the two walks reach the same element in every shape read.
  paged.js steps over text and comment nodes one at a time and climbs to an ancestor's next
  sibling without ever descending; `after()` does the same with `nextElementSibling` and
  `parentElement`, and stops at the fragment where paged.js stops at its limiter. `parsed` is the
  fragment `beforeParsed` was given (`ContentParser.add()` returns its argument), and
  `data-undisplayed` is on it by then (`filter` runs at 2569, `afterParsed` at 2583). Shapes:
  a table last in its section (measured, above); a caption-only table before the real one (its
  caption's rule also skips the real table and lands on the same element; both tables reach the
  same `next`, and the chain from `next` back holds no `data-break-after`); a table straight
  before another heading (the chain starts at `next`'s previous sibling, so the heading's own
  `data-break-after` does not stop the removal).
- **The order of the hooks**: `Hook.trigger()` (paged.js 358-379) calls every handler in the
  order registered, in one loop, and only then awaits; `Breaks.afterParsed` is synchronous and
  sits in the list paged.js builds before any `registerHandlers()` call (30876), and a `Handler`
  registers its hooks as it is constructed. So the attributes are written before chef's
  `afterParsed` runs, whatever the handlers between them return.
- **A rule some element asked for**: an element can give its rule to `next` only as `next`'s
  previous sibling, as the last element inside it at some depth, or from further back across
  elements set aside. The loop at 496-498 covers the first two. The third, where it runs across
  the table, is the misplacement itself. Where it runs across some other set-aside element after
  the table (a heading with an inline style, then a `div` with one, then `next`), the rule is
  taken off though the table did not misplace it: read from the source, not run, and paged.js
  honours such a rule by starting the overflow at the set-aside element, not the heading. A
  table hidden by a stylesheet's `display: none` is set aside too, and the heading's rule on the
  next paragraph is then taken off; paged.js would have kept that paragraph with the hidden
  table (`nodeBefore()`), not with the heading, so nothing a reader sees changes (also read from
  the source, not run).
- **The accepted wrapper case changed, for the better, in one shape.** A `chf_kable()` table
  that is the last element inside a wrapper with an inline style (`::: {style="margin-top: 0;"}`
  around the chunk), after `## Crossingsheading`: measured, the committed handler prints it once
  (pages 3 and 4, the closing sentence on 5), and with the `unskipped(parsed)` call taken out it
  prints the caption and rows 1 to 6 again after a blank page. `after()` climbs out of the
  wrapper to the element the heading's rule landed on. A table followed by another displayed
  element inside such a wrapper is still skipped (read from the source, not run). No text claims
  either.
- **Round 1's two bugs**, re-measured on the committed handler: the 20-row table kept whole by
  `table { break-inside: avoid; }` after `## Crossingsheading`, and after the chapter heading
  with `intro = FALSE`, each print one caption and every id once with the closing sentence
  (though split after row 1: the first finding). The new test's state (635 px spacer) passes.
- **`kept()`**: unchanged since round 1 but for what the first finding says; rows hidden are
  restored in `finally`; nothing throws out of `afterParsed` or `onOverflow` (each step in its
  own `try`, `toR()` defers its throw). The `display` it sets and restores is on the page's
  copies of the rows, which paged.js removes with the overflow.
- **The new test** ("a heading with no room for the caption below it ..."): its fixture check
  fires on the measured room (48 to 73 px), and its last expectation compares the contents' page
  numbers with the pages read from the PDF. It is a guard on the first remedy not coming back,
  and passes with `unskipped()` taken out, as `findings.md` says. With the book's
  body set in Arial (the helper's stylesheet changed in the copy) it passes too, 3 of 3; run
  because the check's runner is ubuntu-24.04 by the shared workflow's default, and round 1 ran
  the other five that way.
- **The whole of `tests/testthat/test-chf_kable.R`** on the committed tree, 19:04 to 19:11 UTC:
  120 tests, 610 expectations passed, 0 failed, 0 errors, 1 skipped (the Linux-only temp directory
  test), 13 warnings (the accepted count; not read one by one).
- **The CSVs against the prose**: 465 and 447 pages in 32 s (`results_page_layout_464956b.csv`);
  656.5 and 691.6 px alone, 668.2 and 703.2 px beside row 6, 829.2 px with the word; 679.9 and
  703.2 px for the chapter-heading row; 5 pages and 3 breaks for the two that looped; one
  caption, no id missing or twice and one blank page in every chef case with the handler;
  `h2_chef_nojs`, `h1_chef_nojs` and `h2_plain_styled` still printing the fault; 1,500 in every
  row. All hold. ("Row 5 grows by 11.7 px" is 11.6 for `late_600` by the rounded figures.)
- **Going public**: no host, client, project or private-repo name in an added line; the fork is
  named as `NewGraphEnvironment/pagedown`; the one upstream item is in backticks.
- Read from the source, not run: `needsPageBreak()` (paged.js 840-850) returns false for a node
  set aside, so a `page:` rule on a `chf_kable()` table tag itself would not start its named
  page at the table. Not in this diff, and nothing here sets one.
