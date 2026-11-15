## Outcome

`chf_kable()` wrote a fractional type size in the session's decimal mark: under
`options(OutDec = ",")`, `font = 10.5` reached the CSS as `font-size: 10,5px;`, which a browser
drops without a word. kableExtra 1.4.0 writes a numeric `font_size` with `paste0()`, which follows
`OutDec`. The plan was to format the number as a `"px"` string with `sprintf()`, as
`chf_css_size()` does for `chf_dt()`. That needed a guess at which renderer kableExtra would use,
and two guesses broke a case that worked on the base commit. The plan review found the first:
kableExtra's LaTeX path adds to the size, so a caller's `format = "latex"` errored on `"10px" + 2`.
Code-check rounds 2 and 3, separately, found the second, inside the guard added for the first: a
pipe or markdown table in a LaTeX knit is rebuilt as LaTeX inside `kable_styling()`, after the
guard looked. The landed fix stops guessing. `font` goes to kableExtra unchanged, and `OutDec` is
`"."` only while `kable_styling()` runs, restored on exit. That also fixes `\fontsize{10,5}` in
LaTeX output, which the plan had left out of scope. Round 4 listed everything that runs under the
pin and found no cell re-formatted (`review-round4.md`), which ended the loop. Its one note, that
`scipen` changes the output the same way `OutDec` did, is #22. The kableExtra facts are in
`research/table-engine.md`, in the block revised 2026-11-15.

## Measurement

- Issue reprex (`options(OutDec = ","); chf_kable(data.frame(a = 1), font = 10.5)`), kableExtra
  1.4.0, R 4.5.2: `font-size: 10,5px;` at fb0527c, `font-size: 10.5px;` on the branch.
- The new OutDec test failed 3 of 3 assertions on the unfixed code. Full suite on the branch
  (`NOT_CRAN=true devtools::test()`): 211 passed, 0 failed, 1 skip (an existing render test).
- Mutants in a worktree, each turning a new test red: the format guard (the LaTeX-knit test), no
  `on.exit` restore (the OutDec-restore test), no `OutDec` pin (the OutDec and LaTeX tests).
- Wrong turns, kept: the `sprintf()` fix errored on `format = "latex", font = 10`; the
  `attr(out, "format")` guard errored on `format = "pipe"` or `"markdown"` in a LaTeX knit (4 of 4
  cases), both of which return a table at fb0527c.

## Owed

- Close #18 by hand after the merge into `scaffold`: closing keywords do nothing there

Closed by: PR into `scaffold` (number added at merge)
