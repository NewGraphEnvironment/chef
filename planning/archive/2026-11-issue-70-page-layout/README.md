## Outcome

Backlog move 6 (#70) settled the two faults left in how paged.js places a `chf_kable()` table on a
page (#66, #38). Neither was what its issue supposed, and one probe showed both.

**#66 was a loop in paged.js, not a hang in Chrome.** A row that fits its page alone grows beside
the next row's long word, leaves the page with its `tbody`, and paged.js starts the next page at the
source tbody's first row: the table's first rows lay out again, for ever. On a table that opens its
page, paged.js ends the PDF instead. `chf_kable.js` now starts the overflow after such a row
wherever nothing stands before the table on its page, which is those two places, so the row keeps
its page, whole. Nothing is marked and nothing warns. The plan had
approved marking the row to let it break; the row fits a page, so it is kept whole instead.

**#38 was paged.js's.** paged.js 0.1.43 sets aside every element with an inline style that names no
`display`, so a heading's `break-after: avoid` skips a kableExtra-styled table and lands on the
paragraph after it; kept with the table, that paragraph restarts it. `chf_kable.js` takes that rule
off the paragraph once paged.js has written it, and leaves the table set aside. Where headings open the page and row 1 fits no
part of it, the table now moves alone and keeps its caption. The finding is queued for upstream as
a stub on our pagedown fork.

What this settled is in `research/table-engine.md`, "A row and its page-mates" and the last bullet
of "Limits".

## Measurement

- **The loop** (`probe_page_layout.R`, handler at 464956b): `late_400_word` and `late_600_word` made
  447 and 465 pages in 32 s, one break repeated 265 times, and never finished. Row 5 read 656.5 and
  691.6 px alone and 829.2 px, the whole page, beside row 6. Without the word it grew by 11.7 px
  and printed. **Changed:** the remedy acts at the overflow, with no measure before layout.
- **The first-row form** (`late1_400_word`): the PDF ended at the table, 19 of 20 ids missing and no
  caption. **Changed:** a second print test.
- **The character budget:** 1,500 on every page of every case, not a running average. **Changed:**
  the plan's reason for not predicting was wrong, and `research/table-engine.md` carried the same
  error; both corrected.
- **Whose fault #38 is:** a plain `knitr::kable()` table with `style="width: 100%;"` printed 2
  captions and 3 ids twice with no chef in the page; without the style, 1 and 0. With the headings'
  `break-after: avoid` off, chef's table printed once. **Changed:** one small step in the handler,
  and a stub for upstream instead of a chef-side rewrite.
- **The headings-open-the-page fixture** printed no caption on the handler as it was; its test
  asserted only the text after the table. **Changed:** the table moves alone, and the test asserts
  the caption.
- **After the change:** all 22 cases lay out; every chef case prints one caption and each id once,
  on consecutive pages. The two that looped finish in 5 pages with 3 breaks; the first-row form,
  which ended the PDF, in 6 with 4.
- **Each step disabled in turn** turns its print tests red (`findings.md`): a timeout at 120 s, a PDF
  cut short, a lost caption, a table restarted.
- **Wrong turns kept:**
  - The first remedy for #38 gave the table tag a `display`, so that paged.js stops setting it
    aside. It fixed the fixture and broke two states no fixture reached: the table took the
    heading's rule, paged.js started the overflow at the heading wherever the table tag was first
    past a page's end, and the handler's guards never ran. Code-check round 1 found it in prints;
    the step now removes the misplaced rule and changes nothing else.
  - `kept()` first asked two things of the first row: that it does not fit beside the others, and
    fits with them hidden. A table a report keeps whole meets both for a reason that is not the
    row's height, and was cut after its first row. Round 2 found it; a third measure (at its height
    beside the others, the row would not fit where it stands alone) is the property the first two
    stood in for.
  - A check that the overflow does not start at the table tag was written for the same finding
    and dropped: disabled alone, no test went red.
  - The third measure was itself wrong twice (round 3): its half-pixel allowance refused a row that
    barely overshoots its page, and the loop came back at a foot margin of 27.26 mm; and it still
    cut a kept-whole table in a window as wide as the row's growth. Round 3 named the mechanism,
    reading why a node is where it is from where it is. `kept()` now reads no reason: it runs
    only where paged.js's own break is known to fail.
  - "After `moved()` has declined" stood in for that place, and round 4 found it too wide:
    `moved()` declines behind a box that holds no text, where paged.js moves a kept-whole table
    correctly and `kept()` cut it. `kept()` now reads the page's own nodes: nothing at all
    stands before the table.
  - The price: a table right after its chapter's heading, whose first row fits below the heading
    only without row 2, now starts the next page and leaves the heading alone on its own, where
    rounds 1 and 2 kept row 1 below the heading.
  - The plan said paged.js's budget was a running average, so a measure before layout "has to
    guess". The Plan review read the source and found 1,500; the probe then logged it.
  - The plan said the fork's report for #34 was unposted. It was posted on 2026-11-19.
  - The chapter-heading test first passed with every step disabled: its row left 24 px below it,
    one more than it gains beside row 2. At 13 px it needs the step.
  - The first chef-free reprex was run in the session's own environment, where the document's `d`
    overwrote the runner's path.
- **Fixtures from the reviews, on both handlers:** #66's shape at a foot margin of 27.26 mm times
  out at 120 s on the handler before and prints in 5 pages now; a kept-whole table whose first row
  grows beside the others (399.38 and 422.75 px) moves whole on both, at spacers of 200, 215 and
  230 px; 20 rows under a `tbody` kept whole lost its caption and rows before and prints all 20
  now, rows 1 to 3 each alone on a page.
- **Not fixed, recorded:** a report that keeps a `tbody` whole on a table longer than a page gets
  one row to a page (120 rows on 123 pages, measured in round 4), where the print used to end
  with 103 rows lost; a forced break before a styled table still falls after the table, which is
  paged.js's and not new.
- **Review:** a Plan review (17 findings, each with its verdict in `review-70.md`), then four
  `/code-check branch` rounds. Every round found a defect inside the fix before it (2 bugs, 1
  bug, 2 bugs, 1 bug), so the loop ended on an enumeration: the 19 decisions the handler's new
  steps make, each against the property it stands for (`review-enumeration.md`,
  `review-verdict.md`). Round 4 re-derived it and broke one row; that row's fix narrows the step
  toward what the handler did before the branch, and was checked by print and by mutation, and by
  no fifth reviewer. Five reviewer agents in all.
- **Full suite** on `3e4b685`: 0 failed, 773 passed, 1 skipped, 13 warnings at sites that warn on
  `origin/scaffold` too. `lintr::lint_package()`: 0 lints.

## Evidence

- `research/table-engine/results_page_layout*.csv` (`_464956b` is the handler before this work)
- `research/table-engine/probe_page_layout.R` and `.js`
- `review-*.md` in this directory

## Owed

- Once the PR merges, mark #66 and #70 done by hand, and #38 if this PR settled it (closing
      keywords do nothing on `scaffold`).
- Move 6 is ticked in `planning/backlog.md` by `/gh-pr-merge` step 9c.
- If a stub was filed on the pagedown fork: its fix is a fork session's, and its report goes
      upstream only with the owner's word.

The stub is `NewGraphEnvironment/pagedown#2`. This PR settles #38 in chef (each of its three
done-when shapes has a print test).

Closed by: PR from `70-backlog-move-6-how-paged-js-lays-a-table` into `scaffold` (last reviewed commit 3e4b685).
