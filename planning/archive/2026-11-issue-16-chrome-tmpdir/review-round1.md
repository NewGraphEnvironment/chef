# Code-check review, round 1 (#16): diff 9fd9b82...HEAD -- tests/

## Checklist read

- **code-check-r.md** (read by heading): read "Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "One very long table cell hangs paged.js, and it presents as a Chrome timeout". Not read: 116 of 122.
- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Not read: 24 of 38 (the stand-alone rules, Security, and Spreadsheets and PDFs).
- **code-check-shell.md**: none read; nothing in the diff is shell. Not read: 72 of 72.
- **code-check-spatial.md**: none read; nothing in the diff is spatial. Not read: 94 of 94.

## What I checked, and found to hold

- **R CMD check's detritus logic (R 4.5.2, `tools:::.check_packages`, read with deparse).** It runs `list.files(sessdir, include.dirs = TRUE)` on `sessdir = file.path(tempdir(), "working_dir")`, which is not recursive, and drops `^Rtmp[A-Za-z0-9.]{6}$`. An aside: `file.info(ff)$isdir` is called on bare names relative to the check's cwd, so `isdir` is NA for these entries. For an `Rtmp*` name, `poss & NA` gives NA, `ff[NA]` gives NA, and `ff[!is.na(ff)]` then removes it. So an `Rtmp*` entry is dropped either way, and anything Chrome leaves under the test process's `tempdir()` is never reported. The helper's change does what its comment says.
- `withr::with_envvar(c(TMPDIR = tempdir()), ...)` restores or unsets `TMPDIR` on exit. `tempdir()` is fixed at start-up, so `chrome_print()`'s `tempfile()` work_dir and the test's `local_tempdir()` do not move. Only `render_chf_kable()` calls `chrome_print()` (grep of `tests/` and `R/`), so every paged render in the suite goes through the fix.
- `withr` is in DESCRIPTION; `skip_without_render()` skips without it. The test's skips sit in its own block. Its defers unwind in LIFO order: the render dir, then the `TMPDIR` restore, then `tmp`.
- Run 44175322122 on 517407a (the `d` variant of the fix) logged `checking for detritus in the temp directory ... OK`. The run on aa49ae7 (the `tempdir()` variant) was `in_progress` when I read it.

## Findings

- **[severity: fragile]** tests/testthat/test-chf_kable.R:505-513. The test as it now stands has never been seen to fail. The red evidence the brief and `findings.md` ("The test goes red on CI without the fix", run 44174456541) cite comes from the test at 5906316, which is a different test. That version snapshotted the process's own `Sys.getenv("TMPDIR", dirname(tempdir()))` and compared `setdiff(after, before)`. aa49ae7 replaced it: the current version gives `TMPDIR` a fresh `local_tempdir()` and lists it whole. `git diff 5906316 HEAD -- tests/testthat/test-chf_kable.R` shows the rewrite. The new version has run only with the fix in place. There, Chrome is handed `tempdir()` and never sees `tmp`, so the assertion passes whether Chrome writes scratch dirs into `$TMPDIR` or not. Nothing in it shows the premise (Linux Chrome writes `com.google.Chrome.*` into the `$TMPDIR` it inherits) still holds against the rewritten setup. Reasoning says it should go red without `with_envvar`: Chrome would inherit `TMPDIR = tmp`, and the socket path, about 20 bytes longer than with `tempdir()`, is still under 108. But that is a prediction, not a measurement, and it can only be tested on Linux CI.
  - **Why it matters:** the PR would record "the test goes red without the fix" against a test that never did. If Chrome's naming changes or the setup goes wrong, the test passes silently.
  - **Remedy:** on CI, run the current test once against a helper without the `withr::with_envvar(c(TMPDIR = tempdir()), ...)` wrapper (a throwaway commit on a scratch branch). Record that run's id in `findings.md` as the red run, in place of 44174456541, or beside it with its test version named.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A guard that fails toward pass"

No other issues found.
