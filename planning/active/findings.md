# Findings — The PDF render tests leave a Chrome profile in the temp directory (R CMD check NOTE) (#16)

## Issue context

**If we do it:** R CMD check in CI drops back to the one known NOTE, so a new NOTE stands out. **If we never do:** every check carries a second NOTE that means nothing, and a real one is easier to miss.

## What

Since `chf_kable()`'s render tests (#7) call `pagedown::chrome_print()`, R CMD check on the CI runner reports:

```
* checking for detritus in the temp directory ... NOTE
Found the following files/directories:
  'com.google.Chrome.<random>'
```

Chrome writes its profile directory into the session temp directory and leaves it there. It does not fail the job, but it adds a second NOTE beside the "No news entries found" one.

## Done when

- [ ] `R CMD check` on CI shows no detritus NOTE. For example, the test helper (`tests/testthat/helper-render.R`, `render_chf_kable()`) could pass `chrome_print()` an `extra_args` user-data directory under the test's own `withr::local_tempdir()`, or remove `com.google.Chrome.*` from `tempdir()` when the test ends. Check whichever is chosen with a CI run.


## Order

Runs in its own worktree beside #26 and #4: it touches `tests/testthat/helper-render.R` only. Land it before #13, which unskips a render test, so every later CI run reads clean.


## Probe: what Chrome leaves in $TMPDIR on macOS (2026-11-17)

`TMPDIR=<fresh 124-char dir> Rscript` running one paged `render_chf_kable()` (5 rows) through
`pagedown::chrome_print()` (pagedown 0.24): the PDF printed, and nothing at all was left in
`$TMPDIR` (R's own `Rtmp*` was removed at exit). So:

- macOS Chrome does not write `com.google.Chrome.*` into `$TMPDIR`; the leak is Linux only.
  The new test cannot go red on this Mac; its red run is CI's (ubuntu-24.04).
- Chrome started with `$TMPDIR` and its user-data dir under a 124-character path, so the
  socket-path risk does not bite on macOS. Linux is checked by the CI run itself.
- No Linux Chrome locally: Docker here is aarch64 (`rocker/r-ver:4.5.2`), and Google Chrome
  ships no Linux arm64 build.

CI evidence of the leak, run 43785757408 (PR #27): `com.google.Chrome.ZRqXHH`,
`com.google.Chrome.chrome_chrome_url_fetcher_.ngX0I7`, `com.google.Chrome.oxPspo`.

## The test goes red on CI without the fix (2026-11-17)

Run 44174456541, commit 5906316 (test only), ubuntu-24.04: `test-chf_kable.R:510` failed with
`com.google.Chrome.HKyT45` and `com.google.Chrome.chrome_chrome_url_fetcher_.q4yrOn`, and
the detritus NOTE listed those two among five (`Status: 1 ERROR, 1 NOTE`). So the test reads
the directory R CMD check inspects, and it fails while the leak is there.

## Correction: macOS Chrome does leak, into its per-user temp dir (2026-11-17)

The probe above looked in the wrong place. The Plan review pointed at
`getconf DARWIN_USER_TEMP_DIR` (`/var/folders/.../T/`), and listing it confirmed: a new
`com.google.Chrome.<6>` dir holding `SingletonCookie` and `SingletonSocket` at 13:54:25 local
(the probe's print), three at 13:55 (the three paged renders of `test-chf_kable.R`) and three
at 13:56 (the full suite), plus `chrome_Unpacker_BeginUnzipping` dirs. That dir holds 452
`com.google.Chrome.*` entries in all. So macOS Chrome writes its scratch dirs to the per-user
temp dir whatever `$TMPDIR` says; the probe's fresh `$TMPDIR` stayed empty only because Chrome
never used it. "Chrome started from a 124-char path" proved nothing about the socket for the
same reason.

What changed because of it:

- **The test** no longer snapshots `Sys.getenv("TMPDIR", dirname(tempdir()))`. In a normal
  macOS session (RStudio, Terminal) `$TMPDIR` is the per-user dir, so the test would have gone
  red with the fix in place, and could race the owner's own Chrome. It now sets `$TMPDIR` to a
  fresh `local_tempdir()` and asserts no `com.google.Chrome.*` lands there, and is skipped off
  Linux, where it would pass while proving nothing.
- **The helper** points Chrome's `$TMPDIR` at `tempdir()`, not the per-test `d`. Measured from
  R 4.5.2's `tools:::.check_packages`: the check sets `TMPDIR = file.path(tempdir(), "working_dir")`
  for every subprocess, lists it non-recursively, and drops `^Rtmp[A-Za-z0-9.]{6}$`, so
  anything below the test process's `tempdir()` is never reported. On CI that `$TMPDIR` gives
  a socket path of about 79 bytes against glibc's 108; `d` would give about 105.
- **Rejected:** `_R_CHECK_THINGS_IN_TEMP_DIR_EXCLUDE_='^com\.google\.Chrome\.'` hides the files
  rather than confining them, and the shared `flows` workflow's inputs set no env vars.
- **Out of scope:** the macOS leak itself (dirs pile up in the per-user temp dir on every
  local render; R CMD check does not inspect it). Confining it would mean setting Chrome's
  macOS temp override and a short dir, unverified here.

## The rewritten test goes red without the fix, and green with it (2026-11-17)

Code-check round 1 noted that the red run above (44174456541) tested the first version of the
test, which aa49ae7 rewrote. So the current test (aa49ae7) was run once on CI with the helper's
`with_envvar` wrapper removed, on a throwaway branch and draft PR (chef PR #29, closed, branch
deleted): run 44176530587 failed at `test-chf_kable.R:512` with
`com.google.Chrome.chrome_chrome_url_fetcher_.bvJ8ZE` in the test's own `TMPDIR`, beside the
detritus NOTE (`Status: 1 ERROR, 1 NOTE`).

With the fix: run 44175322122 (517407a, Chrome's `TMPDIR` = the per-test dir) and run
44176130735 (aa49ae7, `TMPDIR` = `tempdir()`) both read `checking for detritus in the temp
directory ... OK`, `Status: OK`, `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 329 ]`; the one skip is
chef#13's, so the paged tests and the new test ran.

## Code-check round 3 (2026-11-17)

- The helper comment said a socket path too long "can fail as 'A more recent version of Chrome
  is required'". Unmeasured, and pagedown 0.24 says otherwise: `chrome_print()` raises that only
  when Chrome answers `/json/protocol` without the commands it needs, while a Chrome that never
  answers ends in `is_remote_protocol_ok()`'s "Cannot find headless Chrome after 20 attempts".
  The clause came from the Plan review's recollection; removed.
- The test matched only `^com\.google\.Chrome\.`, while `pagedown::find_chrome()` on Linux also
  takes `chromium-browser` or `chromium`, which may name their directories otherwise. The test
  now asserts its `TMPDIR` is empty (`all.files = TRUE, no.. = TRUE`), the property R CMD check
  tests. Safe on CI: the green runs show the renders leave nothing else in the check's
  `TMPDIR` (detritus OK), and the assertion is strictly stronger, so run 44176530587 stays red.

## Code-check round 4 (2026-11-17)

Round 3's wording above overstated it: an empty `TMPDIR` is not "the property R CMD check
tests" but a stricter one. The check lists with plain `list.files()` (no dot-names) and drops
`^Rtmp[A-Za-z0-9.]{6}$`; the test sees both. Kept strict on purpose (a browser's dot-named
dirs are still a leak), and the comment now says it is stricter. "Shares the directory with no
other process" was also wrong: pandoc and `sh` inherit the test's `TMPDIR` and exit cleanly.
The reviewer found nothing in rmarkdown, bookdown, knitr, pagedown, servr, processx or xfun
that reads `TMPDIR`, and `new_session: no` starts no child R, so only the killed browser can
leave something there.

## CI run 44178698907 (f212b83): Chrome did not start (2026-11-17)

The 120-row paged test, the first `chrome_print()` in its process, stopped with
`Cannot find headless Chrome after 20 attempts`. f212b83 changed only a helper comment and
the new test's assertion; aa49ae7, with the same helper code, passed. No earlier failed run
in the last 40 carries the message. Read as a slow cold start; re-run once (same run id).

## Chrome start failures under TMPDIR = tempdir(): not explained (2026-11-17)

The re-run of 44178698907 (attempt 2) failed at both `test-chf_kable.R:486` and `:511` with
`Cannot find headless Chrome after 20 attempts`; the 12 px render between them started.
pagedown 0.24 waits `pagedown.remote.maxattempts` (20) x `pagedown.remote.sleeptime` (0.5 s)
= 10 s and discards Chrome's stderr unless `pagedown.chrome.log = TRUE`. A throwaway run that
logged Chrome's stderr on failure (chef PR #30, run 44180264616) passed, so no stderr was
captured. Tally of CI attempts by helper variant: no `TMPDIR` change, no Chrome-start failure
in the last 40 runs' failures; `TMPDIR = d`, 1 pass; `TMPDIR = tempdir()`, 2 passes, 2 failed
attempts. Suggestive, and no mechanism found: in every variant Chrome's singleton dir just
lands in a different temp dir. The helper now sets `pagedown.remote.maxattempts = 60` (30 s),
a harness timeout like the `timeout = 120` it already passes. Open question, reported in the PR.

## Code-check round 5: the tally above miscounts (2026-11-17)

The PR #30 probe (b419a65) is not a run of the same helper: it sent Chrome's stderr to a file
(`pagedown.chrome.log = TRUE`), started Chrome from `d` (`local_dir`), and wrapped the print in
`tryCatch()`. With the helper code of f212b83 the record is 1 pass (44176130735, aa49ae7) and
2 failed attempts (44178698907). The probe's pass is its own data point: any of its three
changes might matter. With the 30 s wait (5f8f4dc), run 44181197399: detritus OK, Status OK,
`[ FAIL 0 | WARN 0 | SKIP 1 | PASS 329 ]`.
