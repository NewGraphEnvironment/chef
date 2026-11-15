## Outcome

`chf_dt()` lost every filter slider when the session's decimal mark was a comma. DT 0.34.0
writes each numeric column's slider bounds into the filter row's HTML through htmltools, which
formats them with `as.character()`, and that follows `OutDec`, so `1.25` was written `1,25`.
DT's JavaScript read `NaN`, noUiSlider threw `'range' value isn't numeric`, and the throw
stopped the whole filter row: no column got a slider, whole-number and Date columns included,
though the rows still showed. The issue had read this from the source. A chromote probe
confirmed it in Chrome. The owner chose to pin `OutDec = "."` while `DT::datatable()` runs, as
#18 did for kableExtra, rather than wait for DT or install from a fork. The plan review found
that `dat` and the option values were lazy and would have been evaluated under the pin, so
`chf_dt()` now forces the data, the options and every argument in `...` first. `scipen` is not
pinned, because the browser reads e-notation. The DT report is drafted, not sent: the fix and a
testit test are on our fork, and the draft is in its issue 1. Code-check took three rounds, and
two of its findings sat inside the previous round's fixes, all in the fork or the probe. Swapping
`as.character()` for `sprintf()` first read an integer64's raw bits, then cut 16-digit numbers to
15 digits. The probe's CSV merge lost rows when it started empty, then turned measured `""` into
`NA`. The reviewer's account of the cause held up: each fix had been checked only against the
inputs its symptom showed. The fork now keeps `as.character()` and changes only the decimal mark.
The durable facts are in `research/table-engine.md` (the `chf_dt()` block revised 2026-11-15)
and in soul's `research/upstream-projects.md` (`rstudio/DT`).

## Measurement

- Chrome 157, DT 0.34.0, chromote 0.5.1, `research/table-engine/probe_dt_outdec.R`: sliders
  built for `.` / `,` / `,` with `scipen = -5`. Unfixed code (6d2a2cf): 3 / 0 / 0, with the two
  comma pages throwing. Fixed (66d7108): 3 / 3 / 3, with nothing thrown. Nothing was logged as a
  console error in any run. The failure is an uncaught exception only.
- Of a plain widget's output, a comma `OutDec` changes only `filterHTML`, by `all.equal()`. So
  the pin changes the bounds, plus a number in `colnames`, `caption` or a `container`, which DT
  formats itself. Cells are written at print time, outside the pin.
- `scipen = -5` writes `1.25e+00`, which JavaScript reads. With a comma it writes `1,5e+05` and
  `1,7040672e+12`, which is why whole-number and Date bounds break then too.
- Tests: on the unfixed code the two new bounds tests fail (1 and 2 expectations). Full suite
  on the branch: 225 passed, 0 failed, 1 skip (the existing tall-row render test). Four mutants
  in a worktree each turn a test red: no pin, no `on.exit()`, no `force(dat)`, no `list(...)`.
- DT fork: its new testit assert fails 4 checks on upstream `main` and passes on the branch, and
  the rest of DT's suite passes.
- Wrong turns kept: the probe's first callback errored on the CDP message and hid the exception,
  and two runs printed results but wrote nothing. Round 1's and round 2's fork fixes each lost a
  property of `as.character()`. My first fork test leaked `scipen = -5` into DT's later test
  files, which showed as 6 failures elsewhere.

## Evidence

`research/table-engine/results_dt_outdec.csv` (runs by commit: 12f3394, 6d2a2cf, 66d7108);
`review-*.md` in this directory.

## Owed

- Post the upstream DT issue once the owner approves the draft, then number the pin's comment
  (done 2026-11-15 before the merge: `rstudio/DT#1184`, and the comment in `chf_dt()` names it)
- Close #19 by hand after the merge into `scaffold`

Closed by: PR into `scaffold` (number added at merge)
