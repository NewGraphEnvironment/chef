# Findings — chf_kable(): a col_width_min outside the table's columns stops with kableExtra's error (#33), with #32

## Issue context: #33

If we do this, a `col_width_min` naming a column the table does not have stops with a message naming the argument; if we never do, the caller gets kableExtra's `attempt to select less than one element in get1index <real>`, which names nothing they passed.

## What

`chf_kable(dat, col_width_min = c(0, 99, NA))` passes the vector straight to `kableExtra::column_spec()`, which errors with `attempt to select less than one element in get1index <real>`. The same happens in every output and at every type size, so it is raised before any of chef's measuring. Found by an edge-input sweep in the #13 code check; identical on `scaffold` before #13, so not a regression.

## Options

- Check `col_width_min` in `chf_kable()`: whole numbers within the table's columns, no NA; stop naming the argument otherwise.
- Drop the columns that do not exist, with a warning.



## Order

Decided by the owner (2026-11-19): #34 shipped alone (PR #39, merged into `scaffold` 2026-11-18). **#33 and #32 are one move: one plan, one PR into `scaffold`, started with `/planning-init 33`.** #33 changes `R/chf_kable.R`'s argument checks; #32 changes `tests/testthat/helper-render.R`'s `render_chf_kable()`, which #34 has since given `before`, `toc` and `intro` arguments, so build on those. Suggested model: opus. #12 (List of Tables) follows this move, since it also changes `R/chf_kable.R`.

(Earlier, from the 2026-11-17 backlog pass: one move with #34, #33 and #32, started with `/planning-init 34`.)

## Issue context: #32

**If we do it:** running the paged render tests on a Mac stops piling Chrome scratch directories into the per-user temp dir. **If we never do:** every local `devtools::test()` adds two or three more; R CMD check never sees them, so nothing fails, and the folder just grows (452 on one machine, 2026-11-17).

## What

`render_chf_kable()` (`tests/testthat/helper-render.R`) runs `pagedown::chrome_print()` with `TMPDIR = tempdir()` (#16), which confines Chrome's `com.google.Chrome.*` scratch directories on Linux. macOS Chrome ignores `$TMPDIR` and writes them to the per-user temp dir (`getconf DARWIN_USER_TEMP_DIR`), and `chrome_print()` kills Chrome before Chrome can remove them. Each holds a `SingletonSocket` and `SingletonCookie`; `chrome_chrome_url_fetcher_` and `Unpacker_BeginUnzipping` dirs join them. See `research/chrome-print-temp-files.md`.

## Done when

- [ ] A paged render on macOS leaves no new `com.google.Chrome.*` in the per-user temp dir, measured by listing it before and after one `render_chf_kable(..., "paged")`. Candidates: Chrome's macOS temp-dir override, if it has one (unverified), with a short path, because the singleton socket path is capped at 104 bytes on macOS; or removing, after the print, only the directories created during it.



## Order

Decided by the owner (2026-11-19): #34 shipped alone (PR #39, merged into `scaffold` 2026-11-18). **#33 and #32 are one move: one plan, one PR into `scaffold`, started with `/planning-init 33`.** #33 changes `R/chf_kable.R`'s argument checks; #32 changes `tests/testthat/helper-render.R`'s `render_chf_kable()`, which #34 has since given `before`, `toc` and `intro` arguments, so build on those. Suggested model: opus. #12 (List of Tables) follows this move, since it also changes `R/chf_kable.R`.

(Earlier, from the 2026-11-17 backlog pass: one move with #34, #33 and #32, started with `/planning-init 34`.)

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `ls | grep -c '^com'` counted 0 Chrome dirs | `ls` is aliased with colour; use `/bin/ls -A` |
| `withr::local_tempdir()` left Chrome's dir behind | R's `unlink()` cannot remove a Unix socket; `file.remove()` the files first |

## Plan review (2026-11-19), verdicts

Review in `review-33.md`. Probed:

- 5 (caption of several pieces) reproduces: `no applicable method for 'nodeset_apply'` with
  `col_width_min = 3` on a 3-column table, prints without it. Filed with the zero-row case as #41.
- 6 (no cells) was already handled: the count is 0, message "from 1 to 0".
- 7 (narrowest row) reproduces: a cell `<td>x</td>` under `escape = FALSE` made the widest count
  4 and kableExtra refused 4 with `subscript out of bounds`. Count changed to the narrowest row.
- 8, 9: LaTeX wording is "1 or more"; `Inf` and `NA` refused there by `is.finite()`.
- 1-4, 10 are Phase 2's: the probe tries `MAC_CHROMIUM_TMPDIR` and `--disable-component-update`
  first, counts hidden entries (`all.files = TRUE`), and does not tie the test to Chrome's names.

## Phase 1 mutation table (#33)

Each clause of `chf_check_col_width_min()` replaced by `TRUE`, or `min` by `max` in
`chf_kable_ncol()`; failing tests in `test-chf_kable.R`:

| mutant | failing |
|---|---|
| whole numbers (`== round()`) | 2 |
| upper bound (`<= n`) | 4 |
| `>= 1` | 2 |
| `is.finite()` | 2 |
| `is.numeric()` | 1 |
| `max` for `min` | 1 |

`!anyNA()` was dropped: its mutant failed nothing, since `is.finite(NA)` is FALSE.

## #32 measurement (2026-11-19, Google Chrome 157.0.8103.79, pagedown 0.24)

My plan said the per-user temp dir held 0 Chrome dirs: that count grepped colourised `ls`
output and was wrong. It held 1,437 `com.google.Chrome.<6>`, 424 `…url_fetcher_…`, 17
`…Unpacker_BeginUnzipping…` dirs and 1,382 hidden `.com.google.Chrome.<6>` crx files (review 2).

Probe (`chrome_print()` of one 5-row paged render, five runs; script kept in the session
scratchpad, summarised here):

| run | new in per-user temp dir | in the private dir |
|---|---|---|
| A today (`TMPDIR = tempdir()`) | 5: 2 hidden crx, 1 singleton dir, fetcher or `scoped_dir*` | — |
| A again | 5 | — |
| B + `MAC_CHROMIUM_TMPDIR` | 0 | 221 paths (singleton dir, crx, `scoped_dir*/CRX_INSTALL`) |
| C B + `--disable-component-update` | 0 | 16 |
| D `--disable-component-update` only | 5 | — |

Fix: `MAC_CHROMIUM_TMPDIR` to a dir under `/tmp` per print. First version used
`withr::local_tempdir()`, and the test's own check found the dir left with Chrome's
`SingletonSocket`: R's `unlink()` returns 1 on a Unix socket (reproduced with a Python-made
socket). `file.remove()` removes it. Mutants: no override, 5 new entries (red); no
`file.remove()`, the `/tmp/chef-*` dir left (red).

## code-check enumeration (round 3, reproduced 2026-11-19)

Mechanism: "One fact derived twice" (code-check.md): chef re-derives which columns
kableExtra's `column_spec()` can style. Rounds 1 and 2 were instances (header counted; spanning
cells dropped). The set the mechanism reaches, nine choices, each checked against kableExtra
1.4.0's `column_spec_html()`, `read_kable_as_xml()`, `dfs()`, `xml_tpart()`:

| choice | kableExtra | chef_kable_ncol() | agree |
|---|---|---|---|
| parser options | read_html(RECOVER, NOERROR) | same | yes |
| input string | as.character(x) | paste(collapse = "\n"), `out` is one string | yes |
| which table | dfs: first in document order | `(//table)[1]` | yes |
| which tbody | first child named tbody | `tbody[1]` | yes (two tbodies: kableExtra fails on any column, #41) |
| rows | element children of tbody | `/*` | yes |
| cells | element children of a row | `xml_length()` | yes |
| over rows | jth child of every row | min over rows; cell-less rows left out (#41, accepted) | yes |
| header | include_thead = FALSE: not read | read only for the fallback message | yes |
| where `out` is read | column_spec() after footnote() | before footnote(); footnote() adds only tfoot, counts identical (reproduced: 3/3, 4/4, 4/4) | yes |

The test "the column count is the last column column_spec() accepts" checks the count against
the real `column_spec()` over eight shapes plus the empty row, so a kableExtra that counts
differently fails it. Round 3's differential probe (14 shapes x footnote x output x columns 1-6):
chef never stops on a column `column_spec()` accepts.
