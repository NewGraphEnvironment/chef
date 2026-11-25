# code-check round 4 on #34 (branch 34-chf-kable-a-table-starting-low-on-a-page, HEAD bb38ed7)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped (read from the full text). Under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" I read the index lines only: none of them names a tool or shape this diff uses. 0 further sections read.
- code-check-r.md: read in full: "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "Tests that silently do not run", "`R CMD build` ships every top-level directory not in `.Rbuildignore`". The other ~165 headings: index line only.
- code-check-shell.md: index only. The diff has no shell code. 0 sections read.
- code-check-spatial.md: index only. Nothing spatial in the diff. 0 sections read.

## Mechanism

Rounds 2 and 3 found the same thing: an artifact had more readers than the code allowed for, and the reader it left out acted silently. In round 2 Shiny served the whole dependency directory. In round 3 TargetCounters and StringSets read the page before the move. In this diff the artifact is the range `onOverflow` returns, together with the climbed `start`.

I traced each reader:

- `findBreakToken` takes the last non-undefined return, then passes it to `createBreakToken` (element container, `child()` is `start`, `findElement` resolves it, offset 0), to `onBreakToken` (no handler registers it), to the `equals(prevBreakToken)` loop stop, and to `removeOverflow`/`hyphenateAtBreak` (an element container, so no hyphen).
- `renderTo` reads the result at each maxChars check, at `shouldBreak`, at `forceRenderBreak` and at end of content. It also reads the "Unable to layout item" `return undefined`.
- `checkOverflowAfterResize`.
- Chunker `handleBreaks(start)`: it reads `data-previous-break-after` and `data-break-before`, and neither can be recto, verso, left or right here.
- `AtPage.getStartElement`/named page `chapter`: the next page rebuilds the level-1 ancestors with `data-split-from`.
- `Splits.afterPageLayout`.
- pagedown's RepeatingTableHeadersHandler, `afterPageLayout`: the table is extracted whole, so `hideEmptyTables` finds nothing. Its `layout` hook: the moved table carries no `data-split-from` on the next page, so no second thead is added.
- pagedown's footnotes: an element token, and footnotes inside the table move with it.
- `rebuildAncestors` of a moved section on the next page: the id stays on the moved section.

Each holds on the paths I could build, apart from the two below. paged.js runs `onOverflow` on every overflow check (`findBreakToken`, paged.js:1594, from renderTo :1273/:1293/:1329/:1351 and from `checkOverflowAfterResize` :2123). The first check that finds an overflow ends the page, unless the token equals the page's start. So the repeated calls are harmless only while the token never equals that start. The `contentBefore(rendered, start)` guard is the one thing that keeps it from doing so.

## Findings

- **[severity: fragile]** inst/chf_kable/chf_kable.js:61, tests/testthat/test-chf_kable.R:986-1000, research/table-engine.md:723-724
  The only thing between the handler and losing the rest of the document is `if (!contentBefore(rendered, start)) return undefined;`. No test fails without it.
  - **What happens without the guard.** The handler returns a range starting at the page's first node. `createBreakToken` then gives a token equal to `prevBreakToken`. `findBreakToken` returns it without removing anything (paged.js:1611). `renderTo` sees `equals(prevBreakToken)` and returns `undefined` (paged.js:1275-1278 / :1344-1347). The Chunker's `while (breakToken !== undefined)` then ends the whole render. Nothing after that page prints, and no error is raised.
  - **Measured on a print** (worktree copy, then removed). The case is a chapter whose `# Results` is followed directly by `chf_kable()`, with row 1 about 690 px tall: it fits a fresh page under the caption and header, but not under the chapter heading as well.
    - Shipped handler: 9 pages, "again" on page 8, chapter 2 on page 9.
    - Guard line deleted: 3 pages, no row 1, no "again", no chapter 2.
  - **The tests do not catch it.** With the guard deleted, all five new tests pass (6/6/3/2/3 expectations, 0 failed, 0 errors; `testthat::test_file` with `NOT_CRAN=true` on the new blocks).
    - "a first row that fits no page is moved once, and the print ends" checks pages < 10 and at most one caption. Both hold with or without the guard, because the report stops after such a row either way.
    - Its comment says "paged.js itself also stops at a break that would start the next page where this one started, so the print ends either way". research/table-engine.md:723-724 says the same, and uses it to explain why the once-per-table Set could be dropped.
    - That "stop" is paged.js ending the render and dropping the rest of the document. It is not a backstop. The guard is load-bearing, and both texts present it as redundant.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** inst/chf_kable/chf_kable.js:53-60
  An enclosing section's heading is left alone at the foot of the page.
  - **Why.** The loop that takes in elements marked `data-break-after="avoid"` runs once, before the climb to the parent section. It does not run again after the climb.
  - **The case.** `## A` is followed directly by `### B`, then the table, starting low on a page. `start` becomes the level-3 section. The climb stops at the level-2 section, because its h2 counts as content before `start`. The h2 has `break-after: avoid` from pagedown's default-page.css:151 (`data-previous-break-after="avoid"` on the level-3 section), but it stays behind.
  - **Measured on a print** with the tests' book and `low_before()` spacer:
    - page 3 ends "Spacermarker. / 1.1 Aheading", the heading alone at the foot;
    - page 4 starts "1.1.1 Bheading / Table 1.1: …".
  - **Not a regression.** Before the change, both headings and the hidden caption stayed on page 3. But the header comment says the handler moves "a heading kept with it by `break-after: avoid`", and here a heading kept by that rule stays behind.
  - **Rule:** none

## Checked and clean (no finding)

- **A heading first on its page** (no move), and a level-1 chapter heading directly before the table: the shipped handler and the handler blanked print identical pages. In both, the table's first page has the header and row 1 with no caption, then a blank page, then the caption and row 1 printed a second time. This is pre-existing and the same family as chef#38. chef#38 is described as a level-2 heading at a chapter's start, but this case has the chapter's own h1 directly before the table, with no h2. It may be worth widening chef#38's body. Measured: rows 1 on pages 4 and 6, caption on page 6, in both variants.
- **Two chf_kable tables in one section:** the caption-only loop stops at a table that has body rows. I tried to place it by print and the case was not reached (the second table fitted).
- **A table directly under a level-1 section:** this is the case the tests' fixture uses.
- **`break-before: recto` chapters:** cannot be reached, because a level-1 section that starts a page fails the content-before test.
- **Footnotes, pack_rows, and a resumed table (`data-split-from`):** checked by reading.
- **probe_caption_low.R:** it blanks only the copied dependency under the book's temp directory. `stopifnot(length(f_chef) == 1)` refuses to run unless the copy exists, so the repo's `inst/chf_kable/chf_kable.js` cannot be overwritten.
- **Dependency directory:** holds only the two files, and `inst/css` is no longer referenced anywhere.
