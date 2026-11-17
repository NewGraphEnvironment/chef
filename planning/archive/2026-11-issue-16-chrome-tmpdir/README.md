## Outcome

R CMD check on CI reported a "detritus in the temp directory" NOTE because headless Chrome,
killed by `pagedown::chrome_print()`, left `com.google.Chrome.*` directories in `$TMPDIR`. The
paged render helper now runs `chrome_print()` with `TMPDIR = tempdir()`, which the check skips
and R deletes at exit, and a new test gives a render its own `$TMPDIR` and asserts it stays
empty (Linux only). The issue's first idea, another `--user-data-dir`, would have changed
nothing: pagedown already passes one, and the leak is Chrome's scratch dirs, not the profile.
What was learned is in [research/chrome-print-temp-files.md](../../../research/chrome-print-temp-files.md).

## Measurement

- CI before: `Status: 1 NOTE`, three `com.google.Chrome.*` dirs (run 43785757408). After:
  `checking for detritus in the temp directory ... OK`, `Status: OK`,
  `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 329 ]` (runs 44176130735, 44181197399).
- The test is red without the fix: first version, run 44174456541; the rewritten version, run
  44176530587 on throwaway chef PR #29.
- Wrong turn, kept: a macOS probe with a fresh `$TMPDIR` found nothing and was read as "macOS
  Chrome leaks nothing". The Plan review pointed at the per-user temp dir, which held a new
  singleton dir per print (452 in all): macOS Chrome ignores `$TMPDIR`. The first test, which
  snapshotted the session's `$TMPDIR`, would have failed for the owner in RStudio; it was
  rewritten before review.
- Open: with `TMPDIR = tempdir()`, two CI attempts of f212b83 stopped at "Cannot find headless
  Chrome after 20 attempts" (run 44178698907) while one run of the same helper passed. A
  diagnostic probe that logged Chrome's stderr (chef PR #30) passed, so no cause was captured.
  The helper now waits 30 s instead of 10 s.
- Code-check: five rounds and an enumeration of all 22 comment claims (`review-round*.md`,
  `review-enumeration.md`); every finding after round 1 was a comment claiming more than was
  measured.

## Evidence

CI runs on chef PRs #28, #29 and #30 (ids above); probe notes in `findings.md`.

Closed by: chef PR #28
