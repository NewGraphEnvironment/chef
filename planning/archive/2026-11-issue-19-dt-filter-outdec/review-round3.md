# Code-check round 3 (#19)

Reviewer: unnamed subagent, 2026-11-15. Scope: chef branch `19-dt-s-filter-slider-breaks-on-a-fractiona`
against `7f4a5ed`, and the DT fork branch `slider-bounds-outdec` at 4a3daa4. Probes run with
`Rscript --vanilla` in the scratchpad (copies of the CSV), R 4.5.2, DT 0.34.0, htmltools 0.5.9.
Nothing in either checkout was edited except this file.

## Checklist read

- `code-check-r.md` (by heading): read "Read-back shape must match write-back shape"; "A library call
  that dispatches on a global option is not a pure function"; "CSV whitespace: `trim_ws` and
  `strip.white` do not do what the name suggests"; "Verify a float-formatting fix in its consumer, not
  through `as.numeric()`"; "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which
  Postgres reads as column names"; "`read.delim()` quotes by default, so a `"` in a field silently
  swallows rows"; "`data.frame()` recycles a scalar against a zero-length column"; "`sub()` takes one
  replacement, not one per element". 113 of 121 not read (index lines only; none names a tool or
  shape this diff uses beyond those, `on.exit()` sits inside functions here).
- `code-check.md`: prose of all 14 H3s under `## Mechanisms` (tables and evidence skipped). 24 of 38
  headings not read.
- `code-check-shell.md`: none read (no shell in the diff); 71 not read.
- `code-check-spatial.md`: none read (nothing spatial); 94 not read.

## Findings

- **[severity: bug]** `research/table-engine/probe_dt_outdec.R:91` (the `read.csv()` of the earlier
  rows) — the CSV round trip is not the identity on values, only on row counts: `read.csv()` infers a
  column whose every field is `""` as logical `NA`, `rbind()` carries that `NA` into the rewritten
  file, and the next read sees `NA` for every row. So a measurement of "no console error" (`""`)
  becomes `NA`, which the script's own comment defines as "the setting was not recorded". It has
  already happened in the committed record: Phase 1's file at 65478da held `console_errors = ""` for
  the 12f3394 rows; in the committed `results_dt_outdec.csv` the 12f3394 and 6d2a2cf rows (5 of 8)
  read `NA`, and only the latest run's 3 rows still hold `""`. Reproduced on a copy: from 65478da's
  file, two simulated runs leave `c(NA, NA, NA, "")`; the next real run turns the 66d7108 rows to
  `NA` too. The same would hit `exceptions` or `slider_ranges` on any day every row holds `""`.
  Fix measured on the same copy: `utils::read.csv(out, stringsAsFactors = FALSE, colClasses =
  "character")` keeps `""` as `""` and an unrecorded `scipen` as `NA` (`c("", "", "", "")`,
  `c(NA, NA, "0", "0")`). Of the 5 rows already written, the two 12f3394 rows can be restored from
  65478da; the three 6d2a2cf rows were never committed with `""` (the CSV has only two commits,
  65478da and d60b7ff, which already reads `NA`), so they need a re-run at 6d2a2cf or a note
  ("Written data outlives the fix").
  - **Rule:** code-check-r.md "Read-back shape must match write-back shape"

## Mechanism

**The shared assumption: each fix was checked over the population its fixture or symptom
showed, not over the population the code receives.** On the DT side the symptom was "slider
bounds of ordinary doubles", so r1's and r2's fixes were checked on doubles of 15 or fewer
significant digits (missing integer64's class dispatch, then 16-digit wholes) and on the bounds
alone (missing `opacity`). On the probe side the fixture was "a CSV that exists and holds other
runs' rows with the same values", so the fixes were checked on row and column shapes (missing
no file, then a zero-row frame needing a column) and never on the values a read-back returns
(missing `""` -> `NA`, above). The parent's DT answer ("each replacement formatter dropped a
property of `as.character()`") explains r1 and the 16-digit cut but not `opacity`; its probe
answer ("empty/NULL earlier rows") is one axis of the CSV round trip, and the enumeration of 7
row/column states could not see the value axis.

Every place it reaches, with a verdict:

DT fork (`columnFilterRow()`'s `num()` and what flows into the filter row):

1. `data-min`/`data-max` from a double, integer, integer64, Date, POSIXct (ms): `num()` keeps
   `as.character()`'s digits and class dispatch, maps only OutDec. **Clean** (integer64 goes
   through `as.character.integer64`, which ignores OutDec).
2. `opacity`: through `num()`. **Clean.**
3. `data-scale`: an R integer; `as.character()` and htmltools write `2`, `15`, `100000` under
   OutDec "," and scipen -5 (measured). **Clean.**
4. `data-options`: `jsonlite::toJSON(as.character(levels))`, strings. **Clean.**
5. `updateFilters()` (shiny.R:501) sends `columnFilters()` as JSON through shiny's `toJSON`, which
   writes `1.25` under OutDec "," (measured). **Clean**, and not in the HTML path.
6. Print time: cells stay numeric (`escapeData()` escapes only character/factor columns) and are
   serialised by jsonlite, OutDec-free (measured). **Clean.**
7. OutDec of more than one character (`"ab"`): R warns but accepts; `as.character(1.25)` is
   `"1ab25"`, `num()` gives `"1.25"`. **Clean.** Regex-special marks: `fixed = TRUE`. **Clean.**
   Multibyte (`"·"`): `"1.25"`. **Clean.**
8. OutDec `""`: R warns ("must be a string of one character"; print says "will become an error")
   but accepts it, and `num()` then raises `zero-length pattern` for every slider, where upstream
   wrote `125` for 1.25 and ran. OutDec `"e"`, `"+"`, `"-"` or a digit: `num()` also rewrites that
   character where `as.character()` wrote it for another purpose (`"1e+20"` -> `"1.+20"`), where
   upstream's `1e+20` parsed. **Not filed:** R itself refuses these settings; one guard
   (`if (nzchar(dec) && dec != '.')`) covers `""` if the upstream PR wants it.
9. Upstream's own `as.character()` 15-digit cut for a double needing 16-17 significant digits
   (a POSIXct with sub-ms fractions, 1577836800123.456 ms -> `1577836800123.46`, above the data):
   unchanged by the fork and by chef's pin. **Outside scope**, as the parent accepted for
   negative scipen.
10. Server-side `doGlobalSearch()` matches typed text against `as.character()` of numeric cells,
    so it follows OutDec. chef's `dom` has no global search box and its docs send Shiny users to
    `server = FALSE`. **Outside scope** (upstream behaviour, not the filter row).

chef:

11. The pin: `opts`, `force(dat)` and `list(...)` before it; `on.exit()` restores; under the
    fixed DT, `num()` reads `getOption('OutDec')` = `"."` and is a no-op. **Clean**, no
    interaction.
12. `chf_css_size()`'s `sprintf("%.15g", x)` (not in this diff): an integer64 `font_size` would be
    written from its bits (`5.43e-323px`, measured), the r1 mechanism. **Not filed:** pre-existing
    and an implausible input.
13. A caller's `width = 600.5` in `...`: htmlwidgets formats it at print time, outside the pin,
    through `htmltools::validateCssUnit()`, which writes `600,5px` under OutDec ",". **Outside
    scope** (not the filter, not DT's code, unchanged by the branch).

Probe (`probe_dt_outdec.R`'s merge):

14. No file, zero rows, fewer/same columns, mixed: the 7 enumerated states. **Clean** (the
    parent's enumeration holds, re-read).
15. Values on read-back: an all-`""` column becomes logical `NA`. **Finding above.**
16. `from` filter: `%in%` on a character column, no NA possible. **Clean.**
