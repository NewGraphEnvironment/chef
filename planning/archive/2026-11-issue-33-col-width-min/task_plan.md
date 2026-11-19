# Task: chf_kable(): a col_width_min outside the table's columns stops with kableExtra's error (#33), with #32

One move, one PR into `scaffold` (owner, 2026-11-19, in both issues' `## Order`): #33 and
[#32](https://github.com/NewGraphEnvironment/chef/issues/32) "Paged render tests leave Chrome
scratch directories in the macOS per-user temp dir".

**#33.** If we do this, a `col_width_min` naming a column the table does not have stops with a
message naming the argument; if we never do, the caller gets kableExtra's `attempt to select
less than one element in get1index <real>`, which names nothing they passed.

**#32.** If we do it, running the paged render tests on a Mac stops piling Chrome scratch
directories into the per-user temp dir. If we never do, every local `devtools::test()` adds two
or three more; R CMD check never sees them, so the folder just grows.

## Context (from plan-mode exploration, 2026-11-19)

`chf_kable()` has no checks on `col_width_min`; it goes straight to `kableExtra::column_spec()`
(`R/chf_kable.R:182-184`). Probed on kableExtra 1.4.0, a 3-column table:

| `col_width_min` | today |
|---|---|
| `c(0, 99, NA)`, `0` | `attempt to select less than one element in get1index <real>` |
| `4`, `99` | `subscript out of bounds` |
| `-1` | `invalid negative subscript in get1index <real>` |
| `NA` (logical), `TRUE`, `"b"` | `column must be numeric.` |
| `NA_integer_` | `Unexpected node type` |
| `2.5` | runs, silently column 2 |
| `numeric(0)`, `c(1, 1)`, `3` | runs |
| `4` with `row.names = TRUE`, or character row names | runs: the row-name column counts |
| any, with `format = "latex"` (99, 4, 0) | runs, kableExtra ignores it |

The column count must come from the built kable, not `ncol(dat)`: row names add a column.
`chf_kable_cells()` (`R/chf_kable.R:419`) parses the kable's cells with a `col` index, with no
header (`col.names = NULL`) and with no rows.

Beside it, not #33's: a zero-row table with any valid `col_width_min` stops with `subscript out
of bounds`, and bare `kableExtra::column_spec()` on a zero-row kable does the same.

`render_chf_kable()` (`tests/testthat/helper-render.R:39`) prints under `TMPDIR = tempdir()`
(#16), which confines Chrome's scratch dirs on Linux only; macOS Chrome writes them into
`getconf DARWIN_USER_TEMP_DIR` (`research/chrome-print-temp-files.md`). pagedown 0.24's
`chrome_print()` takes `work_dir` (the `--user-data-dir`) and `extra_args`, and unlinks
`work_dir` on exit. #34's `before`, `toc`, `intro` arguments stay as they are.

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-19:

1. **#33 stops, not drops.** `col_width_min` must be `NULL` or whole numbers from 1 to the
   kable's column count, no `NA`; anything else stops with
   `chf_kable(): col_width_min must be whole column numbers from 1 to <n>, the table's columns; got <values>.`
   (`call. = FALSE`). `2.5` now stops (it ran before, as column 2); `numeric(0)` and duplicates
   still run. The count is checked where the kable is HTML; a LaTeX kable gets the type checks
   only, since kableExtra accepts any column there. Roxygen `@param col_width_min` says so.
2. **The zero-row `column_spec()` error is filed as a new chef issue**, not fixed here: it is
   kableExtra's behaviour, so it goes through the upstream route, and whether chef skips
   `column_spec()` on a table with no body rows is that issue's call.
3. **#32 removes only what this print left, and only in the helper.** A short timebox first
   tries whether anything moves macOS Chrome's scratch dirs (an env var or flag). Failing that,
   the helper lists `com.google.Chrome.*` in the per-user temp dir before the print and removes,
   after it, the dirs that are new **and** whose `SingletonSocket` no process holds open
   (`lsof`), so another session's Chrome printing at the same moment keeps its own. Test-only
   code: nothing changes in the package itself.

## Phase 1: #33, check `col_width_min` (R/chf_kable.R)

- [x] Tests first in `tests/testthat/test-chf_kable.R`: each row of the probe table above stops
      with a message naming `col_width_min` and the column count (`0`, `99`, `ncol + 1`, `-1`,
      `NA`, `NA_integer_`, `TRUE`, `"b"`, `2.5`, `c(0, 99, NA)`), red on today's code
- [x] Tests that must stay green: `NULL`, `numeric(0)`, `c(1, 1)`, the last column, the row-name
      column (`row.names = TRUE`; character row names), a headerless kable (`col.names = NULL`),
      and a LaTeX kable with an out-of-range column (runs, as today)
- [x] Check in `chf_kable()` after `kable_styling()` and before `footnote()` (whose `tfoot`
      cell spans the columns): type checks first, then the count when `attr(out, "format") == "html"`.
      *Review 7:* the count is the narrowest of the header's last row and the body rows
      (`chf_kable_ncol()`), as `column_spec()` styles the jth cell of each; `max()` let a cell's
      own `<td>` under `escape = FALSE` through to kableExtra's error. LaTeX message: `…whole
      column numbers, 1 or more; got …` (review 8); `Inf` refused there too (review 9)
- [x] Roxygen `@param col_width_min`: whole column numbers counting a row-name column, and that
      anything else stops; `devtools::document()`
- [x] Restore the bug (comment the check) and watch the new tests go red, then green
      (red before the check; then a mutation per clause, each killed)
- [x] File the zero-row `column_spec()` issue (decision 2), linking #33: #41, which also takes
      a caption of several pieces (review 5: kableExtra reads the outer table, no body)

## Phase 2: #32, Chrome scratch dirs on macOS (tests/testthat/helper-render.R)

- [x] Measure: list `com.google.Chrome.*` (and the fetcher/unpacker names) in
      `getconf DARWIN_USER_TEMP_DIR` before and after one `render_chf_kable(read_pscis()[1:5, ], "paged")`;
      record the names and count in `findings.md`
- [x] Timeboxed probe for a Chrome-side override (env var, `extra_args` flag); record what was
      tried and what each did. *Review 1:* `MAC_CHROMIUM_TMPDIR` moves all of it;
      `--disable-component-update` changes nothing
- [x] Test first in `test-chf_kable.R`, beside #16's Linux test: macOS only, `skip_on_ci()`,
      no new `com.google.Chrome.*` in the per-user temp dir after one paged render; red on today's
      helper (*review 2, 10:* hidden files counted, Chromium and Edge prefixes and `scoped_dir`
      matched)
- [x] Implement in `render_chf_kable()`: the override if the probe found one, else the
      before/after removal of new dirs with no live `SingletonSocket` (decision 3), in an
      `on.exit`/`withr::defer` so a failed print cleans up too; the comment block at
      `helper-render.R:74-80` rewritten to say what each OS does. Done with the override, so
      decision 3's `lsof` filter and review 3-4 do not arise; the helper's own `/tmp` dir is
      removed with `file.remove()` first, since R's `unlink()` cannot remove Chrome's socket
- [x] Restore the bug and watch the new test go red, then green
- [x] Revise `research/chrome-print-temp-files.md`: the macOS measurement, the probe's result,
      what the helper now does, its header line (`Verified`, `Issues: #16, #32`) and the
      "Not done" paragraph; update its row in `research/README.md`

## Owed at the end (reported, done after merge)

- [ ] Close #33 and #32 by hand once the PR merges into `scaffold` (closing keywords do nothing there)
- [ ] #12 (List of Tables) is the next move on `R/chf_kable.R`

## Validation

- [x] Tests pass: `devtools::test()` (the paged tests run locally, where Chrome is): 508 passed, 0 failed, 1 skipped (Linux-only #16 test) at 7436364
- [x] `lintr::lint_package()` adds nothing against `origin/scaffold` (0 vs 0)
- [x] `/code-check` clean (once over the branch with `/code-check branch`, three-round floor): 3 rounds, ended by enumeration (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion, then `/gh-pr-push` into `scaffold`

**Verification:** #33 by the red-then-green tests over every probed value and the count read
from a row-name kable; #32 by listing the per-user temp dir before and after one paged render,
by hand and as the new test, and by running the test against the old helper to see it red.
