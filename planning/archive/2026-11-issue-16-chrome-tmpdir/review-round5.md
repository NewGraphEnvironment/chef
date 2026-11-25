# Code-check round 5 (#16): commit 5f8f4dc and the whole tests/ diff

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence
  blocks skipped). Not read: the 24 other H3s (Rules that stand alone, Security,
  Spreadsheets and PDFs).
- code-check-r.md, 8 read: "Tests that silently do not run"; "A `skip_if_not()` skips only
  its own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package"; "`tempfile()` lives in the session tempdir, so a path printed in an
  error names a file R is about to delete"; "One very long table cell hangs paged.js, and it
  presents as a Chrome timeout"; "A library call that dispatches on a global option is not
  a pure function"; "A URL handed to a reader goes through R's 60 s connection timeout";
  "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is
  undeclared". Not read: 114.
- code-check-shell.md, 1 read: "`timeout` is GNU coreutils — a portable deadline". Not
  read: 71.
- code-check-spatial.md: none read (nothing spatial in the diff). Not read: 94.

## What was checked in 5f8f4dc

- **Option name and effect (pagedown 0.24, installed here).** `pagedown.remote.maxattempts`
  is read by exactly one function in the namespace, `pagedown:::is_remote_protocol_ok()`
  (scanned every function's deparse for `remote.maxattempts|remote.sleeptime`), as
  `getOption("pagedown.remote.maxattempts", 20L)`, with `pagedown.remote.sleeptime` 0.5.
  The loop sleeps between attempts, not after the last, so the default wait is 19 x 0.5 s
  = 9.5 s plus request time and 60 attempts give 29.5 s. "10 s" and "30 s" are fair
  roundings. On failure the message now reads "after 60 attempts", which is consistent
  with the comment quoting the old message as history. DESCRIPTION's floor is
  `pagedown (>= 0.21)`; an older pagedown that ignored the option would just keep 10 s.
- **Scope.** `withr::local_options()` defaults `.local_envir` to the calling frame, which
  is `render_chf_kable()`'s, so the option is restored when the helper returns or raises.
  It is set only on the paged path (after the `fmt == "web"` return), and it covers both
  failed call sites (`test-chf_kable.R:486`, `:511`) since both go through this helper.
- **Hang length.** `chrome_print()` starts its `timeout = 120` clock (`t0`) after
  `is_remote_protocol_ok()` returns, so the two waits add: the bounded start wait moves
  from about 10 s to about 30 s, and the 120 s print timeout is unchanged. `kill_chrome()`
  is registered with `on.exit()` before the wait, so a failed start still kills Chrome and
  unlinks `work_dir`.
- **Comment against findings.md.** "pagedown waits 10 s (20 attempts, 0.5 s apart)" and
  the quoted message match findings.md and the source. "Two CI attempts of one commit
  stopped there" matches run 44178698907, attempts 1 and 2, both on f212b83. "Cause not
  found" matches. The one claim that does not hold is below.

## Findings

- **[severity: fragile]** tests/testthat/helper-render.R:75-77 (the new comment), and
  planning/active/findings.md:133-136 (its source): "two runs of the same helper passed" is
  wider than the runs. Only one passing run used the same helper code: 44176130735 on
  aa49ae7, whose `render_chf_kable()` differs from f212b83's only in comment lines
  (`git diff aa49ae7 f212b83 -- tests/testthat/helper-render.R`). The second pass,
  44180264616 on b419a65 (the PR #30 probe), ran a different helper:
  `git diff f212b83 b419a65 -- tests/` shows it added
  `withr::local_options(pagedown.chrome.log = TRUE)`, which sends Chrome's stderr to a
  file instead of discarding it, and `withr::local_dir(d)`, which changes the working
  directory Chrome starts in. It also wrapped the print in a `tryCatch()`. Two of those
  changes touch how Chrome is started, so that run is a variant, not a control. The
  findings.md tally ("`TMPDIR = tempdir()`, 2 passes, 2 failed attempts") counts it the
  same way. Why it matters: with identical code the record is 1 pass and 2 failed
  attempts, not 2 and 2. And the probe passing with stderr captured and cwd moved is
  evidence in its own right for the open question, since it could be what made that run
  pass. That is lost while it is filed as a repeat of the helper. This is the same
  mechanism as earlier rounds: a comment claiming more than was measured.
  - **Rule:** code-check.md "The probe is broken before the world is" (its "Before
    attributing a difference" paragraph: list everything else that differs between the two
    sides; a copy is a treatment).

## Not findings (checked, recorded for scope)

- Each attempt is `jsonlite::read_json()` of an `http://127.0.0.1:<port>` URL. A refused
  connection returns at once, which is the case the CI failures show (they stopped at about
  10 s). An attempt only blocks up to R's `timeout` option (60 s) if the port accepts and
  never answers. In that unobserved case the worst-case wait grows from about 20 min to
  about 60 min. Not measured and not seen in any run, so not a finding.
- Re-check of the whole tests/ diff: the new test's skips sit in its own `test_that()`
  block; `withr` is in Suggests and in `skip_without_render()`; the test sets
  `TMPDIR = tmp` with `local_envvar`, and the helper's inner `with_envvar(TMPDIR =
  tempdir())` overrides it only for `chrome_print()`. `tempdir()` is fixed at start-up, so
  it does not follow `tmp`. pandoc still runs under `TMPDIR = tmp`, and the green runs show
  it leaves nothing there. Settled items (the 17 enumerated claims, macOS, the choice of
  `tempdir()`) were not re-flagged.
