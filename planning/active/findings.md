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
