# Code check, round 2 (#16): tests/ diff 9fd9b82...HEAD

## Checklist read

- code-check-r.md: read "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "One very long table cell hangs paged.js, and it presents as a Chrome timeout". The remaining ~150 headings were not read (none names a tool or shape this diff uses).
- code-check-shell.md: no heading read in full. No heading names a shape this diff uses (the env var change is made from R through withr, not a shell).
- code-check-spatial.md: no heading read (nothing spatial in the diff).
- code-check.md: read the prose of every H3 under `## Mechanisms` up to and including "Zero-length, empty, and unset are three different things" (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset), skipping table rows. Did not read the last four Mechanisms H3s (The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice) in full, since none of them applies to a test that sets an env var and lists a directory. No "Rules that stand alone" heading was read.

## What was checked

- `withr::with_envvar(c(TMPDIR = tempdir()), ...)`: `tempdir()` is evaluated once, before the env var changes. pagedown 0.24's `chrome_print()` starts Chrome with `processx::process$new()` and no `env =`, so Chrome inherits the changed `TMPDIR`. `work_dir = tempfile()` is a lazy default that gets evaluated inside the `with_envvar` scope, but `tempfile()` reads R's fixed session `tempdir()`, not `$TMPDIR`, so it does not move (probed with `deparse(pagedown::chrome_print)`). The helper comment says the same.
- `chrome_print()` is called in exactly one place in tests/ and R/ (the helper), and nothing else in the package starts Chrome (no chromote, webshot or processx). So no second caller is left with the leak.
- Test: the skips sit in the same `test_that()` block as the assertions. `withr` is in Suggests and in `skip_without_render()`. The pattern `^com\.google\.Chrome\.` matches every name measured on CI in findings.md: `com.google.Chrome.ZRqXHH`, `com.google.Chrome.chrome_chrome_url_fetcher_.*` and the others, none with a leading dot. `list.files()` is non-recursive, and the leak lands at the top of `$TMPDIR`. The test's `TMPDIR` is restored before the next test runs. Tests are not parallel (no `Config/testthat/parallel`).
- The test passes only because the helper points Chrome away from the session's `$TMPDIR`. Round 1 already resolved whether it could go red: run 44176530587 failed at line 512 without the fix. Not re-flagged.

## Clean

No issues found.
