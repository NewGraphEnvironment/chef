## Checklist read

- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped, long lines cut at 700 characters); outside them the opening part of 3 headings ("Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers"); the other 22 H3 not read.
- `code-check-r.md`: 13 of 136 headings, the first 3,000 characters of each: `paste()` with a zero-length argument; `strsplit()` drops a trailing empty field; `match()` treats NA as a matchable VALUE; Long non-ASCII text; A `pkg::` call in a test; Under `R CMD check`, tests run from a temp dir; Tests that silently do not run; `expect_gt()` and friends; `expect_message(expr, regexp)`; testthat 3e `expect_message()`; `kable()` with no `format`; A `data-raw/` script must load the source tree; A `skip_if_not()` skips only its own block. 123 not read.
- `code-check-shell.md`, `code-check-spatial.md`: index only; the diff has no shell or spatial code.
- index and diff read from file; of the changed files, the helper from `output_text()` to `ids_missing()`, the new tests and the planning files were read whole, the two data-raw scripts and the probe through their diffs; the rest of `test-chf_kable.R` was not read

## Clean

No issues found.

## Round 3's fixes, each sentence checked

| sentence | checked by | verdict |
|---|---|---|
| helper 224: NFKC writes out "fi" and an ellipsis | `text_fold()` on both gives "fi" and "..." | true |
| helper 225-227: white space goes last, the no-break space included; NFKC can write a space of its own | "e.g.", a no-break space and "f" give "e.g.f"; a spacing accent becomes a space and a mark; with the steps swapped a space is left | true |
| helper 237: 0 only when each row's text prints on one page, bar a blank cut | the cuts below | true |
| test 1166: what is moved, added, skipped and lost, and where | the loops | true |
| task_plan 20: a difference is a split, bar the named text | the helper's own list | true |
| task_plan 55: the white-space step takes the no-break space | as for helper 225 | true |

## Probed and sound

- **Cuts at other heights.** On the stored PSCIS, example and low prints, the last 1 to 12 printed heights of each page were moved to the next page, and up to 6 heights above a page's first id were moved back. Of 432 cases, 29 read 0. In all 29 the moved text is exactly one or two whole rows with their ids, compared with the table's cells without using `rows_split()`. So no cut through a row read 0.
- **Stored prints.** The four unsplit prints read 0; with rows allowed to break, 13 and 12.
- **The new tests**, run with the stored prints in place of Chrome's: 65 expectations, none failed, none skipped.
- **lintr** on the five touched R files gives no lint. The repository's config leaves out `data-raw/`, so that says nothing of the two scripts there. Line 238 of the helper is 164 characters long; the config sets no limit.
- **Not checked:** a new Chrome print, a Linux print, and the old rule on the new tests (rounds 1 and 3 ran it).

## Noted, not a finding

- planning/active/task_plan.md:32 still says "0 only when every row prints whole", the wording round 3 narrowed in the helper. The two differ only for a row cut where it is blank, which no print has shown.
