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

