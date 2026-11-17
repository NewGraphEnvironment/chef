# Code check, round 4: #13 branch diff (a14b181..5da25e0), printed behaviour of split tables

## Checklist read

- **index.md**: read in full.
- **code-check.md** (38 H3): read the prose of the 14 H3s under `## Mechanisms`, skipping table rows and evidence blocks. A guard that fails toward pass and A fixture that cannot reach the failure mode were read closely; the other 12 were read past their opening paragraphs. **Not read: 24** (Rules that stand alone, Security, Spreadsheets and PDFs).
- **code-check-r.md**: read against the index lines for the tools this diff uses (testthat, xml2, regex, knitr). The full sections were read in rounds 1-3. Read in full this round: One very long table cell hangs paged.js, and it presents as a Chrome timeout; `$` on a list partial-matches. The second bit my own probe script: an argument named `n =` partial-matched `name`.
- **code-check-shell.md** and **code-check-spatial.md**: not read. The diff has no shell or spatial code.

## Method

- Read pagedown 0.24's `resources/js/hooks.js`:
  - `RepeatingTableHeadersHandler`
  - `hideEmptyTables` (:592)
  - `repeatTHead` (:661)
- Read paged.js 0.1.43:
  - `renderTo` / `shouldBreak` (:1243-1395)
  - `findOverflow` (:1646)
  - `createBreakToken` (:1500)
  - `rebuildAncestors` (:708)
  - the `Breaks` handler (:28741)
- Facts read from that code:
  - paged.js strips `break-before` from the CSS and applies it as `data-break-before`, in stylesheet order. So the later `:first-child` rule's `auto` overwrites `page` on row 1.
  - A forced break fires only once the page holds rendered content. So a split row that is the first node on a page adds no blank page.
  - `hideEmptyTables` hides a table fragment, and its caption, when that fragment has no `tbody > tr`, or when the break falls on the first cell of its first row.
  - `repeatTHead` repeats the thead and nothing else: not the caption, not the tfoot.
- Then printed 36 tables (28 of them with split rows) from a scratch worktree at 5da25e0 (`pkgload::load_all`), with the tests' page set-up, chef's stylesheet and `chrome_print(timeout = 60)`.
  - Before each print, the probe checked that chef marked exactly the too-tall rows. It refused to print otherwise.
  - Each print took 2.9-3.3 s.
  - Probe: scratchpad `probe.R`. Results: `out/results.csv`.
  - Page images of the cases where text checks could not settle the layout were read by eye.
- One control ran in a worktree at the merge-base a14b181.

## Findings

- **[medium, pre-existing (#7), not introduced by #13]** inst/css/chf_kable.css:3-5 (`.chf-kable tr { break-inside: avoid; }`). R/chf_kable.R:33-35 states the caption stays. **A first row kept whole that does not fit the rest of its page loses the table's numbered caption.**
  - Reproduced with `whole1_p8` and `whole1_p10`:
    - 8 or 10 paragraphs of prose before the table, so it starts about 60-70 % down the page.
    - Row 1's comment is 1,050 characters, about 0.6 of a page, so chef does not mark it.
    - The PDF contains no "Table 1.1:" at all, and its page image shows none.
  - What happens:
    - Row 1, kept whole, moves to the next page.
    - The fragment left behind holds the caption and the thead with no body row, so `hideEmptyTables` hides it (hooks.js:597-600).
    - `repeatTHead` gives the next page a header with no caption. The cross-references still print "Table 1.1".
  - The same print at a14b181 also has no caption, so this is the rows-kept-whole rule of #7, not this branch.
  - It is the mechanism round 3 named, though: paged.js hiding the caption's fragment. #13's row-1 reasoning ("a new page before it would leave the caption on a page paged.js hides") covers a marked row 1 only.
  - Row 1's threshold, row + head + caption + 8 px against the full text block, assumes the table starts at a page top. So any unmarked row 1 taller than the space left below the caption hits this. That is common for a table placed after prose.
  - Every render test starts the table near the top of a page. None can reach it.
  - A marked row 1 printed at the same position, and lower, keeps its caption and start (see the enumeration).
  - Suggest filing it as its own issue rather than folding it into #13.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

No defect found in #13's own code, CSS or docs for the cases below.

## Enumeration

All cases use the 20-row test table at 9 px with 13 columns unless named. "Tall" means the row was marked by chef: its comment is the 1,495-character comment repeated ×N, with start and end markers.

**What prints:**

| Case | What prints | Verdict |
|---|---|---|
| Row 2 tall (×3; ×1.4) | Caption, header and row 1 on the first page. Row 2 starts on a fresh page. Row 2's id and start are on its first page, its end on a later page. Every id is present. | Right. Docs right. |
| Row 5 tall (×1.4, ×3, ×6, the last more than 5 pages) | Row starts on a fresh page with its id and start, ends 1-5 pages later. Every id is present. The test's comment says the id "is not asserted"; it printed in every run. | Right. |
| Last row tall (row 20, ×3) | Fresh page; id, start and end all print. "After the table" prints after it. | Right. |
| Only row (1-row table, ×3) | `:first-child`, so it breaks in place below the caption. Caption, id, start and end all print. 3 pages. | Right. |
| Two tall rows in a row (5 and 6) | Each starts its own fresh page (pages 4 and 7). No blank page: `shouldBreak` needs rendered content. All ids print. | Right. |
| Row 1 and row 2 tall | Row 1 breaks in place with the caption. Row 2 takes a fresh page after row 1's tail. | Right. |
| Row 1 tall, table starting at a page top (`.newpage` div) | Caption, header and row 1 start together. | Right. |
| Row 2 tall, table at a page top | Row 1 shares the page with the caption; row 2 takes a fresh page. | Right. |
| Row 1 tall, table starting mid-page or near the bottom (×1.4, ×3; 8, 10, 11, 12 paragraphs before) | Row 1 breaks where it is, below the caption and header. The id, the short cells and the comment's start stay on the first page; the rest continues. At 12 paragraphs, only about 4 lines of row 1 fit and it still kept its start. At 13-14 paragraphs the caption moved with the table to the next page and printed. | Right. The CSS comment and the roxygen ("keeps its start, and the caption stays") hold for a marked row 1 wherever the table starts. |
| Row 5 tall with a footnote (tfoot) | The footnote prints once, on the table's last page, after row 20. hooks.js repeats only the thead. | Right. Nothing in chef assumes otherwise. |
| `caption { break-after: avoid }` (tests' CSS and pagedown's default-page.css) | paged.js turns it into `data-previous-break-after` on the thead. It never reaches a body row, so it does not stop row 1 breaking in place. | Right. |
| Row 1 tall + a caption of two pieces (long first piece) | The first piece is lifted and wraps a word a line, as estimated. The rows print at 13.33 px, which is wider than the text block, so the table is also marked wrap. The rows' table then moved whole to the next page, its header printed twice and only row 1's first line stayed there. Cause: under `overflow-wrap: anywhere` the tall cell's max-content takes almost all the width, the other columns drop to one character, and the header grows taller than the space left. This matches what `chf_kable_height()` models ("the header grew from 65 to 299 px"). The caption, row 1's id and its end all print. | Prints. Same as the next row, so it comes from wrap + split, not from the caption pieces. |
| Row 1 tall, one caption, `font = NULL` (13.33 px, so wrap) | Caption, header and row 1's id and first word on page 1. Row 1's other cells and comment carry on on the next pages, shifted under the wrong headers, in one-character columns. End and caption print. | Prints, no loss seen. The cells are displaced, which is the accepted "split row risks its cells". "Keeps its start" holds only for the id in a table that is also marked too wide. |
| Row 5 tall in a wrap table (two-piece caption) | Fresh page, cells in place but in one-character columns (wrap). End prints. | Prints. The documented wrap consequence. |
| A row marked but would fit (the three-line margin) | Not row 1: starts a new page. Row 1: `break-before: auto`, `break-inside: auto`, so it stays put and may now split where whole it would have moved. That costs its cells, never its caption. | Accepted margin. |
| Row 1 not marked, kept whole, table low on a page | **Caption hidden.** | **Finding (pre-existing).** |
| Continuation of a split row | paged.js rebuilds the ancestors from the break token (`rebuildAncestors`). The rest of the broken cell, and any cells after it, open the next page's row from column 1. In the 13-column table the comment carries on under "stream crossing id". | Accepted risk, as the roxygen and the test comment say. |

**Other sites:**

| Case | What prints | Verdict |
|---|---|---|
| `hideEmptyTables` on a page holding a split row's first part | Where the split row's first part is on the page, the break token is a text node in the tall cell, which has no `dataset`. So `refEquals` is false, the page holds a `tbody > tr`, and nothing is hidden. It fired only in the wrap + two-piece caption print: the break fell before the second caption piece, and the hidden fragment held nothing printable, because that piece moved on with the header. | Right. |
| `pack_rows()`/`group_rows()` added after `chf_kable()` (by reading) | A group label row before row 1 means row 1 is no longer `:first-child`, so it gets `break-before: page`. The label row stays with the caption, so the fragment is not empty and is not hidden. | No caption loss. Row 1 then starts a new page, which is harmless. |
| paged.js `Breaks` order | Both rules match row 1 and are applied in file order; `auto` comes later. Confirmed by the printed caption in every row-1 case. | Right. The CSS order is load-bearing, and the CSS test asserts both rules but not their order. With them swapped, the render test "a first row taller than a page prints with the numbered caption" would go red, so the order is guarded. |

**Probe hygiene:** the scratch worktrees (5da25e0 and a14b181) were removed afterwards. No file in the repo was edited except this one.

## Triage (session)

- No defect in #13's code, CSS or docs: the reviewer read pagedown 0.24's hooks.js and paged.js
  0.1.43 and printed 36 tables (28 with split rows, each 2.9-3.3 s) over every case a forced
  break creates: row 2, row 5, the last row, the only row, two tall rows together, rows 1 and 2,
  a table at a page top, row 1 low on a page, a footnote, the caption's break-after, a caption of
  several pieces, pack_rows(), the CSS rules' order. This enumeration ends the code check.
- Pre-existing finding (an unmarked first row that misses its page loses the caption, reproduced
  at a14b181): filed as chef#34, not folded into #13.
