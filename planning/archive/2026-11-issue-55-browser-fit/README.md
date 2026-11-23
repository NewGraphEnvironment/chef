## Outcome

Backlog move 3 (#55) moved the paged PDF's fit check into the browser as well as R (#48, #40, #51).

**The handler.** `inst/chf_kable/chf_kable.js` gained an async paged.js `beforeParsed` handler. Before
paged.js lays out a page, it:

1. loads the document's fonts;
2. reads the text block from the `@page` rules: the smallest of the first, left, right and named
   pages, less margins and padding;
3. lays each `chf_kable()` table out offscreen inside copies of its ancestors;
4. adds the marks chf_kable()'s R estimate missed: `chf-kable-wrap`, with a 2.5 em floor narrowed to
   fit, and `chf-kable-split` within three lines of the page;
5. warns in R through `chrome_print()` by a throw from a `setTimeout`.

It never removes an R mark, and it reports its own failures, and `onOverflow`'s, the same way.

**Other changes:**
- R writes its floor on the table tag (`data-chf-floor`), so the handler can tell R's floor from a
  caller's `col_width_min`.
- chef's stylesheet sets the cell and caption padding the estimate assumes, above kableExtra's
  Bootstrap rules (#51).
- #40's first row that fits no page now breaks in place, and the rest of the PDF prints.

**What was learned:**
- Since #46 a body line height no longer reaches the table, so #47's `lh16` case is gone.
- Bootstrap's padding hung the layout on tables made too wide, not only on rows.
- paged.js 0.1.43 narrows the page content for an `@page` padding but not for a border.
- Web fonts load only after `beforeParsed`.

**The 3-line margin has a blind spot.** A later row's long word can narrow an unmarked row's column on
the page they share and hang the print. Measuring inside the whole table would catch it, but it also
marks rows that print fine, so the owner kept the margin. The case is filed as #66.

What this settled is in `research/table-engine.md`, "The handler chef ships, and where it stops", which links back
here.

## Measurement

- **Probe re-run** (`probe_browser_fit.R`, seven typographies, 2026-11-22):
  - `lh16` now matches `default`, with a worst browser-minus-estimate row of 30.49 px in both.
  - `all3` lays out. Table 5 is 579 px wide in the browser against a 567 px text block; the estimate
    read 547.
  - `bs` hangs: tables 1 and 5 are 605 and 624 px wide against 589.
  - `cellrule` lays out, but the estimate cannot read it.
- **Rows near the page** that were not split printed exactly as measured alone (707.14 against
  707.14). That is one row per run, so the evidence is thin but one-directional.
- **The margin's blind spot** (`probe_late_word.R`). Row 5 sits 3.9 or 7.9 lines under the threshold.
  A 50-letter word in row 6's narrow column made both prints time out at 120 s; without it both
  printed. Both whole-table variants caught it, and both also marked row 119 of the plain 120-row
  table. **Changed:** the owner kept the margin (gate decision 5), and the case is #66.
- **Time:** the browser's measure took 54.6 ms on the 120-row table, and 96 ms when the width had to
  be bisected.
- **`@page` border and padding**, measured in Chrome: page content was 589.2 px with a 20 px border,
  549.2 px with 20 px of padding, and 589.2 px with neither. **Changed:** round 1's border finding was
  disproved, and the border fix made for it was reverted before it shipped.
- **Wrong turns kept:**
  - The first probe run's `cellrule` was contaminated by a Bootstrap option leaked from the previous
    book (findings, Errors).
  - The Georgia fixture first used the wrong table.
  - The first fix for the table's margins used the computed margins in the 1 px box, where an
    overflowing table's right margin goes negative. It failed every width test.
  - The #51 caption guard read a word in the caption as the header's, so it could not fail until
    fixed.
- **Review:** a Plan review, then four `/code-check branch` rounds. Round 4 found a defect inside
  round 3's fix, so the loop ended on an enumeration: the 15 quantities the handler derives, each
  against its source of truth (`review-enumeration.md`, `review-verdict.md`). Every guard was
  checked by restoring its defect: font load, floor, cell padding, caption padding, the header-based
  floor lookup, the border-box room, and a throw in the measure.
- **Full suite** on `3a007c2`: 169 tests, 731 passed, 0 failed, 1 skipped.

## Evidence

- `research/table-engine/results_browser_fit.csv` (this run; #47's run is the file at commit
  9d2085a)
- `research/table-engine/probe_late_word.R`
- `review-*.md` in this directory

## Owed

- Close #48, #40, #51 and #55 by hand after the merge (closing keywords do nothing on `scaffold`).
- Tick move 3 in `planning/backlog.md` (`/gh-pr-merge` step 9c).

Closed by: PR from `55-backlog-move-3-fit-tables-in-the-paged-p` into `scaffold` (last reviewed commit 3a007c2).
