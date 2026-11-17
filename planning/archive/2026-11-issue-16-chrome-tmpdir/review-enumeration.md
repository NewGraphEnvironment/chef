# Code-check enumeration (#16): every factual claim in the branch's new comments

Ends the review loop after round 4 found a defect inside round 3's fix (a comment claim that
outran its evidence). Mechanism: a comment states a property or a quantity beyond what was
measured. Candidate set: every added comment line in `git diff 9fd9b82...HEAD -- tests/`, 17
claims. Verdicts as of ff7f535 plus the "on Linux" narrowing.

| # | file | claim | evidence | verdict |
|---|------|-------|----------|---------|
| 1 | helper, test | Linux Chrome writes `com.google.Chrome.*` into `$TMPDIR` | CI 43785757408, 44174456541 detritus lists; 44176530587 test red in its own `TMPDIR` | measured |
| 2 | helper, test | it is killed before it removes them | pagedown 0.24 `chrome_print()` `on.exit(kill_chrome())`; dirs remain after | source + measured |
| 3 | helper, test | R CMD check reported them as detritus | CI logs above | measured |
| 4 | helper | for the print `$TMPDIR` is `tempdir()` | the code | code |
| 5 | helper | the check skips `tempdir()` | `tools:::.check_packages` drops `^Rtmp[A-Za-z0-9.]{6}$` (R 4.5.2, read by review); CI 4.6.2 green runs read detritus OK | source + measured |
| 6 | helper | R deletes `tempdir()` at exit | R `?tempdir` | documented |
| 7 | helper | `d` is longer than `tempdir()` | `d` = `tempdir()/chef-kable-<hex>` | by construction |
| 8 | helper | the socket lives two levels below `$TMPDIR` | macOS: `<per-user T>/com.google.Chrome.X/SingletonSocket` listed; Linux: the `com.google.Chrome.X` dirs at the top of `TMPDIR` in CI | measured on macOS, consistent on Linux |
| 9 | helper | a Unix socket path is capped at 108 bytes on Linux | glibc `sun_path[108]`; macOS 104 (was unqualified; narrowed) | documented, fixed |
| 10 | helper | `tempdir()` is fixed at start-up | R `?tempdir`; rounds 2 and 4 | documented |
| 11 | helper | `chrome_print()`'s `tempfile()` work_dir does not move | `work_dir = tempfile()` reads `tempdir()` (round 2) | source |
| 12 | helper, test | macOS Chrome ignores `$TMPDIR`, writes to its per-user temp dir | probe: fresh `TMPDIR` empty, per-user dir gained a singleton dir per print (findings "Correction") | measured |
| 13 | helper | R CMD check does not inspect the per-user temp dir | the check lists `<tempdir()>/working_dir`, below `Rtmp*`, not the per-user dir's top | source |
| 14 | test | no other test or browser session writes to the test's `TMPDIR` | only this test sets it; it is a fresh `local_tempdir()` | by construction |
| 15 | test | the assertion holds whichever browser and naming | `list.files(all.files = TRUE, no.. = TRUE)` with no pattern | code |
| 16 | test | stricter than the check: dot-names and `Rtmp*` | `tools:::.check_packages` plain `list.files()` and the Rtmp drop (rounds 1 and 4) | source |
| 17 | test | on macOS the test proves nothing, so it is skipped | claim 12 | measured |

Nothing above its source of truth after the narrowing of #9. Loop ends here.

## Addendum after round 5: the comment added in 5f8f4dc

Round 5 found a claim inside the round-4-era change outrunning its evidence (same mechanism),
so the new comment's claims are enumerated too.

| # | claim | evidence | verdict |
|---|-------|----------|---------|
| 18 | pagedown waits 10 s, 20 attempts 0.5 s apart | `is_remote_protocol_ok()`: `maxattempts` 20, `sleeptime` 0.5, no sleep after the last (9.5 s) | source, rounded |
| 19 | two CI attempts of one commit stopped there, with that message | 44178698907 attempts 1 and 2 | measured |
| 20 | one run of the same helper passed | 44176130735 (aa49ae7, comment-only difference); was "two", which counted the PR #30 probe | measured, fixed |
| 21 | cause not found | findings "not explained" | stated as open |
| 22 | so the wait is 30 s | `maxattempts = 60` gives 29.5 s | code, rounded |

Nothing above its source of truth after #20's correction.
