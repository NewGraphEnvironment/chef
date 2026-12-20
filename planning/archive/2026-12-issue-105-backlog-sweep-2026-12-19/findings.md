# Findings — Backlog sweep 2026-12-19 (#105)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

Comments: one, the dispatch claim. Nothing the owner said on an earlier report is open: the last sweep's plan records its one answer as taken in.

## Frozen set

#12
#36
#78
#80
#103
#105

## Measurements (2026-12-19, against `origin/main` at fdbb39e)

- Step 0: `NewGraphEnvironment/chef` is public; `planning/backlog.md` exists, moves 1 to 12 all ticked.
- Step 1: `research_check.sh` flags no file. 6 open issues; unplaced: #103 and the sweep's own #105.
- #103: `research/table-engine/probe_caption_low.R` line 229 `again = any(grepl("again", pages_text, fixed = TRUE))`; line 78 of the probe's prose holds "against". `results_caption_low.csv`: 49 rows, `again` TRUE in all, across `before` of 0, 3, 5, 7, 10 and 13. `rows_split()` in `tests/testthat/helper-render.R` (lines 274-278) finds the closing sentence as the words "After", "the", "table:" in a row.
- #78: `research/table-engine/check_outputs.R` writes `checks.csv` (line 253) and `checks_quarto.csv` (line 271) whole from `list.files()` of `out/`, `out/web/` and `out/typst/`. `run_engines.R` defines `write_row()` (line 139). Of the 83 committed PDFs outside `out/typst/`, 15 have no row in `checks.csv`: six kableExtra (#10's, as #78 says), six `wide_row_*` and `defer`, `mark`, `none`, which sit in subdirectories `check_outputs.R` does not list.
- #80: lt 1.0 on CRAN, published 2026-12-19, maintainer Yihui Xie, imports `xfun (>= 0.64)` (xfun 0.64 is on CRAN). lt's GitHub head: `DESCRIPTION` 1.0.1, commits `5b2ce67` "CRAN release v1.0" and `9067a5c` "start the next version" (2026-12-19). lt 1.0's NEWS: `lt_interactive()` defaults to `filter = "auto"`, `resize = TRUE` and page sizes `c(10, 25, 50, Inf)`; the download offers RTF beside CSV, a single format downloading directly; `lt_css(.class = )` rules scoped by `@scope`; `hide = TRUE` kept for now. chef's `chf_lt()` passes `filter = "auto"`, a pager ending in `Inf` and `download = list(formats = "csv")` (`R/chf_lt.R` lines 162-164). `DESCRIPTION`: `lt (>= 0.5.32)`, `xfun (>= 0.63)`, `Remotes: yihui/lt`. Last checks on `main`: R-CMD-check and pkgdown green on fdbb39e (2026-12-18 17:50 UTC); the cancelled pair on 977fda3 was superseded by them.
- #12, #36: no activity since the last pass but move 12's edits to their bodies (2026-12-18).
- Other repos: open issues and PRs in fpr and staticimports mentioning chef, and across the organisation for `yihui/lt`: fpr's forwarder issue says chef installs lt from GitHub until lt 0.6 is on CRAN (stale once move 13 merges); staticimports' forwarder issue cites lt 0.5.32 only as the version its runs used. An organisation code search finds `check_outputs.R` and `probe_caption_low.R` only in this repo. No chef track (`umbrella.sh list`).
- After the Plan review: `research/table-functions.md` line 43 says lt comes from `Remotes: yihui/lt` until lt 0.6 is on CRAN; staticimports' forwarder issue carries the same sentence as fpr's (line 96 of its body); `probe_typst_columns.R` lines 39-41 cut `check_outputs.R` at the first `^pdfs <- sort` line; Posit Package Manager served lt 0.5 for source and Ubuntu noble at 18:15 UTC; `checks.csv` 166 rows (98 web), `checks_quarto.csv` 129 (13 web), the `file` column unique in both; `results_caption_low_cases.csv` and `results_caption_low_fork.csv` carry `again` too, 42 rows each, 2 FALSE.
- Step 4: frozen 6; `lanes` over the draft prints `FREE 13 14`, no `LANES-NEW` line; `unplaced` over the draft prints only #105 (exempt); the draft and both umbrella bodies pass `public_leak_scan` with the repo's own name masked.

## Draft of the append

The changes the build makes to `planning/backlog.md`, as a diff from `origin/main` at fdbb39e (`+` lines added, `-` lines removed; context is the line each follows: the `**Verified:**` block goes after the 2026-12-17 one, the Moves rows after move 12's, the `## Order` rows after row 16, the two sections just before `## Singles`). #9013 and #9014 are stand-ins for the umbrellas step 7 files.

```diff
+**Verified:** 2026-12-19 against 6 open issues · **Produced by:** a read of the open issue the file did not place (#103) and its comments, and the singles' activity since the last pass (none but move 12's edits to two bodies) · #103's premise read on `origin/main`: `probe_caption_low.R` sets `again` from any "again" in the pages' text, and its own prose holds "against"; `again` is TRUE in all 49 rows of `results_caption_low.csv` · #78's premise read on `origin/main`: `check_outputs.R` still rewrites `checks.csv` and `checks_quarto.csv` whole from the files on disk, and six committed kableExtra PDFs still have no row · lt 1.0 published on CRAN on 2026-12-19, so #80 waits no longer, and it leaves the singles with #78 · `research_check.sh`: no file flagged · open issues and pull requests searched in the fpr and staticimports repos and across the organisation for lt: both repos' open forwarder issues say chef installs lt from GitHub, a sentence the lt move makes stale · Posit Package Manager, which the shared check workflow installs from, still serves lt 0.5 on 2026-12-19 · the sweep's own issue, #105
+
+| - [ ] 13 | #9013 | 17: lt from CRAN (1 issue) | open: start here | A | — | sonnet |
+| - [ ] 14 | #9014 | 18: the research harness's result files (2 issues) | open | B | — | sonnet |
+| 17 | #9013 | lt from CRAN: #80 | 1 | — | likely | lt 1.0 is on CRAN, and lt's GitHub head, which chef's checks install, has moved on to the next version |
+| 18 | #9014 | The research harness's result files: #78, #103 | 2 | #78: whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv` | — | two one-script fixes that need the same harness setup (pdftools, the committed PDFs), read by no package code: one plan, PR and review for both |
+### 17. lt from CRAN
+
+- [ ] Carried by move 13, #9013
+
+**Touches:** `DESCRIPTION`, `NEWS.md`, `research/table-functions.md`; the bodies of the fpr and staticimports forwarder issues, edited on GitHub
+
+lt 1.0, on CRAN since 2026-12-19, carries what `chf_lt()` uses (`filter = "auto"`, the `@scope` rules of `lt_css()`, a pager size of `Inf`, `download = list(formats = "csv")`). `DESCRIPTION` drops `Remotes: yihui/lt` and raises the floor to `lt (>= 1.0)`; `xfun (>= 0.63)` stays, since lt 1.0 itself requires 0.64. `NEWS.md`, which opens with the 0.4.2 release, gains a development heading and a bullet saying lt now installs from CRAN. `research/table-functions.md`'s Imports line, which says lt comes from `Remotes: yihui/lt` until lt 0.6 is on CRAN, is brought up to date. The fpr and staticimports forwarder issues each say chef installs lt from GitHub; both bodies are edited on GitHub before the PR merges, worded true on both sides of the merge, and the build checks both. Before pushing, the build waits until Posit Package Manager, which the shared check workflow installs from, lists lt 1.0 (it served 0.5 on 2026-12-19), or the check cannot resolve the new floor. Done when the PR's `R CMD check` passes with lt from CRAN and `pak::pkg_deps()` on the branch resolves lt 1.0 from CRAN, so the README's install line still works. `CITATION.cff` is rewritten by the citation workflow on the merge, not by the build. No gate. Members: #80.
+
+### 18. The research harness's result files
+
+- [ ] Carried by move 14, #9014
+
+**Touches:** `research/table-engine/check_outputs.R`, `research/table-engine/probe_caption_low.R`; `research/table-engine/checks.csv` and `research/table-engine/checks_quarto.csv` only if a run is committed
+
+`check_outputs.R` rewrites `checks.csv` and `checks_quarto.csv` from the files on disk, so a run on a machine without the gitignored web pages or a Quarto install drops their rows. It merges by the `file` column instead (unique in both files), keeping every row whose input it did not read this run, as `run_engines.R`'s `write_row()` keeps the rows it did not write, and keeping the file's row order. Proved by a run in a fresh worktree, which has no web pages: the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv` stay, and any re-read row whose values change is reported, not committed silently. `probe_typst_columns.R` loads `check_outputs.R`'s functions by cutting its source at the first line starting `pdfs <- sort`, so that line stays the start of the file loop. `probe_caption_low.R`'s `again` column also matches "against" in the probe's own prose; it matches the closing sentence instead, as `rows_split()` in the test helper finds "After the table:", proved by one subset run to a temporary file (the full probe is not re-run, since no page in the research reads `again`, in this file's results or the two sibling results files that carry it). Gate: whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv`; under a merge by key a run adds them unless the code leaves them out on purpose, and six rows added can be removed later. Members: #78, #103.
+
-- #80: drop `Remotes: yihui/lt` once lt 0.6 is on CRAN; waits on that release, outside this repo (model: sonnet).
-- #78: the research harness's `check_outputs.R` drops committed rows whose inputs are missing; a one-script fix with no shared cost (model: sonnet).
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
