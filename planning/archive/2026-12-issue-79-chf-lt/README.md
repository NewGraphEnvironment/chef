## Outcome

`chf_dt()`, built on the maintenance-only DT, is replaced by `chf_lt()` on lt (yihui/lt, from GitHub until lt 0.6 is on CRAN), with `chf_lt_output()` for Shiny. It is a clean break, with no forwarder, since chef has no outside users yet (owner, at the gate). Phase 1 first measured the three gaps #75 left, and all held under both decimal marks: a filter on a text column (an expression box, and a checklist for few values), the CSV download in Shiny (every filtered row, not the page on screen), and centred alignment. `chf_lt()` keeps the old settings by name, passes `...` to `lt::lt()` (refusing a name lt would silently drop, such as `escape`), writes the bookdown-numbered caption in front of the table, and needs no `OutDec` pin, since xfun 0.63 writes the spec with a point.

Frozen columns are chef's own, and were most of the work. Seven code-check rounds each found real defects in them, all one mechanism: a fact about the page as the browser draws it, fixed in advance where it has to be read from the live page. The facts were which cell is column j, whether chef's script ran, what colour lies behind a frozen cell, which rows are columns, and whether the table is on show, scaled or narrow. The design that came out of it: `chf_lt.js` marks the frozen cells row by row, sets their offsets and the colour behind the table on the wrapper, and re-runs on lt's redraws, resizes and page changes. R's `lt_css()` rules only make the marked cells sticky, under a class the script adds last. The colour rules sit in chef's own stylesheet at no specificity, outside lt's `@scope`, so the page's and lt's colours win. The durable record is `research/table-functions.md` (`chf_lt()`) and `research/table-engine.md` ("The web engine after DT").

## Measurement

- The three gaps (lt 0.5.32, Chrome 158, the first 40 rows of the test table, `OutDec` `.` and `,`):
  - text filter: 2 of 2 expected rows kept, and the CSV held 2;
  - checklist: 29 of 29;
  - Shiny CSV: 12 rows unfiltered (not the page of 5) and 1 filtered;
  - alignment: every header and body cell centred.
- Frozen columns in Shiny with `chf_lt_output()`, scrolled 300 px: the free column moved −300 px, the frozen cells 0 px, with gaps of 0 and 0.
- DT's default `chf_caption()` tip ("click a sort arrow before scrolling") does not apply to lt: the last column was in view after scrolling, with no click (#81).
- `R CMD check` at 58d1b84: 0 errors, 0 warnings, 0 notes.
- `devtools::test()`: 181 tests at 9b851d9, and `test-chf_lt.R` alone 31 at 899fba5.
- Each code-check fix was proved by running its new tests against the previous round's code in a worktree. Every one failed there, between 1 and 8 times, and passed on the fix.
- Wrong turns kept: a scrub of a private path first changed nothing, because Perl interpolated `$T`. My first settle check read the offsets before the ResizeObserver caught up. A knit chunk's `scipen = -5` outlived `render()` and broke chromote's own protocol.

## Evidence

`research/table-engine/probe_lt_gaps.R`, `research/table-engine/probe_lt_shiny.R` and `research/table-engine/results_lt_*.csv`.

## Owed

- Update move 8's state cell in `planning/backlog.md` (as `/gh-pr-merge` does for a move).

## Review

Seven rounds. The loop did not reach its stopping rule: rounds 4–6 found defects inside the previous fix, and round 7 found the enumeration incomplete again. After round 6 the owner chose one more round and then the PR, with what remained listed as open. Open: a right-to-left page freezes the wrong side, and the code assumes lt's wrapper is the box that scrolls (`findings.md`, enumeration row 26). Spend: one plan review and seven rounds, eight reviewer agents, against a bound of about five.

Closed by: the pull request for branch 79-backlog-move-8-chf-dt-on-lt
