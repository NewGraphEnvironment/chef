# #33 with #32: col_width_min check, and Chrome scratch on macOS

## Outcome

One move, one PR into `scaffold` (owner, 2026-11-19). **#33:** `chf_kable()` now stops with a
message naming `col_width_min` and the table's column count when it is not whole column
numbers of the table (a column past the last, 0, negative, NA, Inf, a fraction, a non-number),
instead of kableExtra's `get1index` or `subscript out of bounds`. The count is read as
kableExtra's `column_spec()` reads the kable (`chf_kable_ncol()`), and a test checks it against
`column_spec()` itself. A LaTeX kable is checked for whole numbers only. Cases where
`column_spec()` fails on any column (no rows, a caption of several pieces, a cell-less row, two
bodies) are #41. **#32:** `render_chf_kable()` points macOS Chrome at a dir of the print's own
through `MAC_CHROMIUM_TMPDIR`, under `/tmp` for the 104-byte socket cap, and removes it with
`file.remove()` first because R's `unlink()` cannot remove Chrome's socket. Findings in
[`research/chrome-print-temp-files.md`](../../../research/chrome-print-temp-files.md).

## Measurement

- Per-user temp dir on one Mac: 1,437 singleton dirs, 424 fetcher dirs, 17 unpacker dirs and
  1,382 hidden `.crx` files (about 220 MB). The plan first said 0: a count grepped colourised
  `ls` output, which the Plan review caught.
- One print, today's helper: 5 new entries in the per-user dir (twice). With
  `MAC_CHROMIUM_TMPDIR`: 0, all of it in the private dir. `--disable-component-update` alone:
  5. So the override, not a before/after cleanup with `lsof`, which the plan had expected.
- `withr::local_tempdir()` left the private dir behind with the singleton socket in it:
  `unlink()` returns 1 on a Unix socket. Caught by the test's own `/tmp/chef-*` check.
- code-check: three rounds. Round 1 found the count included the header (`include_thead =
  FALSE`); round 2 found, inside that fix, that spanning cells were dropped (the count went
  through the width estimate's cell reader). Round 3 was clean and the loop ended by enumerating
  the nine choices the count shares with `column_spec()` (findings.md). Mutation tables for both
  phases in findings.md: every clause of the check and both cleanup steps have a test that fails
  without them.
- Full suite at 7436364: 508 passed, 0 failed, 1 skipped (the Linux-only #16 test).

## Owed

- Close #33 and #32 by hand once the PR merges into `scaffold` (closing keywords do nothing there)
- #12 (List of Tables) is the next move on `R/chf_kable.R`

Closed by: PR (opened next, into `scaffold`)
