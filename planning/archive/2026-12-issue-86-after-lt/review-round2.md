## Checklist read

- index: in full (rule headings and first sentences of all four checklists).
- code-check.md: the prose of every H3 under `## Mechanisms` (14, table rows skipped) and "Documentation Staleness"; 24 other H3s not read in full.
- code-check-r.md: "`tempfile()` lives in the session tempdir, ...", "chromote waits on a private event loop, ...", "A `data-raw/` script must load the source tree, ...", "testthat counts an uncaught error ...", "`system2(stdout = TRUE)` warns on a non-zero exit ..."; 131 headings not read.
- code-check-shell.md: none in full (index lines only; the diff adds no shell); 77 not read.
- code-check-spatial.md: none in full (the diff touches no spatial code); 101 not read.
- Changed files were read from the worktree and the diff hunks, not from the bundled `changed` file.
- index, diff and changed files read from file.

## Checks run (in a scratch clone at 0624e8f, since removed)

- `probe_pkgdown_as_is.R`, with a build-dir: exit 0; all six rows match the committed CSV in every column but `run_utc`.
- Sticky elements counted per table on the built pages: the `chf_kable()` table has 11 header cells sticky by inline style; the lt table has its `thead` plus 3 header and 30 body cells on the control page, and its `thead` alone under `as_is`.
- The control page's six `chef_files/` tags are chef's, `chf_lt`'s and kableExtra's (kePrint, lightable); the `as_is` page has none. pkgdown 2.2.0's article template and `?build_articles` read as cited.
- `research/table-engine.md` against `origin/main`: table rows and headings identical; 2,637 words by the awk recipe, per section as `findings.md` states; control prints, print times, run dates and `results.csv` columns as the text states.
- The five fixes from round 1 are present in the tree and read true.

## Clean

No issues found.
