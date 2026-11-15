# Findings — DT's filter slider breaks on a fractional column when OutDec is a comma (#19)

## Issue context

## What

`chf_dt()` always sets `filter = "top"`. For a numeric column with fractional values, DT 0.34.0 writes the slider's bounds as htmltools attributes, and htmltools formats them with `as.character()`, which follows the session's `OutDec`:

```r
options(OutDec = ",")
h <- DT::datatable(data.frame(a = c(1.25, 10.5)), filter = "top")$x$filterHTML
regmatches(h, gregexpr('data-(min|max)="[^"]*"', h))[[1]]
#> [1] "data-min=\"1,25\"" "data-max=\"10,5\""
```

DT's `htmlwidgets/datatables.js` reads them with `+$x.data('min')` (line 562 in 0.34.0), and `+"1,25"` is `NaN`. Reading the source suggests the bundled noUiSlider then throws ("'range' value isn't numeric") while it builds the filter row. That has not been seen in a browser yet.

Whole numbers and a default session (`OutDec = "."`) are unaffected. The defect is in DT, not chef. #18 has the same cause in `chf_kable()`, through kableExtra.

## Done when

- [ ] Confirmed in a browser: a `chf_dt()` table with a fractional column, rendered under `OutDec = ","`, with the console error or its absence recorded
- [ ] The DT report drafted, per the upstream rules (fork issue labelled `upstream-draft`, then a short upstream issue offering a pull request), and sent only with the owner's approval
- [ ] chef's choice recorded here: wait for DT's fix, or pin `OutDec` around `DT::datatable()` in `chf_dt()` until it lands


## Browser confirmation (Phase 1, 2026-11-15 22:20 UTC)

`research/table-engine/probe_dt_outdec.R source` at 12f3394 (code identical to 7f4a5ed), DT 0.34.0,
Chrome 157.0.8103.78 headless through chromote 0.5.1. Table: a fractional, a whole-number and a
Date column, `chf_dt(tab, cols_freeze_left = 0)`, saved with `htmlwidgets::saveWidget()`.

| OutDec | bounds written | sliders built | exception |
|---|---|---|---|
| `.` | `1.25`/`10.5`, `1`/`10`, ms dates | 3 (ranges `125..1050`, `1..10`, dates) | none |
| `,` | `1,25`/`10,5`, `1`/`10`, ms dates | **0** | `Uncaught Error: noUiSlider: 'range' value isn't numeric.` |

So the issue's reading of the source was right, and the damage is wider than the fractional
column: the throw happens in the loop that builds the filter row, so no column gets a slider, the
whole-number and Date columns included. The rows still render (3 of 3). Nothing is logged as a
console error; the failure is an uncaught exception only.

Probe wrong turn: the first capture callback assumed fields of the CDP message and itself errored
(`$ operator is invalid for atomic vectors`), which hid the exception; it now keeps the message as
JSON and trims it to its text.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| probe `rbind()` of old rows without the new `scipen` column errored after printing, so two runs wrote nothing (hidden by a `grep` on the output) | fill missing columns with NA before binding; print the rows written; re-ran base from a worktree of 6d2a2cf |
| `gh repo fork --org NewGraphEnvironment` HTTP 422 (a user account) | plain `gh repo fork`, logged in as that account |
| probe callback `$ operator is invalid for atomic vectors` hid the page exception | read the CDP message through `jsonlite::toJSON()`, assume no field |

## Phase 2: tests on the unfixed code (2026-11-15)

`test-chf_dt.R` at 65478da plus the new tests: the two bounds tests fail (1 and 2 expectations:
`1,25`/`10,5`, and under scipen -5 every bound carries a comma); the restore and caller-settings
tests pass, since base has no pin. They are proved by mutants in Phase 3.

`scipen` measured (DT 0.34.0, R 4.5.2): under scipen -5, `1.25` is written `1.25e+00`; under 10,
`1e+05` is written `100000`. JS `+"1.25e+00"` is 1.25, so scipen alone breaks nothing; with a comma
OutDec and a negative scipen, whole-number and Date bounds break too (`1,5e+05`,
`1,7040672e+12`). Only `OutDec` is pinned.

Everything a comma OutDec changes in a plain `DT::datatable(filter = "top")` widget, by
`all.equal()` of the two widgets: `filterHTML`, stored in `x`, `preRenderHook`'s environment and its
`params`. The cells (`x$data`) are the same and are serialised at print time.

## Phase 3: the pin (2026-11-15)

What runs under the pin, `OutDec = "."` only, inside `dt()`:
- `DT::datatable()` itself. Of a plain widget's output, the comma changed only `filterHTML`
  (Phase 2 `all.equal()`), so the pin changes the slider bounds.
- Caller values DT formats with `as.character()`: a numeric `colnames` (`tableHeader()` ->
  `<th>`) and a numeric `caption`. Pinned, `1,5` is written `1.5`. Reproduced on base with
  `colnames = c(1.5, 2), caption = 2.5` -> `<th>1,5</th>`, `2,5`. Named in the code comment.
- Not under it: `dat`, the options list and every `...` argument, forced before it (`force(dat)`,
  `opts` built first, `list(...)`), and the cells, serialised at print time.

Verification at the fix (before commit): full suite `NOT_CRAN=true devtools::test()` 225 passed, 0
failed, 1 skip (the existing tall-row render test). `lintr::lint_package()` 0 lints on base
(7f4a5ed, worktree) and branch; the probe script lints clean.

Mutants, each in a worktree of 6d2a2cf with the fixed `chf_dt.R` and one part removed:

| mutant | red test |
|---|---|
| no pin | both bounds tests |
| `options(old)` after the call, not `on.exit()` | OutDec restored after an error |
| no `force(dat)` | data and `...` in the caller's OutDec (the `x$data` assertion) |
| no `list(...)` | data and `...` in the caller's OutDec (the `colnames` assertion) |

Browser probe on the unfixed code at 6d2a2cf, now with a comma plus `scipen = -5` case: 3 / 0 / 0
sliders, the two comma pages throwing `noUiSlider: 'range' value isn't numeric.`

Browser probe on the fix at 66d7108 (Chrome 157, DT 0.34.0): `.`, `,` and `,` with scipen -5 each
build 3 sliders with ranges `125..1050`, `1..10` and the dates, and throw nothing.
`results_dt_outdec.csv` holds 12f3394 (Phase 1, scipen not recorded), 6d2a2cf (3 / 0 / 0) and
66d7108 (3 / 3 / 3).

## Phase 4: the DT report, drafted (2026-11-15)

- Homework in soul `research/upstream-projects.md` (`rstudio/DT`, soul d5de3c0): Yihui Xie main
  author; issue template demands reprex, `xfun::session_info('DT')`, dev-version try and three
  boxes; CONTRIBUTING asks a signed contributor agreement for significant changes; no AI policy,
  no Claude co-authored commit; ~207 open items; `#515`/`#516` (2018) fixed the same class.
- `NewGraphEnvironment` is a user account, not an org: `gh repo fork --org NewGraphEnvironment`
  fails with HTTP 422; a plain `gh repo fork` (gh is logged in as that account) made
  `NewGraphEnvironment/DT`. Issues were off on the fork; turned on, label `upstream-draft` added.
- Fix on fork branch `slider-bounds-outdec` (e51d349, from upstream `main` 6f957f3):
  `columnFilterRow()` writes `data-min`/`data-max` with `sprintf('%.15g', ...)`. testit test
  under `OutDec = ","`, `scipen = -5`: fails 4 assertions on `main`, passes on the branch; the
  rest of DT's testit suite passes (`pkgload::load_all(); testit::test_pkg("DT", "tests/testit")`).
- Draft: fork issue NewGraphEnvironment/DT#1, in a fenced block so nothing in it links or pings.
  Not sent.

## Code-check round 1 (2026-11-15, reviewer spawned 22:27 UTC; `review-round1.md`)

- **DT fork, bug, fixed (f01d97b):** `sprintf('%.15g', p$min)` does not dispatch on class, so a
  `bit64::integer64` column's bounds were written from its storage bits. Reproduced:
  `4.94065645841247e-323` without the fix, `3`/`10` with `as.numeric()` first (OutDec ","). Not
  covered by a DT test: bit64 is not in DT's Suggests; checked by the one-off probe both ways.
- **Probe, fragile, fixed:** with no CSV, `prev` stayed `NULL` and `fill(NULL)` wrote an NA row.
  Now starts from `res[0, ]`; a two-pass stand-in run writes 1 row each pass.
- **Comment scope:** a number in a caller's `container` tag is also formatted by DT under the pin;
  the code comment and research block now say so.

## Code-check round 2 (2026-11-15, reviewer spawned 22:32 UTC; `review-round2.md`)

All three reproduced; two sit inside round 1's fixes, so the loop now ends on an enumeration.

- **DT fork, bug inside round 1's fix:** `sprintf('%.15g')` cut a 16-digit whole number
  (`1234567890123456` -> `1.23456789012346e+15`, above the column's minimum), and
  `as.numeric()` did the same to integer64. **Mechanism:** each fix *replaced* `as.character()`
  with another formatter, and each replacement dropped a property `as.character()` had (class
  dispatch, then exact digits). Fixed at the mechanism (4a3daa4): keep `as.character()` and turn
  `OutDec`'s mark back into a point (`num()`), so the digits are upstream's exactly. integer64
  `9007199254740993` is written in full.
- **DT fork, fragile:** the slider box's `opacity` was written `0,5` under a comma (CSS drops it).
  Now through `num()` too.
- **Probe, fragile inside round 1's fix:** a zero-row `prev` with a column to add raised
  "replacement has 1 row, data has 0". `rep(NA, nrow(x))`.

Fork test rewritten (the `sprintf` version asserted `100000` under scipen -5, which
`as.character()` writes `1e+05`, read fine by JS): exact strings at scipen 0, including 16 digits
and the opacity; no comma and correct values at scipen -5. My first version leaked `scipen = -5`
into the later test files (`op` saved only OutDec), which showed as 6 failures elsewhere; `op` now
saves both. Fixed: DT suite all pass; upstream `main`: 4 assertions fail.

### Enumeration (ends the loop)

- **DT, every value the filter row writes into HTML** (`columnFilterRow()`, `columnFilters()`,
  by grep of `paste0|sprintf|data-|style|toJSON|as.character`): 3 numbers from R values,
  `opacity`, `data-min`, `data-max`, all through `num()`; `data-scale` is an R integer
  (`i = 0L`, `+ 1L`), which as.character() writes with no decimal mark; `data-options` is JSON of
  strings; `data-type` is a string; the rest are literals. Nothing above its source.
- **Probe, every starting state of the CSV** (the script's own merge lines, eval'd over stand-in
  frames): no file; other rows with fewer or the same columns; only this run's rows with fewer or
  the same columns; an empty file; mixed rows. 7 of 7 write the expected rows, none all-NA. The
  round-1 line fails "only this run's rows, fewer cols" with the reviewer's error.

## Code-check round 3 (2026-11-15, reviewer spawned 22:40 UTC; `review-round3.md`)

- **Probe, bug, on an axis the round-2 enumeration did not cover (values, not shapes):**
  `read.csv()` turned a column of `""` into logical `NA` and the merge wrote it back, so a
  measured "no console error" read `NA` ("not recorded"). Reproduced in the committed CSV: rows
  for 12f3394 and 6d2a2cf had `console_errors` `NA`. Fixed: read back with
  `colClasses = "character"`. The CSV was rebuilt from runs, not edited: 65478da's file (the
  12f3394 rows, written before any merge), then the fixed probe run in worktrees of 6d2a2cf and
  66d7108. Same verdicts as before (3/0/0 unfixed, 3/3/3 fixed), every `console_errors` `""`.
- **Mechanism (reviewer's, accepted over mine):** each fix was checked against the inputs its
  symptom showed, not everything the code receives (code-check.md "A fixture that cannot reach
  the failure mode"): doubles of 15 digits on the DT side; row and column shapes on the probe
  side, never the values a read-back returns.
- **Reviewer's 16-place walk, verdicts kept:** clean except the finding above. Not filed:
  `OutDec = ""` (R warns it will become an error) makes the fork's `num()` fail with a
  zero-length pattern where upstream wrote `125`; an integer64 `font_size` in `chf_css_size()`
  (predates the branch); a caller's fractional `width` written at print time outside the pin;
  upstream's own 15-digit cut under a negative scipen and in `doGlobalSearch()`.

### Enumeration, value axis (ends the loop with the round-2 enumeration)

The script's own merge lines run twice over the real CSV with a new run label: every earlier
cell comes back identical (2 `NA` cells, the unrecorded scipen, and 16 `""` cells, before and
after). With the old `read.csv(stringsAsFactors = FALSE)` the same run gives 10 `NA` and 8 `""`.
The 7 row-state cases still pass.
