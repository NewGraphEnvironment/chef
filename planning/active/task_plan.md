# Task: DT's filter slider breaks on a fractional column when OutDec is a comma (#19)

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

## Context

`chf_dt()` always sets `filter = "top"`. For a numeric column DT writes the slider's bounds as
htmltools attributes, and htmltools formats them with `as.character()`, which follows `OutDec`.
Reproduced on this machine (DT 0.34.0, htmltools 0.5.9, R 4.5.2): under `OutDec = ","`,
`data-min="1,25" data-max="10,5"`, while a Date column's bounds are integers (ms) and unaffected.
DT's `htmlwidgets/datatables.js` reads them with `+$x.data('min')`, which gives `NaN`.

DT's `main` (0.34.1.9000, `R/datatables.R` line 767, `columnFilterRow()`) still writes
`tags$div(data-min = p$min, data-max = p$max, ...)`, so this is not fixed there either. DT took
a fix of the same kind in 2018 (`rstudio/DT#515`, PR 516: `sprintf("%f", x)` in `jsValues()`),
which is a good sign for a report. The last DT release was 0.34.0 (2025-09). Soul's
`research/upstream-projects.md` has no DT entry. No `NewGraphEnvironment/DT` fork exists.

#18 met the same cause in `chf_kable()` and fixed it by pinning `OutDec` (with `scipen`, #22)
only while kableExtra styled (`R/chf_kable.R:100-112`). The branch is cut from `origin/scaffold`
(CLAUDE.md), and the PR goes into `scaffold`.

## Decided at the gate

- **chef pins `OutDec = "."` only while `DT::datatable()` runs**, restoring it on exit, as #18
  did for kableExtra (the owner, 2026-11-15, through AskUserQuestion). Not waiting for DT, and
  not a `Remotes:` pin to a fork.
- **The DT report is drafted, not sent** (the owner, 2026-11-15): a fork issue labelled
  `upstream-draft` with the fix on a branch of our fork. Posting to `rstudio/DT` waits for the
  owner's word on the draft.

## Phase 1: Confirm in a browser
- [x] Install `chromote` with `pak` (a probe dependency only, not added to `DESCRIPTION`)
- [x] `research/table-engine/probe_dt_outdec.R`: save `chf_dt()` of a table with a fractional
      column, a whole-number column and a Date column with `htmlwidgets::saveWidget()` under
      `OutDec = "."` and `","`, load each page in headless Chrome through chromote, and record
      the exceptions thrown (`Runtime.exceptionThrown`), the console errors, and whether each
      filter's slider was built (`.noUi-target` count), to `results_dt_outdec.csv`
- [x] Record the result, the error or its absence, in `findings.md`

## Phase 2: Tests that fail on the unfixed code (`tests/testthat/test-chf_dt.R`)
- [x] Under `OutDec = ","` a fractional column's filter bounds are written `1.25` and `10.5`
      (read from `$x$filterHTML`)
- [x] `OutDec` is the caller's again after `chf_dt()` returns
- [x] An argument in `...` is evaluated in the caller's settings, not the pin's:
      `colnames = paste("a", 1.5)` reads `"a 1,5"` under `OutDec = ","`
- [x] Measure whether `scipen` changes the written bounds (as it did for kableExtra in #22); if it
      does, add a test and pin it too, and if not, pin only `OutDec` and say so in the comment.
      *Revised after the plan review:* it does change them (`1.25e+00` under scipen -5), but
      JavaScript's unary `+` reads e-notation, so only `OutDec` is pinned. The question is
      whether the browser reads the bound, not whether the string changed.
- [x] `dat` is evaluated in the caller's settings: `data.frame(x = format(1.5))` stays `"1,5"`
      (review item 1)
- [x] `OutDec` is the caller's again after an error raised under the pin (`options` given twice)
- [x] Under `OutDec = ","` with `scipen = -5`, every bound (fractional, whole-number, Date) parses
      as a number (review item 4)
- [x] Watch the bounds tests fail on the base commit; the restore and caller-settings tests pass
      there (base has no pin) and are proved by mutants instead

## Phase 3: The pin in `chf_dt()` (`R/chf_dt.R`)
- [x] Force `dat`, the option scalars and `...` (`list(...)`, inside `dt()` so the caption
      promise is forced too) before the pin, so the caller's promises are evaluated in the
      caller's settings and then passed on already evaluated
- [x] Wrap the `DT::datatable()` call in `dt()` in `options(OutDec = ".")`, restored with
      `on.exit()`, with a comment saying why and that it comes out when DT writes the bounds
      itself (the upstream item described in words, numbered only after it exists)
- [x] List what runs under the pin (cells go through jsonlite at print time, outside it; the
      caller's arguments were evaluated before it; a numeric `colnames` or `caption` that DT
      itself formats is now written with a point) and record it in `findings.md`
- [x] Re-run the Phase 1 probe on the branch: the comma page builds its sliders with no error,
      with `scipen` negative as well
- [x] `devtools::document()`, `lintr::lint_package()` (compared per file against the base),
      full suite with `NOT_CRAN=true`

## Phase 4: The DT report, drafted
- [ ] Homework for a DT entry in soul's `research/upstream-projects.md`: maintainers, stated
      contribution policy and stance on AI-assisted work, whether a Claude co-authored commit
      has been merged, open-issue load, response pace
- [ ] Fork `rstudio/DT` to `NewGraphEnvironment/DT`; a branch from upstream's `main` that writes
      the slider bounds with a decimal point whatever `OutDec` says, with a test in DT's own
      style; no planning files and no `#N` in its commits
- [ ] A fork issue labelled `upstream-draft`: about 200 words, thanks, the reprex, the options as
      we see them, an offer of the pull request, and a sentence that Claude Code helped
- [ ] Nothing posted to `rstudio/DT`: the draft goes in the final report for the owner

## Phase 5: Record
- [ ] `research/table-engine.md`: a DT block beside the kableExtra one (what DT writes, what the
      browser did, the pin and its scope), with a `Verified:` date, and the README row if needed
- [ ] Revise `research/table-engine.md`'s sentence that the widget is `identical()` to
      `my_dt_table()`'s, no longer true under a comma `OutDec` (review item 8)
- [ ] Edit #19's body: correct "whole numbers are unaffected" (every slider fails, and a
      negative `scipen` breaks whole-number and Date bounds too); tick the browser box with its result, the draft box (drafted, not sent,
      with the fork issue linked), and record the choice under `## Decisions`

## Owed at the end (reported, done after merge)
- [ ] Post the upstream DT issue once the owner approves the draft, then number the pin's comment
- [ ] Close #19 by hand after the merge into `scaffold`

## Validation
- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:
- The bug: the Phase 1 probe shows the comma page's console error, or its absence, in Chrome.
- The fix: the Phase 2 tests fail on `7f4a5ed` and pass on the branch; mutants in a worktree (no
  pin, no `on.exit` restore, no forcing of `...`) each turn a test red; the probe on the branch
  shows the sliders built under a comma `OutDec`.
- The DT branch: DT's own test passes on the fork branch and fails without the change.

