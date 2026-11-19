# Where headless Chrome leaves temp files under `pagedown::chrome_print()`

**Verified:** 2026-11-17 (Linux), 2026-11-19 (macOS) · **Issues:** #16, #32 · **Produced by:**
CI runs on chef PRs #28-#30 (ubuntu-24.04, Google Chrome) and a probe on macOS, recorded in
`planning/archive/2026-11-issue-16-chrome-tmpdir/`; the macOS probe of #32 (five prints, Google
Chrome 157), recorded in the #32 archive · pagedown 0.24, R 4.5.2 (local) / 4.6.2 (CI)

## What Chrome leaves behind

`chrome_print()` launches Chrome through processx with the R process's environment, passes
`--user-data-dir=<tempfile()>`, and kills Chrome on exit, then unlinks that profile. Chrome
never gets to clean up its own scratch directories:

- **Linux** writes `com.google.Chrome.<6>` (holding `SingletonSocket`, `SingletonCookie`) and
  `com.google.Chrome.chrome_chrome_url_fetcher_.<6>` into **`$TMPDIR`**, about two to three per
  print.
- **macOS** writes into its **per-user temp dir** (`getconf DARWIN_USER_TEMP_DIR`,
  `/var/folders/.../T/`) **whatever `$TMPDIR` says**: five entries a print, measured
  2026-11-19 (Chrome 157): one `com.google.Chrome.<6>` (its `SingletonSocket` and
  `SingletonCookie`), two hidden `.com.google.Chrome.<6>` files (162 KB each, the built-in
  extensions' `.crx`), and `scoped_dir<6>` or `com.google.Chrome.chrome_chrome_url_fetcher_.<6>`
  dirs. One machine held 1,437 singleton dirs, 424 fetcher dirs, 17
  `…Unpacker_BeginUnzipping…` dirs and 1,382 hidden `.crx` files (about 220 MB). A probe that
  set `$TMPDIR` to a fresh dir saw nothing there and was wrong to conclude Chrome leaks
  nothing; check the per-user dir, with `all.files = TRUE` for the hidden files.

## Why R CMD check reports it on Linux only

`tools:::.check_packages` sets `TMPDIR = file.path(tempdir(), "working_dir")` for everything it
runs, then lists that directory with plain `list.files()` (no dot-names, not recursive) and
drops `^Rtmp[A-Za-z0-9.]{6}$`. On Linux, Chrome's directories land there and print as
"checking for detritus in the temp directory ... NOTE". On macOS they land in the per-user
dir, which the check never lists.

## What confines them

Run `chrome_print()` under `withr::with_envvar(c(TMPDIR = tempdir()))`: on Linux the
directories land inside the R process's `Rtmp*` dir, which the check skips and R deletes at
exit. R's `tempdir()` is fixed at start-up, so pagedown's `tempfile()` profile does not move.
Prefer a short `$TMPDIR`: the singleton socket sits two levels below it, and a Unix socket
path is capped at 108 bytes on Linux (104 on macOS). chef's `tests/testthat/helper-render.R`
does this; its test of it is red without the fix (run 44176530587) and green with it.

On macOS, Chromium reads **`MAC_CHROMIUM_TMPDIR`** before the per-user dir. With it set to a
fresh dir, a print left nothing in the per-user dir and all five entries in that dir;
`--disable-component-update` alone changed nothing. chef's helper sets it to a dir under
`/tmp` made for the print: the socket path adds 41 bytes to the dir, and under R CMD check
`tempdir()` sits inside the check's `working_dir`, past the 104-byte cap. Chrome leaves its
`SingletonSocket` there, and **R's `unlink()` cannot remove a Unix socket** (it returns 1 and
leaves the dir), so `withr::local_tempdir()` left the dir behind; the helper removes the files
with `file.remove()` first. Its test is red without either step and green with both.

## Open: Chrome sometimes does not answer within pagedown's wait

pagedown waits `pagedown.remote.maxattempts` (20) x `pagedown.remote.sleeptime` (0.5 s) for
Chrome's `/json/protocol`, and discards Chrome's stderr unless `pagedown.chrome.log = TRUE`.
With `TMPDIR = tempdir()`, two CI attempts of one commit stopped with "Cannot find headless
Chrome after 20 attempts" and one run of the same helper passed; none of the failed runs
among the 40 before carries that message. Cause not found. chef's helper waits 30 s (`maxattempts = 60`). When it
recurs, turn on `pagedown.chrome.log` and read Chrome's stderr.
