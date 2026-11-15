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
- Code-check round 1 (`review-round1.md`): Clean. Rounds 2 and 3 run concurrently, as round 1
  changed nothing. Both found the same Bug inside the LaTeX guard (`review-round2.md`,
  `review-round3.md`): a pipe or markdown table in a LaTeX knit errors at HEAD, works at base.
  Reproduced (4/4 cases). Replaced the guard with `OutDec = "."` around `kable_styling()`
  (round 3's first recommendation, probed in a scratch session first).
- Full suite: 211 passed, 0 failed, 1 skip. lintr clean. Mutants in a worktree: the old guard
  turns the LaTeX-knit test red; dropping `on.exit` turns the OutDec-restore test red; dropping
  the pin turns the OutDec and LaTeX tests red.
- Code-check round 4 (`review-round4.md`): Clean, with an enumeration of everything evaluated
  while `OutDec` is "." (18 items) and after `styled()` (5): no cell is re-formatted on any
  path, and `OutDec` comes back on return, error and `warn = 2`. That enumeration ends the loop.
- Round 4's note, reproduced: `scipen = -5` writes `\fontsize{1.05e+01}` in LaTeX, as on the
  base commit. Filed as #22 rather than widening this branch.
