# Code check, round 2: backlog pass 2026-12-29 (#124)

Read at 7128635 against `origin/main` 258d62f, 2026-12-29.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`, by heading, 6 of 142: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "`package_version()` errors on a pre-release version string", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree", "Tests that silently do not run". 136 not read.
- `code-check-shell.md`, by heading, 11 of 79: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh` CLI", "Git plumbing calls whose default answers a different question", "Assert capabilities, not versions — a tool upgrade can remove one silently", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments", "A `git push` can land and still report failure, so confirm the ref rather than the exit code", "awk `==` compares version strings as numbers, so `1.1` matches `1.10`", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "`a && b || c` runs `c` when any step before the `||` fails", "A list read page by page repeats an item when the list grows between pages". 68 not read.
- `code-check-spatial.md`, by heading: 0 of 103; the diff uses no spatial tool.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without table rows, and 6 others: "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Do not write to an artifact a human is testing on", "Secrets in Committed Files". The rest not read.

index, diff and changed files read from file

## Clean

No issues found.

## What round 1 did not probe

- **Batch 22's instructions, followed as written.** Each edit has its target on `origin/main`: the floor (`DESCRIPTION` line 36), the CSV sentence (`R/chf_lt.R` lines 67-68, `man/chf_lt.Rd` line 109), and in `research/table-functions.md` the entry, its table, the release sentence, the Imports line and the `**Verified:**` dates. The promised result is reachable: lt's development export drops the tags from a column named in `html_cols`, and its tag-stripping line run in node on the two cells of #115's reprex gives `a` and `b`. That is the line alone, not a browser read; the browser read on record is the research table's, for lt 1.0.3.
- **Other statements of the CSV limit or the lt floor on `origin/main`.** Searched every tracked file outside `planning/`. The only others are released `NEWS.md` entries (0.4.5 and 0.4.3), which are history and stay. The README, the article, `CLAUDE.md` and the tests state neither, so the Touches line is complete.
- **Text a later session acts on.** The parser reads move 17 as waiting and lists its wait as one checked by hand. With the state cell set to `open` on a copy, the next move is `/planning-init #122`. #122's body agrees with the file (the parser's umbrella check prints no difference), and its proposed steps match batch 22's.
- **Round 1's fix.** The cut sentence is gone from `planning/backlog.md` and from `SECTION`, and the script still reproduces the file.

## Claims

Sentences split by script from the added lines. "lt compare" is `v1.0...HEAD` in `yihui/lt`: 4 commits, the last on 2026-12-24.

### planning/backlog.md

| # | claim | source | verdict |
|---|---|---|---|
| 1 | Verified 2026-12-29 against 7 open issues | the frozen set; 4 are open now, 3 closed since | held |
| 2 | #122 was not placed, was split from move 16, has no comments; no activity on the singles | #122's body and count; #12 and #36 last updated 2026-12-18, 0 comments | held |
| 3 | CRAN has lt 1.0, published 2026-12-19; the development version is 1.0.3, NEWS headed 1.1, and holds the CSV change; #122 waits on a release | crandb and CRAN's `DESCRIPTION`; lt's `DESCRIPTION` and `NEWS.md`; lt's pull request merged 2026-12-24 | held |
| 4 | the text #122 edits is on `origin/main`, written by move 16 | the lines above; PR #123's changes | held |
| 5 | lt changed its export script, two lines of `lt.js`, documentation and tests; not its filters or icons, still unencoded | lt compare; the two lines concern spanner footnote marks and exported helpers; the stylesheet holds 5 raw SVG URLs | held |
| 6 | move 16 merged between the report and the writing, and closed three of the 7 | PR #123 merged 17:47 UTC, after the 17:37 freeze; #115, #116, #120 closed with it | held |
| 7 | `research/table-functions.md` flagged at 3,458 words, no issue filed | research check re-run: 3,458, the only file flagged; no such open issue | held |
| 8 | nothing in flight edits the files #122 names | no open pull request in this repo; both searches re-run: the other hits are issues and one pull request in other repos | held |
| 9 | the sweep's own issue is #124 | issue #124 | held |
| 10 | Moves row 17 | parser: waiting, 7 cells, lane A, no `waits on`, `sonnet` | held |
| 11 | Order row 22: waits on an lt release; its own issue is its umbrella | parser: batch 22, move 17, umbrella #122, member #122 | held |
| 12-14 | section 22, its carry line | the Moves row; a tick on a copy marks the row and the carry line | held |
| 15 | Touches: 5 files | each exists and holds text the batch edits | held |
| 16 | with lt 1.0, the floor, the CSV gives the source; the development version gives text | `DESCRIPTION`; the research table; lt's export script | held |
| 17 | floor, help-page bullet, `NEWS.md`; the bullet then names only the checklist and the typed condition | `R/chf_lt.R` lines 65-70 | held |
| 18 | what is brought up to date in the research file | its lines 3, 35-44 and 55 | held |
| 19 | the wait is checked at crandb and in the release's NEWS | the address answers with `Version` 1.0; the NEWS line exists in the development version | held |
| 20 | move 16 wrote the bullet and the table | as 4 | held |
| 21 | Done when: the reprex gives `a` and `b` and no tag, and the rest | #115's reprex; the node run above; the research table | held |
| 22 | #115 was answered at move 16's plan gate; chef leaves the filters to lt | move 16's archived plan; #115's body | held |
| 23-24 | no gate; member #122 | #122's body asks no decision | held |
| 25-27 | #115, #116, #120 closed 2026-12-29 by PR #123 | their closing times; the pull request's closing lines | held |

### planning/active/task_plan.md, "Changed at the go" and Phase 1

| # | claim | source | verdict |
|---|---|---|---|
| 1 | move 16 merged 2026-12-29 (v0.4.5) before the pass was written | PR #123; `DESCRIPTION`; the commit order | held |
| 2 | move 17 waits on the lt release alone; its row, the Order row, batch 22 and #122's line no longer name move 16 as a wait | the file; #122's body | held |
| 3 | three issues listed under `## Closed and transferred` | the file | held |
| 4 | the research file is flagged, no issue filed | as 7 above | held |
| 5 | lt on CRAN is still 1.0 | CRAN, read again | held |
| 6 | batch 22 no longer says the check can fail for a day; the check reads CRAN beside Posit Package Manager and takes the newer version | the file; the 2026-12-19 pass's archived round 1, which measured the same; not re-run here | held |
| 7 | Phase 1's steps as ticked | the merge precedes the pass; the script's output is the file; #122 carries the line; the commit message matches | held for what is visible here; the scan's own run is not |

### planning/active/progress.md, last entry

| # | claim | source | verdict |
|---|---|---|---|
| 1 | merged `origin/main` with move 16 in it | f371e0a | held |
| 2 | 3 frozen issues closed, 5 files of batch 22 touched, 1 research file flagged | issue states; the diff 5070580 to `origin/main` lists all 5; the research check | held |
| 3 | all 7 placed; move 17 ticks on a copy; no lane clash; no free move | parser re-run: only #124 is unplaced, the sweep's own; lanes print nothing | held |
| 4 | #122's body carries the wait | #122's body | held |

## The script

`backlog_edits.py` over `origin/main`'s file gives the branch's `planning/backlog.md` byte for byte. A second run refuses, exits 1 and leaves the file unchanged.

## Private text

None found in the added lines. Kinds searched: home paths, network addresses and ports, credentials.
