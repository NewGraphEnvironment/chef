# Task: The PDF render tests leave a Chrome profile in the temp directory (R CMD check NOTE) (#16)

**If we do it:** R CMD check in CI drops back to the one known NOTE, so a new NOTE stands out. **If we never do:** every check carries a second NOTE that means nothing, and a real one is easier to miss.

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-17.

- Confine via `TMPDIR` rather than glob-delete afterwards (agent's recommendation; fallback
  named above if the socket-path probe fails).
- Revised after the Plan review (2026-11-17, findings.md "Correction"): Chrome's `TMPDIR` is
  `tempdir()`, not the per-test dir (socket-path headroom), and the test gives the render its own
  `TMPDIR` and is skipped off Linux, because macOS Chrome writes to its per-user temp dir.
- No NEWS line or version bump: merges into `scaffold` cut no release (CLAUDE.md).
- Close #16 by hand after merge (closing keywords do nothing on `scaffold`).


## Context

Since `chf_kable()`'s paged render tests call `pagedown::chrome_print()`, R CMD check on CI
reports a detritus NOTE. Measured in the last CI run (43785757408, PR #27, ubuntu-24.04):

```
* checking for detritus in the temp directory ... NOTE
  'com.google.Chrome.ZRqXHH'
  'com.google.Chrome.chrome_chrome_url_fetcher_.ngX0I7'
  'com.google.Chrome.oxPspo'
Status: 1 NOTE
```

(It is the only NOTE now, so a clean run reads `Status: OK`.)

**What exploration changed about the issue's first suggestion.** pagedown 0.24's
`chrome_print()` already passes `--user-data-dir=<work_dir>` (a `tempfile()`, unlinked on
exit), so the profile is not what leaks. Chrome on Linux makes its own scratch dirs
(singleton socket, URL fetcher) as `com.google.Chrome.*` in `$TMPDIR`, which R CMD check sets
to the directory it inspects; pagedown kills Chrome, so Chrome never removes them. Passing
another user-data dir would change nothing.

**Fix:** in `render_chf_kable()` (`tests/testthat/helper-render.R`), point `TMPDIR` at the
test's own `withr::local_tempdir()` for the `chrome_print()` call only
(`withr::with_envvar(c(TMPDIR = d), ...)`). Chrome inherits the env through processx and
writes its scratch dirs inside `d`, which is deleted when the test ends. R's `tempdir()` is
fixed at session start, so pagedown's own `tempfile()` work_dir is unaffected. This confines
the files rather than sweeping `$TMPDIR` afterwards by glob.

Risk to measure first: a Unix socket path is capped at ~104–108 bytes, and
`<d>/com.google.Chrome.XXXXXX/SingletonSocket` under a long macOS `/var/folders/...` temp
path may exceed it. If Chrome fails to start, fall back to a short dir (e.g.
`withr::local_tempdir(tmpdir = "/tmp")` on unix) or to snapshot-and-remove: list
`com.google.Chrome.*` in `$TMPDIR` before the print and unlink only the new ones after.
That fallback is mechanism, chosen by the probe and reported in the PR.

## Phase 1: Reproduce and guard

- [x] Probe locally: run one paged `render_chf_kable()` with `TMPDIR` set to a fresh dir;
      list what Chrome leaves there on macOS, and check Chrome starts with `TMPDIR` set to a
      dir as deep as `local_tempdir()` gives. Record in `findings.md`.
- [x] Add a test in `tests/testthat/test-chf_kable.R`: a paged render of a short table leaves
      no new `com.google.Chrome.*` in `$TMPDIR` (falling back to `dirname(tempdir())`),
      compared before/after. Guarded by `skip_without_print()`, so it runs on CI.
- [x] Prove it fires where it can: red without the fix (locally if the probe shows macOS
      Chrome writes there; otherwise on a CI run of the test-only commit).

## Phase 2: Confine Chrome's temp files

- [x] `render_chf_kable()`: wrap the `chrome_print()` call in
      `withr::with_envvar(c(TMPDIR = d), ...)`, keeping the existing `$ is not defined`
      muffle; update the helper's comment to say why.
- [x] `devtools::test()` green locally (`NOT_CRAN=true`), paged tests included; lintr clean
      on the touched files.

## Phase 3: Verify on CI and close out

- [x] Open the PR into `scaffold`; read the R CMD check log: no `checking for detritus`
      NOTE, `Status: OK`.
- [x] `/code-check branch` (five rounds and an enumeration)
- [x] `/planning-archive`
- [ ] `/gh-pr-push` (updates draft PR #28)

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

- The new test: red without the fix, green with it.
- CI R CMD check log on the PR: detritus check `OK`, overall `Status: OK`.
- Existing paged render tests still pass (Chrome starts with the moved `TMPDIR`).

