# Progress — chf_kable(): a fractional font size follows OutDec, so 10.5 reaches the CSS as "10,5px" (#18)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user
- Created branch `18-chf-kable-a-fractional-font-size-follows` off origin/scaffold
- Scaffolded PWF baseline from issue #18 with approved phases
- Next: start Phase 1
- Phase 1: added "a fractional size is written the same whatever OutDec and digits say" to
  `test-chf_kable.R`. On the unfixed code (`NOT_CRAN=true`, `devtools::test(filter = "chf_kable")`)
  it fails all 3 assertions (`font = 10.5`, `font = 12.75`, `chef.font_paged = 10.5`); every
  other chf_kable test passes, 1 skip.
- Phase 2: numeric `font` formatted with `sprintf("%.15g", font)` + `"px"` before `kable_styling()`.
  Issue reprex now writes `font-size: 10.5px;` (was `10,5px`); `format = "pipe"` too.
- Plan review (`review-plan.md`) found a Blocker, reproduced: the plain fix errors on a caller's
  `format = "latex"`, which works on the unfixed code. Guarded on `attr(out, "format")`, with a test;
  an in-session mutant without the guard errors as reported, so the test fires.
- Restore-the-bug for the OutDec test: the Phase 1 run was against the unfixed line and failed 3/3.
- Full suite (`NOT_CRAN=true devtools::test()`): 206 passed, 0 failed, 0 errors, 1 skip (an existing
  render test). lintr: no lints on either touched file. `document()`: no changes.
