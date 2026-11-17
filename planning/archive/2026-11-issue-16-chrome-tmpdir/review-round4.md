# Code-check round 4 (#16): review of f212b83 and the branch's tests/ diff

## Checklist read

- code-check.md: under `## Mechanisms`, the prose of "A guard that fails toward pass",
  "A fixture that cannot reach the failure mode", "A proxy is not the property",
  "Verification that reads its own output", "A guard's scope, escape hatches, and remedies"
  (to the remedies paragraph), "Restore the bug and prove the guard fires", "A shared working
  tree, and what generators leave in it". Not read: "A wrapper's exit is not the work",
  "The probe is broken before the world is", "Zero-length, empty, and unset", "Written data
  outlives the fix", "Serialization loses meaning silently", "One fact derived twice", and the
  tail of "A guard's scope..." (7 partly or wholly unread); no `## Rules that stand alone`
  sections read.
- code-check-r.md: "Tests that silently do not run", "A `skip_if_not()` skips only its own
  `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package", "`tempfile()` lives in the session tempdir...", "One very long table cell hangs
  paged.js...", "`identical()` on two reader results tests the reader, not the file" (6 read;
  the rest, about 115, not read: none names tempdir/TMPDIR inheritance, list.files or Chrome).
- code-check-shell.md, code-check-spatial.md: none read (no heading names a shape this diff
  uses).

## Does "TMPDIR is empty" hold?

Yes, by mechanism, with one unmeasured corner (below). During `render_chf_kable()` the test's
`tmp` is `$TMPDIR` for the whole render except `chrome_print()`, which runs under
`TMPDIR = tempdir()`. So the only writers that can reach `tmp` are child processes started
before or after that call, plus anything in-process that reads `$TMPDIR`.

- In-process R: R's `tempdir()` is fixed at start-up (re-read from `$TMPDIR` only by
  `tempdir(check = TRUE)` after the session dir has been deleted, which does not happen here),
  so `tempfile()` in knitr, rmarkdown, bookdown, `withr::local_tempdir()` and pagedown's
  `work_dir = tempfile()` all land in `tempdir()`, not in `tmp`. Probed: no function in
  rmarkdown 2.32, bookdown 0.47, knitr 1.52, pagedown 0.24, servr 0.32, processx 3.8.7 or
  xfun 0.60 contains the string `TMPDIR`.
- `new_session: no` in `_bookdown.yml`, so bookdown starts no child R (which would create an
  `Rtmp*` dir in `tmp`). pagedown's local server is `servr::httd(daemon = TRUE)`, in-process
  httpuv, which writes nothing.
- Child processes that do inherit `TMPDIR = tmp`: the pandoc calls rmarkdown makes (version
  probe and the conversion) and the `/bin/sh` that `system()`/`system2()` start. Pandoc uses a
  temp dir only for PDF/LaTeX output and removes it in a bracket on normal exit; the html
  conversion (with `--embed-resources` for a self-contained page) is in memory. These exit
  normally, so nothing they could create stays. Chrome is the only process killed rather than
  allowed to exit, and it alone runs under `tempdir()`.
- `tmp` is a child of `tempdir()`, and Chrome's dirs land beside it in `tempdir()`, not in it;
  `list.files()` is non-recursive anyway.
- Direction: if `tmp` were missing, `list.files()` would return `character(0)` and pass, but
  `tmp` exists by construction until the test ends. `expect_true(file.exists(pdf))` guards the
  case where Chrome never ran. Without the fix, Chrome inherits `TMPDIR = tmp` and the
  assertion is at least as strict as the prefix match that went red in run 44176530587.

## Findings

- **[severity: fragile]** tests/testthat/test-chf_kable.R:502-504: the new comment says
  asserting the directory is empty "is what the check tests", and findings.md ("Code-check
  round 3") calls it "the property R CMD check tests". It isn't. R CMD check lists its
  `TMPDIR` with plain `list.files()` (no `all.files`, so dot-names are invisible to it) and
  drops `^Rtmp[A-Za-z0-9.]{6}$`. The test passes `all.files = TRUE` and exempts nothing. So it
  is strictly stricter than the check on two axes: a dot-named entry, and an `Rtmp*` dir.
  Nothing in the render produces either today (above), so I expect no false red. But the
  safety argument in findings.md ("the green runs show the renders leave nothing else in the
  check's TMPDIR (detritus OK)") is evidence only for names the check can see. It says nothing
  about dot-names, which are unmeasured until the in-progress CI run of f212b83 reports.
  Separately, the comment's "shares the directory with no other process" is literally untrue:
  pandoc and `sh` share it as their `$TMPDIR`. The test holds because those processes exit
  normally, not because they don't use the directory. If a dot-file ever turns the test red,
  a maintainer reading "that is what the check tests" will conclude the check would also
  fail and chase a fix the check doesn't need. Either drop `all.files = TRUE` to match the
  check, or reword the claim as "stricter than the check: it also sees dot-names". Reaches:
  this comment, and the two findings.md sentences quoted above.
  - **Rule:** code-check.md "A guard that fails toward pass" (its "Where the guard sits"
    paragraph: a comment stating a property is an unexecuted claim, to be executed over the
    population it quantifies over)

Other comment claims checked and found to hold:

- "R's tempdir() is fixed at start-up": true (see above for the single re-init case).
- "the check skips [tempdir()] and R deletes it at exit": true per the measured
  `tools:::.check_packages` exclusion. On normal exit R removes its session dir.
- "a Unix socket path is capped at 108 bytes": true on Linux, where `sun_path` is 108 bytes
  including the NUL. macOS is 104, but this branch of the comment is about Linux Chrome.
- "Chrome's socket lives two levels below $TMPDIR": consistent with the macOS measurement
  (`$TMPDIR/com.google.Chrome.<6>/SingletonSocket`). The Linux location was computed rather
  than observed, and the claim is not load-bearing.

No other issues found in the branch's tests/ diff.
