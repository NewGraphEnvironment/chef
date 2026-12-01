## Outcome

DT, `chf_dt()`'s engine, is maintenance-only, so #75 measured lt (yihui/lt, 0.5.32) as its successor and as a print engine, in the #1 harness plus six new probes. For the web book and Shiny, lt does what was measured of `chf_dt()`: sliders, filtering and the filtered CSV hold under a comma `OutDec` (with xfun >= 0.63), Shiny draws and filters, and frozen columns take 4 CSS rules and a 16-line script. The caption has to be written by chef beside the table, as for DT. The web switch is #76. In print, lt prints the long table as cleanly as kableExtra's best run (14 pages, every row), but only under four rules: no scroll box, chef's narrow cell spacing, rows kept whole, and care for a row taller than a page. chef's paged.js handlers were never run on lt's markup, so print stays on kableExtra. What was learned: lt's print hangs came from its own stylesheet (5 px cell padding, and 4 px header-cell borders beside its table rule), the width hang chef already knew from Bootstrap. The durable verdict is in `research/table-engine.md`, "lt as the engine".

## Measurement

- **lt as shipped:** 106–110 of 120 rows lost in print. Its wrapper's `overflow-x: auto` clips the table, as a scroll box does.
- **Visible, with lt's own spacing:**
  - timed out at 13 columns, at 9 pt and at 6.75 pt with rows kept whole;
  - printed at 9 columns (31–32 pages, 14–21 rows split).
- **With chef's print spacing (`pad=1`), 6.75 pt, 13 columns, rows kept whole, caption beside the table:** 14 pages in 3.1 s, with 0 rows missing, the header on 10/10 table pages, 0 rows split and 0 words past the margin. At 9 pt and 13 columns it still timed out.
- **Hang bisection:**
  - removing lt.css made the page print (18 pages);
  - its 5 px cell padding alone hangs it;
  - with 1 px padding, the header borders hang it beside `.lt-table`'s rule, and either alone prints.
- **Other print probes:**
  - 120 rows are in the DOM before paged.js starts;
  - a tall row kept whole hangs at 2 and 6 repeats, as kableExtra does;
  - lt's caption via `lt_header()` prints its label raw;
  - baking with `tidy = TRUE` printed the markup as a code block (dropped).
- **Web:**
  - identical results under `.`, `,` and `,` with `scipen = -5`: 4 sliders, a filter leaving 1 row, a CSV of that row, 11 px type;
  - slider bounds snap outward to the step (1.25 shows as 1.2);
  - Shiny draws and filters under both decimal marks.
- **Frozen columns:**
  - shift 0 px with `position: sticky !important`;
  - fixed offsets left 25–112 px gaps and a 44–55 px overlap after a resize drag;
  - offsets from measured widths (ResizeObserver) left 0 gaps, also after a resize.

Wrong turns kept in findings.md:
- the tidy "success" that was code-block text;
- a first frozen-column run that froze no header cells, because lt's resize rule won;
- a fix for the plan review's B2 that only narrowed it;
- five code-check rounds, each finding research claims wider than their evidence.

## Evidence

- `research/table-engine/results.csv`, `checks.csv` (rows with engine `lt*`)
- `research/table-engine/results_lt_*.csv`
- `research/table-engine/out/lt*.pdf`

Closed by: the pull request for branch 75-evaluate-lt-as-a-table-engine-print-firs
