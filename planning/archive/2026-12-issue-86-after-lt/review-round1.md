## Checklist read

- index: in full (rule headings and first sentences of all four checklists).
- code-check.md: the prose of every H3 under `## Mechanisms` (14, table rows skipped) and "Documentation Staleness"; 24 other H3s not read in full.
- code-check-r.md: "`tempfile()` lives in the session tempdir, ...", "chromote waits on a private event loop, ...", "A `data-raw/` script must load the source tree, ..."; 133 headings not read in full.
- code-check-shell.md: none in full (index lines only; the diff adds no shell); 77 not read.
- code-check-spatial.md: none in full (the diff touches no spatial code); 101 not read.
- index, diff and changed files read from file.

## Checks run (in a scratch clone at cbd567d, since removed)

- `probe_pkgdown_as_is.R` re-ran with exit 0 and the same values as the committed CSV in the columns read back.
- `test-chf_caption.R`: 45 passed, 0 failed, 0 errors. `devtools::document()` left `man/` unchanged.
- `results.csv`: 23 control prints, all ok at 2.8 to 3.5 s; run dates match the new Verified line. Word counts 3,023 and 2,629 reproduce.
- #82's body does not repeat the claim in the first finding.

## Findings

- **[severity: bug]** planning/active/findings.md:26 — "The parked reading of '11 sticky cells' was wrong: ... they were lt's own sticky header cells, one per column" is false, and the committed CSV contradicts it (`sticky_head` 0 and `sticky_body` 0 on both `as_is` rows). On the built `as_is` page, at 1200 and 700 px, the lt table's only sticky element is its `THEAD`. The 11 sticky cells are the 11 header `TH`s of the `chf_kable()` table, made sticky by an inline style from kableExtra's `scroll_box()`, which survives without any CSS file. The same wrong model is in `research/table-engine/probe_pkgdown_as_is.R:18` ("sticky header cells in the lt table (lt's own header sticks to the top)"): lt sticks the `thead`, not the cells, so `sticky_head` counts only chef's frozen header cells. It matters because the sentence is recorded as a measurement and would be archived as one. The `as_is` verdict itself holds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:82 — "Written beside the table by chef (`chf_caption()`'s route, as for DT), the caption is numbered, resolves and prints on the first row's page." chef wrote nothing in that run: the harness's own chunk writes the caption with `cat()` (`research/table-engine/table-engine.Rmd:90-91`), and two paragraphs down the file says "none of chef's code ran on lt's markup". The original said "Written beside the table, ...: chef's `chf_caption()` route", which named the route without attributing the measured run to chef. The consolidation changed the meaning.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:93 — "`chf_caption()`'s DT-era tip asked for one, and is off by default since #81." The DT-era tip is not off by default; it no longer exists. #81 both turned `tip_flag` off and replaced the `tip_text` default (`R/chf_caption.R:59-60`). As written, a reader would expect `tip_flag = TRUE` to bring the sort-arrow instruction back.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: security]** planning/active/progress.md:13 and :17 — the Resume block records the local checkout path of this machine (kind: home-relative directory layout) in a public repo. The project rule is to write every file as public, and the machine-facts rule keeps such things out of `planning/`. The earlier going-public work replaced the same thing in #68's Resume block with a placeholder. The line came in with the baseline commit 4fcf635, which is already on the remote branch, so editing it now cleans the tree and the archive but not that commit's history.
  - **Rule:** none

- **[severity: fragile]** research/table-engine/probe_pkgdown_as_is.R:44 (also :198) — with no `build-dir`, `d` is a `tempfile()` under the session tempdir, so `stop(command, " failed; see ", log)` names an install or build log that R deletes as it exits, and the closing "built pages and screenshots under <d>" names a directory that is already gone once `Rscript` returns. A failed run then leaves nothing to diagnose unless it is re-run with a `build-dir`.
  - **Rule:** code-check-r.md "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete"
