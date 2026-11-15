# Code-check round 1: branch 19-dt-s-filter-slider-breaks-on-a-fractiona (+ DT fork slider-bounds-outdec)

## Checklist read

- code-check-r.md (read by heading): read "A library call that dispatches on a global option is
  not a pure function", "Verify a float-formatting fix in its consumer, not through
  `as.numeric()`", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words...",
  "Read-back shape must match write-back shape", "`expect_gt()` and friends take no `info`
  argument", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising...". Index
  lines only for the rest (about 140 not read in full; their index lines name no tool or shape
  this diff uses beyond those, apart from `on.exit()` at top level and `tempfile()`, which the
  index line settles: the probe's `on.exit()` sits inside a function, and its tempdir paths are
  never printed in an error).
- code-check-shell.md: no section read (the diff has no shell; index scanned, about 100 not read).
- code-check-spatial.md: no section read (nothing spatial; index scanned).
- code-check.md: prose of all 14 H3s under `## Mechanisms`, tables and evidence skipped (the first
  five in full; the remaining nine from their opening paragraphs). No other section read in full.

## Findings

- **[severity: bug]** DT fork `R/datatables.R:770` (`columnFilterRow()`) — `sprintf('%.15g', p$min)`
  is not generic, so a `bit64::integer64` column (what RPostgres and other DBI drivers return for
  a `bigint`, a `COUNT(*)` for one) gets its raw storage bits written as the bounds. `is.numeric()`
  is TRUE for integer64, so `columnFilters()` gives it a slider, and `min()`/`max()` keep the class.
  Measured on R 4.5.2: for `as.integer64(c(5, 10, 3))` the unfixed DT 0.34.0 writes
  `data-min="3" data-max="10"` (htmltools' `as.character()` dispatches to `as.character.integer64`),
  while the fork's `columnFilterRow()` (sourced from the branch into DT's namespace) writes
  `data-min="1.48219693752374e-323" data-max="4.94065645841247e-323"`. The browser reads those as
  numbers, so nothing throws: the slider is built over a range of ~0, and moving it filters out
  every row. A regression the fix introduces in a case the old code handled, and it would ship
  upstream. `sprintf('%.15g', as.numeric(p$min))` (same for `max`) keeps the decimal point and
  restores the value. chef's pin is unaffected (it still goes through `as.character()`).
  - **Rule:** none

- **[severity: fragile]** `research/table-engine/probe_dt_outdec.R:89-97` — on a first run (no
  `results_dt_outdec.csv`), `prev` is `NULL`; `NULL[..., , drop = FALSE]` stays `NULL`, and
  `fill(NULL)` turns it into a named logical vector of `NA`s, so `rbind(fill(prev), fill(res))`
  writes an all-`NA` first row into the CSV, and `nrow(prev) + nrow(res)` is `numeric(0)`, so the
  message reads `wrote  rows to`. Reproduced with the same lines on a stand-in frame. The committed
  CSV exists, so it bites only when the file is deleted or the script is copied for a new probe.
  Guard with `if (is.null(prev)) res else rbind(...)`, or start `prev` as `res[0, ]`.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

## Checked and clean

- `R/chf_dt.R`: `opts` forces `col_align`, `page_length`, `cols_freeze_left` before the pin;
  `force(dat)` and `list(...)` force the caller's promises (including the caption promise built in
  `chf_dt()`), so `DT::datatable()` receives already-evaluated values; the duplicate-`options`
  error is raised at call matching, after the pin, and `on.exit()` restores it (tests confirm).
  Cells are not formatted inside `datatable()` (no escapeData; data kept as a frame, serialized by
  jsonlite at print time), so the "cells written outside" claim holds. A numeric child inside a
  user-supplied `container` tag is also written under the pin (it is `as.character()`ed inside
  `datatable()`), one more case than the comment's "numeric `colnames` or `caption`", but it fails
  toward the point, not toward breakage.
- `tests/testthat/test-chf_dt.R`: ran with `NOT_CRAN=true` and `load_all()`: 24 expectations,
  0 failed, 0 errors, 0 skipped. `expect_true(info =)` is accepted. The data/`...` test
  discriminates: without `force(dat)` or `list(...)` the promises would be evaluated under the pin.
- DT fork `sprintf('%.15g')` versus `as.character()` on doubles: same 15 significant digits, so no
  precision change; `NA`/`Inf` cannot reach it (the disabled branch sets 0/1); integers format fine.
  The testit assert discriminates (unfixed writes `1,25` and `1e+05`).
