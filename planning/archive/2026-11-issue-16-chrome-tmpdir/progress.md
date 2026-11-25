# Progress — The PDF render tests leave a Chrome profile in the temp directory (R CMD check NOTE) (#16)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Created branch `16-the-pdf-render-tests-leave-a-chrome-prof` off origin/scaffold
- Scaffolded PWF baseline from issue #16 with approved phases
- Next: start Phase 1
- Probe: macOS Chrome leaves nothing in `$TMPDIR` (findings.md); the red run must be CI's
- Added test "a paged print leaves no Chrome directories in the temp directory"; green on macOS (vacuous there)
- Next: push the test alone in a draft PR, read its CI run red, then the fix
- Fix: `render_chf_kable()` runs `chrome_print()` under `withr::with_envvar(c(TMPDIR = d))`; committed locally, held until CI shows the test red
- `devtools::test()` on 0576fe3 (NOT_CRAN=true, macOS): 101 tests, 0 failed, 0 errors, 1 skipped (chef#13); lintr: no lints in either touched file
- CI run 44174456541 on the test-only commit: the new test red, naming two of the five detritus dirs; pushing the fix
- Plan review (background) delivered: macOS Chrome leaks into the per-user temp dir, so the probe was wrong; verified by listing it. Revised test (own TMPDIR, Linux only) and helper (TMPDIR = tempdir()); findings.md "Correction"
- Code-check round 1: one finding (rewritten test never seen red); proved with throwaway PR #29, run 44176530587 red; closed. CI on aa49ae7 (run 44176130735): detritus OK, Status OK
- Code-check round 3: two findings (unmeasured error-message claim in the helper comment; Chrome-only name filter in the test), both fixed; round 4 next
- Code-check round 4: one finding inside round 3 fix (comment overstated what the check tests); reworded. CI 44178698907 on f212b83 failed at Chrome start (first in history); re-run
- Code-check ended on an enumeration of the 17 comment claims (review-enumeration.md); narrowed the socket cap to Linux
- CI re-run of f212b83 failed again at Chrome start; diagnostic probe PR #30 passed (no stderr); helper now waits 30 s for Chrome
- CI on 5f8f4dc (run 44181197399): Status OK. Code-check round 5: tally miscounted the probe as a same-helper pass; fixed, enumeration addendum closes it
- Archived to planning/archive/2026-11-issue-16-chrome-tmpdir; research/chrome-print-temp-files.md written; next /gh-pr-push
