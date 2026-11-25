# Code-check round 2 (#19)

Reviewer: unnamed subagent, 2026-11-15. Scope: chef branch `19-dt-s-filter-slider-breaks-on-a-fractiona`
against `7f4a5ed`, and the DT fork branch `slider-bounds-outdec`. Round 1's three fixes were reviewed
first.

## Checklist read

- `code-check-r.md`: read "Read-back shape must match write-back shape"; "`data.frame()` recycles a
  scalar against a zero-length column"; "A library call that dispatches on a global option is not a
  pure function"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a
  `tryCatch(error =)` around it never fires". 117 of 121 headings not read.
- `code-check.md`: read the prose of all 14 H3s under `## Mechanisms` (tables and evidence skipped).
  24 of 38 headings not read.
- `code-check-shell.md`: none read (the diff has no shell); 71 not read.
- `code-check-spatial.md`: none read (nothing spatial); 94 not read.

## Findings

- **[severity: bug]** DT fork `R/datatables.R:772-773` (`columnFilterRow()`) — `sprintf('%.15g', ...)`
  keeps 15 significant digits, where the `as.character()` it replaces writes a double that has an
  exact short form in full. On a column of 16-digit whole numbers (an id column, say) the bound
  moves past the data. Measured on the fork with `load_all()`:
  `data.frame(id = c(1234567890123456, 1234567890123999))` writes
  `data-min="1.23456789012346e+15"` (= 1234567890123460, **above** the smallest value) and
  `data-max="1.234567890124e+15"`. Upstream writes `1234567890123456` there.
  `as.character(9007199254740991)` is `"9007199254740991"`; `sprintf("%.15g", ...)` is
  `"9.00719925474099e+15"`. In `datatables.js` (`updateSliderText`/`updateSlider`, ~l. 700, and
  `change`, ~l. 611-629) the filter switches on once either handle moves, and the untouched handle
  then stands at `slider_min()`/`slider_max()`. So the row holding the column's minimum (or maximum,
  when it rounds down) is filtered out though the reader moved only the other handle. The same
  goes for an `integer64` column: round 1's `as.numeric()` fixed the storage bits, but upstream's
  `as.character.integer64` wrote exact digits, and %.15g now rounds 16-digit ids. Nothing is
  thrown; rows go missing from the filtered table. Doubles with 15 or fewer significant digits
  (every fixture in the tests, and ms dates) are unaffected, so the testit assert cannot see this.
  A fix: `sprintf('%.17g', ...)`. It round-trips every double exactly, JavaScript's unary `+` reads
  the same double, and the slider text is formatted from the parsed number, so nothing visible
  changes. Writing `as.character()` and then swapping `getOption('OutDec')` for `.` would keep
  upstream's exact output, `integer64` included. Chef itself is not affected: it runs upstream DT,
  whose `as.character()` under the pin is exact.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/table-engine/probe_dt_outdec.R:91-99` — the zero-row case round 1
  fixed for "no CSV" comes back one step later. When the CSV exists and every row in it has this
  run's `from` (re-running the same source and commit, or `installed` again), the filter
  `prev[!prev$from %in% from, , drop = FALSE]` leaves `prev` with zero rows. If this run's
  `res` also has a column the file lacks (how `scipen` got added: the existing CSV's first rows
  have it `NA`), then `fill(prev)` runs `x[<new cols>] <- NA` on a 0-row frame, and that raises
  `replacement has 1 row, data has 0`. So the script stops after the Chrome runs, without writing
  the CSV. Reproduced with the script's own tail on a one-column stand-in file. Nothing on disk is
  lost (the old CSV is untouched and `print(t(res))` has already run), but the run's results are
  not recorded. A fix: `x[setdiff(cols, names(x))] <- rep(NA, nrow(x))` inside `fill()`, or
  `if (nrow(x)) ... else` around the assignment.
  - **Rule:** code-check-r.md "`data.frame()` recycles a scalar against a zero-length column"

- **[severity: fragile]** DT fork `R/datatables.R:766` — the slider's own wrapper `div`, one line above
  the fixed bounds, still writes `paste0('... opacity: ', options$opacity)`, which follows `OutDec`.
  Measured on the fork: `filter = list(position = 'top', opacity = 0.5)` under `OutDec = ","` writes
  `opacity: 0,5`, which CSS drops, so the filter shows fully opaque. Cosmetic, and chef cannot reach
  it, because `chf_dt()` fixes `filter = "top"` and its pin covers it anyway. It is the same defect
  in the same element, though, so the fork branch and the upstream draft, which say the filter row
  is written with a point whatever `OutDec` is, cover it only in part.
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

## Checked and clean

- `R/chf_dt.R`: `force(dat)` and `list(...)` force every promise before `options(OutDec = ".")`.
  `on.exit` restores on the error path (the double-`options` match error is raised at the
  `DT::datatable()` call, after the pin). `datatable()` itself formats no data cells:
  `as.data.frame()`, `boxListColumnAtomicScalars()`, and jsonlite at print time. Round 1's
  comment claim (bounds, plus numbers in `colnames`, `caption` and a `container` given in `...`)
  agrees with what `datatable()` turns into a string under the pin. `width`/`height` are
  formatted by htmlwidgets at print time, outside the pin, which is unchanged from before.
- `tests/testthat/test-chf_dt.R`: 24 expectations, 0 failed, 0 errors, in a detached worktree
  (`NOT_CRAN=true`, `test_file`). `withr` is in Suggests.
- Probe round-1 fix (no CSV): `res[0, ]` has `res`'s columns, so `fill()` adds none and the zero-row
  assignment is not reached. CSV read-back keeps `outdec` `"."`/`","` as character, and old `NA`
  columns rbind with character.
- DT fork `as.numeric()`: a Date or POSIXct reaches it already in milliseconds. `data-scale` is an
  integer of at most 15, so neither `OutDec` nor `scipen` changes it.
