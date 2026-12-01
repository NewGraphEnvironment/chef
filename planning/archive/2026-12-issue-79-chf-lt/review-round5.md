# Code check, round 5: the enumeration of what the frozen columns assume about the page (after dc75af3)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" and "A fixture that cannot reach the failure mode" read through; the rest skimmed to their opening paragraphs. No `## Rules that stand alone` or Security heading read (none names a tool or shape this diff uses).
- code-check-r.md: "Shiny serves a dependency's whole `src`", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "Tests that silently do not run". The other headings were not read.
- code-check-shell.md, code-check-spatial.md: no heading names a tool or shape in this diff; none read.
- Index, diff and changed files read from file. R/chf_lt.R, R/chf_lt_output.R, inst/chf_lt/chf_lt.js and tests/testthat/test-chf_lt.R read from the repo at 9b851d9, along with lt 0.5.32's www/lt.js, lt.css, lt-interactive.css and lt-interactive.js.

## Method

Probes ran in Chrome through the repo's own `local_browser()`, in a detached worktree of HEAD (now removed). Each page is lt's own page for a 40-row `read_pscis()` table, with chef's script inlined and one line of page CSS or one lt verb added. Where it applied, a table with `cols_freeze_left = 0` sat on the same page as the control. Each reading is `getComputedStyle()` of the second body row, its first (frozen) cell, its sixth cell, its text colour and the wrapper's `--chf-bg`. Scripts: the session scratchpad's `probe5/probe.R` and `probe5/probe2.R` (not committed).

## Findings

- **[severity: bug]** R/chf_lt.R:218-220 (row 11) — The row rule does not add "zero specificity", and a page's stripes lose to it on every row of a frozen table, not only in the frozen cells. lt wraps `lt_css()` rules in `@scope{:scope{…}}`, so `&` is `:scope`, which counts as a pseudo-class. That makes `&:where(.chf-frozen) tbody tr` specificity (0,1,2), not (0,0,2), and on a tie the scoped rule also wins on scope proximity. Measured: with `table tr:nth-child(even) { background: rgb(230,230,250) }` (litedown's default stylesheet carries this rule, as a nested `table { tr:nth-child(even) }`) or with `tr:nth-child(even)`, the control table's row 2 is rgb(230,230,250) and the frozen table's row 2 is rgb(255,255,255). Turning on frozen columns removes the page's striping from the whole table. The same rule paints over a page's `tfoot` background (litedown: `thead, tfoot { background: whitesmoke }`). Row 11's claim that "any stripe or row colour wins" is false, and so is the R comment at lines 203-205.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** R/chf_lt.R:208-210 (row 10) — `background-color: inherit` on a frozen cell is specificity (0,3,0) (`:scope.chf-frozen .chf-frz`). It beats every colour given to the cell by class, which is lt's own documented way to colour cells: `lt_style(class = "high") |> lt_css(.high = list(background = "#cfc"))`, the example in `?lt::lt_style`, compiles to `:scope .high`, (0,2,0). Measured with `lt_style(columns = 1, class = "high")` and `lt_css(.high = list(background = "rgb(204,255,204)"))`: the control's cell is rgb(204,255,204), and the frozen cell is rgb(255,255,255). The colour is lost in the frozen column only. A page's cell rule loses the same way: with `td { background: rgb(240,240,240) }`, the frozen cell is white while cell 6 of the same row is grey. Row 10 covers only lt's inline cell colour.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** inst/chf_lt/chf_lt.js:47-62 and :113 (row 9) — `behind()` assumes the colour behind the table is the first opaque `background-color` among the wrapper's parent and its ancestors, laid over a hard-coded white. Four live cases contradict it, all measured:
  1. `:root { color-scheme: dark }` with no background set: the canvas is dark and every element's background is transparent, so `--chf-bg` is rgb(255,255,255) and the text colour is rgb(255,255,255). Every body row of the frozen table is white text on white. The control table shows the dark canvas. This is the case the `prefers-color-scheme` listener exists for, on a page that uses `color-scheme: light dark` and no explicit background.
  2. `body { background: oklch(0.25 0.02 250) }`: Chrome reports `oklch(...)`, which the `rgba?\(` regex cannot read, so the layer is skipped and `--chf-bg` is white.
  3. `body { background: linear-gradient(...) }`: `background-color` is transparent, so `--chf-bg` is white.
  4. A colour on the wrapper itself (`lt_css("&" = list(backgroundColor = "rgb(255,250,230)"))`, and lt's docs say `&` is the wrapper) or on the table: the walk starts above the wrapper, so every row of the frozen table is painted white over the wrapper's cream. The control shows the cream.

  Read: the fallback colour should be the page's Canvas, every colour form must be parsed, and the walk should start at the table or `tbody`, which chef gives no colour of its own.
  - **Rule:** code-check.md "A guard that fails toward pass" (its "Defaults and normalisers" paragraph: a fallback that fires when an input is missing proceeds on a choice no rule made) ; code-check.md "A proxy is not the property"

- **[severity: bug]** R/chf_lt.R:208-209 with :218 (rows 10 and 11) — A frozen cell takes its row's colour even when that colour is translucent, so it no longer hides what scrolls under it. Measured with `lt_style(rows = 2, bg = "rgba(255,0,0,0.2)")`: the frozen cell's computed background is rgba(255, 0, 0, 0.2). A page stripe in rgba (Bootstrap 4's `rgba(0,0,0,.05)` stripe is the common shape) that outranks chef's row rule does the same. The R comment at lines 201-202 says a frozen cell "must hide what scrolls under it, with the colour it shows anyway", and no row of the enumeration says that colour is opaque.
  - **Rule:** none

- **[severity: fragile]** tests/testthat/test-chf_lt.R `same_bg_js()` (added in dc75af3), used by the night-theme test and the `data-bs-theme` test — Its reference is the colour behind cell 6 of the same row. That cell is transparent, so its colour is the row's, which comes from chef's own row rule whenever that rule wins. The check passes with the stripe defect above present: in the stripes probe the frozen cell and the row behind cell 6 are both rgb(255,255,255), and `same_bg_js()` returns true while the page's stripe is gone. Its `bg()` helper also falls back to white, the same default as `behind()`, so it cannot see case 1 above. The night-theme test passes only because gitbook's row rules happen to outrank chef's. The `data-bs-theme` test's `--chf-bg === rgb(20,20,20)` assertion stands on its own. The reference should be a table without frozen columns on the same page, as the probes use.
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** inst/chf_lt/chf_lt.js:75-87 and :126-129 (rows 5 and 7) — No row covers this: `split()` counts a cell that lt's column menu has hidden (`hidden`, `display: none`) as a column. Measured with `lt_interactive(hide = TRUE)` and the first column unchecked in the menu: with `cols_freeze_left = 3`, only 2 visible columns stay put when the box scrolls, and the 4th visible column moves (lefts 24, 82, 143, 219 become 24, 82, 63, 139). Whether "the first k columns" should count hidden ones is a design choice. The enumeration should record it either way, since the script reads `row.cells` as if every cell is drawn.
  - **Rule:** none

No private references in the lines the branch adds: a grep of the diff for hosts, home paths, private repo names and client terms found only public names (staticimports, fpr, yihui/lt).

## Does the enumeration stand?

No. Rows 1-8 and 12-20 hold against the code and lt 0.5.32's markup: lt.js 625-646, 644/680/682, 709, 774, 779-780, 824 and lt-interactive.js 397, 446, 930, 1523 read as the rows cite. Three rows are false as written:

- Row 9: the walk starts above the wrapper, reads only `rgb()`/`rgba()` `background-color`, and falls back to a fixed white.
- Row 10: only an inline cell colour wins. A class-based colour, lt's documented route, loses, and so does a page's cell rule.
- Row 11: the rule's specificity is (0,1,2) plus scope proximity, so low-specificity page stripes lose on every row.

Two assumptions have no row: that a row's colour is opaque, and that every cell in `row.cells` is drawn (lt's column menu hides cells).

All five are the round-3 mechanism again: a fact about the page as drawn, fixed in advance. Here the facts are white as the canvas, an rgb serialisation, the parent as the backdrop, and every cell displayed. dc75af3's fix moves painting to CSS, and the CSS is correct for lt's inline colours. But the zero-specificity premise behind it does not hold inside lt's `@scope{:scope{}}`.
