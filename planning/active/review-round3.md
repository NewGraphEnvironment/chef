# Code check, round 3: #13 branch diff (a14b181..489621d)

## Checklist read

- **code-check.md** (38 H3): read the prose of all 14 H3s under `## Mechanisms`, without the
  table rows or evidence blocks. **Not read: 24** (Rules that stand alone, Security,
  Spreadsheets and PDFs).
- **code-check-r.md** (122 H3): read 21 in full. They were: A replacement function on an
  `xml_missing` node is a silent no-op; Tests that silently do not run; testthat counts an
  uncaught error under `error`, not `failed`; A `skip_if_not()` skips only its own `test_that()`
  block; `expect_gt()` and friends take no `info` argument; `strsplit()` drops a trailing empty
  field; One very long table cell hangs paged.js; A library call that dispatches on a global
  option is not a pure function; `sub()` takes one replacement; Cross-function consistency for
  label/string normalization; `paste()` with a zero-length argument; `nzchar(NA)` is TRUE;
  `vapply(..., USE.NAMES = FALSE)`; Under `R CMD check`, tests run from a temp dir; `\<` and `\>`
  are word boundaries; `tolerance` in testthat is RELATIVE; `expect_message(expr, regexp)` checks
  only the FIRST condition; `expect_false(identical(x, y))`; `ifelse()` with an all-NA test;
  `[[` on a named ATOMIC vector; `match()` treats NA as a matchable VALUE. **Not read: 101.**
- **code-check-shell.md** (72 H3): none read, since the diff has no shell. **Not read: 72.**
- **code-check-spatial.md** (94 H3): none read, since the diff has no spatial code. **Not read: 94.**

## Findings

- **[severity: bug]** R/chf_kable.R:253-254 and 271, with inst/css/chf_kable.css:17-20.
  **When row 1 is marked, the table's numbered caption is probably hidden in the PDF.** I worked
  this out from pagedown's code and did not print it.
  - The caption term added in round 1 exists to mark row 1 (`above <- h$head + c(h$caption, …)`).
    The class then gives row 1 `break-before: page`.
  - paged.js 0.1.43, as bundled in pagedown 0.24, breaks before a node that asks for a break once
    the page holds any content (`resources/js/paged.js:1285`,
    `if (hasRenderedContent && this.shouldBreak(node))`). The caption and the thead are already
    rendered, so the break comes at row 1's `<tr>`. The page then holds a table fragment with a
    caption, a header and no body row.
  - pagedown's repeating-header hook, `hideEmptyTables()` in `resources/js/hooks.js:592-603`,
    sets `visibility: hidden; position: absolute` on any split table fragment whose
    `tbody > tr` is missing. It does the same when the break falls on the first row's first
    cell.
  - The caption lives only in that hidden fragment. `repeatTHead()` copies the thead to the next
    page, not the caption. So the first page would show a blank where the table starts, and the
    next page would show the header and row 1 with no "Table N:". The cross-references in the
    text still print a number, but no caption carries it.
  - The probe does not rule this out. `results_tall_row_threshold.csv` (`tall_row = 1`,
    `split_class = TRUE`) records only `id_printed` and `end_printed`. The probe never searched
    for "Cap." in the PDF. That run printed 4 pages where the unsplit run printed 2, which fits a
    page holding only the hidden shell.
  - The roxygen (R/chf_kable.R:29-37), NEWS.md and research/table-engine.md all say the first row
    now prints whole. None says it loses the caption.
  - The cheap check is one print that completes in about 3 s: run the probe's row-1 split case,
    or `tall_tab()` with the tall comment at row 1, and grep the PDF text for the caption. If the
    caption is gone, row 1 needs a different remedy from the other rows.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/chf_kable.R:579-604 (`table_w` at :581), with :221-224.
  **With a caption of several pieces, the first piece is estimated at a small fraction of its
  height.**
  - In Chrome, the first piece is the caption of the empty outer table, which the browser lifts
    out (round 2). An empty table is only as wide as its caption's longest word, so the piece
    wraps at that word's width.
  - `chf_kable_height()` wraps every piece at `table_w`, the width of the table that holds the
    rows.
  - I measured this in headless Chrome 157 with page scripts off, using pagedown's
    `default.css` in a 589 px box and `chf_kable(d, caption_text = c(long, "Second piece."),
    font = 9)`, where `long` is a 78-character sentence.
    - The outer table was 67.6 px wide, and the first caption was 180 px tall: 10 lines.
    - The estimate was 41.6 px for both pieces together: one line each.
    - With the same caption as one piece, Chrome and the estimate agreed on one line.
  - The first row is therefore under-counted by about nine caption lines. At 9 px that is far
    more than the three-line margin (35 px).
  - Research found that a first row too tall for the page prints with its end cut off, with no
    warning. That is what this under-count allows.
  - The input is narrow (a vector `caption_text`), but it is supported: the tests pass one.
  - This is the same lifted-table case as round 2's finding 5. That fix moved the rows' type
    size and left the caption's width.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "One fact derived twice"

## Mechanism

Each quantity in the estimate is derived, at its own site, from **what chef hands to kable or
what kable writes**: the `font` argument, the cell string, the caption string, the HTML tree as
libxml2 parses it. It stands in for **what Chrome and paged.js lay out from that HTML**. Each
site carries its own unstated assumption about the printed table:

- one table;
- at least one body row;
- one caption, wrapped in the rows' table;
- type at `font`;
- text as one transform writes it;
- a line height of 1.3;
- a marked row that simply moves to a new page.

Nothing ties these sites to one model of the rendered table. So a difference between the HTML as
written and the layout Chrome builds is invisible to every site that did not explicitly allow for
it. The five earlier defects and the two above are all cases where Chrome's input and chef's
reading of it diverge:

- the `<br>` mark read two ways;
- the caption's page share left out;
- the line height assumed without a word in the docs;
- the zero-row count;
- the body's size for lifted rows;
- the lifted caption's width;
- paged.js hiding the shell a split row 1 leaves behind.

Round 2 named two of these sub-mechanisms (zero-length inputs, type size). It did not name the
sites where the **printed structure** differs from the written one: which table each caption
belongs to, and what paged.js does to the fragments a forced break creates.

## Enumeration (every site in R/chf_kable.R that must agree with another, or assumes a count or size)

| # | Site | Assumption | Verdict |
|---|---|---|---|
| 1 | `px` (:217, :224) | rows print at `font`, or at the body's size when lifted | Right for kable's output. A size in em or a keyword is unmeasured, which is documented. |
| 2 | width check at `px` (:225) | same size as the height check | Right. |
| 3 | height check at `px` (:244) | same | Right. |
| 4 | margin `3 * 1.3 * px` (:254) | the rows' line | Right. |
| 5 | caption at 16 px (:587) | `font-size: initial` | Right for one piece and for the outer piece. In Chrome the inner piece also measured 16 px. |
| 6 | caption line 1.3 x 16 (:603) | pagedown's line height | Documented limit. |
| 7 | caption width `table_w` (:581) | every piece wraps in the rows' table | **Wrong for the first piece of a caption of several pieces** (finding 2). For one piece it reads high on a narrow table, as accepted. |
| 8 | caption pieces summed (:590-604) | all print above row 1 | Right. |
| 9 | `<br>` in a caption (:410 marks it, :586 splits) | a mark is a break | Wrong but harmless. The caption split ignores U+2028, so a forced break is not counted. kable escapes a caption unless `escape = FALSE`, which is the documented HTML limit. Under-reads by one line per `<br>`. |
| 10 | runs vs words vs chars (:461-473) | one transform of the text | Right since round 1. The repeat `chf_unbreakable(wd)` (:529) re-applies `chf_pandoc_text()`, which is idempotent: after `---` and `--` no `--` remains, and a word holds no `[ \t]`. |
| 11 | row identity: `tall` by position in `body_rows` (:571) vs `chf_mark_rows()` counting depth-0 `<tr>` in the first `<tbody` | the same rows in the same order | Right for kable's output. **Diverges** where a header cell holds a table with a tbody (`escape = FALSE`): the regex walker starts at that inner tbody while xml2 reads the real body. Diverges too if a body row has only spanning cells, which nothing writes before the fit. Not reachable in practice. Round 2 named only the colspan case. |
| 12 | header rows (:417, :570) | one header row at fit time | Right. `add_header_above()` runs after, as documented. |
| 13 | zero rows or no header (:451, :245, :577) | at least one body row | Right since round 2. |
| 14 | caption only beside row 1 (:253) | the caption shares row 1's page | Right as arithmetic. **What the mark then does to the caption is finding 1.** |
| 15 | `+ 8` (:254) | 3 x 2 px spacing + 2 x 1 px table rules | 1 px short: pagedown's `table thead th { border-bottom: 1px }` adds 1 px to the header. Inside the margin. |
| 16 | tfoot (footnote) | not on each page | Right. pagedown's hook repeats only the thead (`hooks.js` `repeatTHead`). |
| 17 | neighbours on the fresh page | a row is laid out alone with the header | Measured only in situ: 20-row table, short neighbours. Not measured with a neighbour whose other column is wide. Unverified, not a finding. |
| 18 | `wrap` class on every `<table` (:239-242) | the rows' table is marked | Right. A table inside a cell is marked too, which is harmless. |
| 19 | `col_width_min` floor (:389-393, :493-496) | same predicate in both paths | Right: body cells by column position, em at `px`. |
| 20 | `space` (:467) | regular space used for bold | Right: Helvetica's bold and regular space are both 278. |
| 21 | `chf_kable_nested()` (:277-282) | first table vs the rows' table | Right, including a table in a cell, which comes later in document order. |
| 22 | `chf_font_px(NULL)` = 40/3 | the body is 10 pt | Documented. |

Round 2's enumeration missed sites 7, 9, 11 (the tbody form), 14's printed effect and 15.

Checked: the nested-caption test (test-chf_kable.R:751) fails with the `px` switch deleted. In a
scratch worktree it showed 2 failures, 0 errors. The caption test was confirmed in round 2.

/Users/airvine/Projects/repo/chef-26/planning/active/review-round3.md

## Triage (session)

- Finding 1 (a marked first row hides the caption): confirmed with one print each of three
  variants (2,100-character row 1, distinctive caption word): `break-before: page` on row 1 — 4
  pages, **no caption**; `break-inside: auto` only on row 1 — 3 pages, caption, id, end and every
  id; the table given `break-before: page` — 4 pages, all printed. Fixed with the second:
  `.chf-kable tbody > tr.chf-kable-split:first-child { break-before: auto; }`. A render test now
  prints a too-tall first row and finds the numbered caption; it fails without the rule (checked
  in a copy). Inside round 1's caption fix (the term that marks row 1).
- Finding 2 (a lifted caption piece wraps at its longest word): confirmed in Chrome (225 px for
  two pieces against the old 42). Fixed: `chf_kable_cells()` separates the rows' table's own
  caption from the lifted ones, which wrap at their longest word; estimate now 229 px. Inside
  round 2's nested fix.
- Enumeration items 9 (`<br>` in a caption), 11 (tbody in a header cell, unreachable) and 15
  (+1 px th border, inside the margin): 9 fixed in passing (the caption split includes U+2028);
  11 and 15 left, inside the margin or unreachable.
