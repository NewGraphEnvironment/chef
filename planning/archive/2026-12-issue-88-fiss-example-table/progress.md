# Progress — Bundle FISS stream sample sites as the example table, replacing the PSCIS crossings (#88)

## Session 2026-12-03

- Plan-mode exploration — phases approved by user
- Created branch `88-bundle-fiss-stream-sample-sites-as-the-e` off origin/main
- Scaffolded PWF baseline from issue #88 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-03
- Baseline on 4a5064f: `[ FAIL 0 | WARN 13 | SKIP 1 | PASS 925 ]`.
- PSCIS CSV moved to `tests/testthat/fixtures/`, read through `test_path()`; five research probes read `research/table-engine/table.csv`. Tests on the commit, in a worktree: `[ FAIL 0 | WARN 13 | SKIP 1 | PASS 925 ]`, the same.
- Commits: 132c50e

## Phase 2, 2026-12-03
- `data-raw/testdata_fiss.R` built `inst/testdata/fiss_sample_sites.csv`: 120 rows, 11 columns, long comments of 604, 720 and 1,398 characters, surveyed 1998-07-30 to 2001-10-02; header with widest row 485.2 px at 9 px, 631.6 at 12. A second run wrote the same bytes (md5 6d57156f…).
- `test-testdata.R` pins the shape and the widths; #88's body carries the gate decisions.
- Commits: a0ddf64

## Phase 3, 2026-12-03
- Examples, `chf_font()` note (fits up to about 11 px: the header with its widest row crosses 589 px at 11.13 px), README, Get started article and NEWS moved to FISS; the Plan review (review-plan.md) folded in: the test pins the 11 px bound and checks every row fits a page at 9 px.
- Examples run clean; the article renders.
- Commits: 8cdaa2e

## Phase 4, 2026-12-03
- Render helpers take the caption, id and text columns (PSCIS defaults); `vignette_paged.R` prints FISS: 120 rows on PDF pages 3-14 of 14, none split, caption "Table 1.1: Stream inventory sample sites."; the article checks the column count and 12 pages.
- Commits: 87ce9b7, e426a4e

## Code check round 1, 2026-12-03
- Two findings, both real: comments kept the catalogue's CRLF, so the build counted characters a reader never sees (the shortest long comment was 604 in memory, 601 read back); 22 sites repeated another in every column but the id, which hides a split from `rows_split()`. The build now turns CRLF into LF, drops repeated sites and checks the CSV as read back. Rebuilt: long comments 601, 713 and 1,391; surveyed 1997-08-16 to 2001-10-02; widths unchanged.

## Code check round 2, 2026-12-03
- One finding, inside round 1's fix: dropping exact repeats was a proxy. `rows_split()` cannot see a split after any row with no word of its own beyond the next row's and the header's (row 56, id 18597, was one). Its tokenizer is now `split_tokens()`/`rows_tokens()` in the helper, with `rows_split_blind()`; the build sources the helper, repicks until no row is blind and checks the read-back for none. `id_fiss` and `cols_text_fiss` live in the helper: `vignette_paged.R` reads both, the build `cols_text_fiss`.

## Code check round 3, 2026-12-03
- Mechanism (round 3): each round guarded a stand-in for "a split of this row would be seen"; `rows_split()` reads only the moved part of a row, so a split moving only words the next row shares goes unseen (sites 19004, 19012, 19022). That limit is `rows_split()`'s own, older than this branch and shared with the PSCIS print tests: filed as #89 rather than redesigning the helper here. The helper and build comments now say what is checked; `rows_split_blind()` stays, for rows whose split could never be seen.

## Code check round 4 (enumeration), 2026-12-03
- 85 claims enumerated from the diff and the repo's copies of changed facts; 81 held. Fixed the 4: the ranges comment in the build (the layer also holds zeros and pool depths in centimetres, not only placeholders); `rows_split_blind()` now checks the last row against the header, as `rows_split()` does (inside round 2's fix); `vignette_paged.R`'s comment on what the build reads (inside round 2's fix); three research probe comments that called the PSCIS table "bundled". The table rebuilt byte-identical (md5 1a62431b…).

## Code check round 5, 2026-12-03
- Three of round 4's fixes held, measured (`rows_split_blind()` on the CSV, the fixture, zero- and one-row frames and an all-header last row; `rows_split()` driven with mocked pages). The ranges comment was found short a second time (gradients over 100, long surveys, two more placeholders), so its claim is cut to what the code does rather than reworded a third time. Comment only; the CSV is unchanged.

## Validation, 2026-12-03
- Tests `[ FAIL 0 | WARN 13 | SKIP 1 | PASS 936 ]` at 5c9f122 (1f85f49 changes one comment in data-raw). R CMD check 0 errors, 0 warnings, 0 notes at 24d7841 (later commits: `rows_split_blind()`'s last row and comments, covered by the test run). lintr 0 lints. `pkgdown::check_pkgdown()` clean. Code check: 5 rounds, ended by enumeration.
- Filed #89: `rows_split()` misses a split that moves only words the next row shares.
