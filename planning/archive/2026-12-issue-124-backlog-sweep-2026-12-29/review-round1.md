# Code check, round 1: backlog pass 2026-12-29 (#124)

Read at 52d35b8 against `origin/main` 258d62f, 2026-12-29.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`, by heading, 5 of 142: "Two repos pinning the same remote at different tags is an unsolvable install", "pak Behavior", "Reproducibility", "`package_version()` errors on a pre-release version string", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree". 137 not read.
- `code-check-shell.md`, by heading, 11 of 79: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh` CLI", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments", "A `git push` can land and still report failure, so confirm the ref rather than the exit code", "awk `==` compares version strings as numbers, so `1.1` matches `1.10`", "A list read page by page repeats an item when the list grows between pages", "Assert capabilities, not versions — a tool upgrade can remove one silently", "`a && b || c` runs `c` when any step before the `||` fails". 68 not read.
- `code-check-spatial.md`, by heading: 0 of 103; the diff uses no spatial tool.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without table rows, and 5 of the other 25: "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Do not write to an artifact a human is testing on". 20 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:262 and planning/active/backlog_edits.py:42 (the `SECTION` text it writes) — "Posit Package Manager, which the shared check workflow installs from beside CRAN, listed lt 1.0 a day after CRAN did, so the check can fail for a day after a release." The first half holds. The conclusion is false: the check has CRAN as a second repository, and pak takes the newer version from there.
  - **Measured, 2026-12-29.** The check run on `main` at 258d62f (run 52583257185) prints both repositories in pak's status table: Posit Package Manager `latest`, and `https://cran.rstudio.com`. `pak::pkg_deps()` on a scratch package importing `lt (>= 1.0)`, with the Posit source snapshot of 2026-12-19 (which holds lt 0.5) beside CRAN, resolves lt 1.0 from `cran.rstudio.com`. With that snapshot alone it stops with "Can't install dependency lt (>= 1.0)". The same pair with the Ubuntu noble snapshot resolves the same way beside CRAN.
  - **Already found once.** `planning/archive/2026-12-issue-105-backlog-sweep-2026-12-19/review-round1.md:58` reported the same claim as false in batch 17's text, and that pass dropped it. This sentence brings it back.
  - **Why it matters:** the session that builds move 17 would hold its push for a day that is not needed, or read a real `R CMD check` failure in the first day as repository lag and wait it out.
  - **Fix:** drop the sentence, or keep only that Posit Package Manager can list a release a day late and the check then takes it from CRAN. Change both files, so the script still reproduces the pass. `task_plan.md:43` holds the same sentence inside the dated Report, which stays as it is.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else. The other claims hold, the table parses, every open issue is placed, and the script behaves as its docstring says.

## Claims

Sentences split by script from the added lines. "lt compare" is `v1.0...HEAD` in `yihui/lt`.

### planning/backlog.md

| # | claim | source | verdict |
|---|---|---|---|
| 1 | Verified 2026-12-29 against 7 open issues | the frozen set (7); 4 are open now, 3 closed by PR #123 | held |
| 2 | #122 was the open issue not placed, split from move 16, no comments | issue #122: "Filed by backlog move 16", 0 comments; absent from `origin/main`'s file | held |
| 3 | no activity on the singles since the last pass | #12 and #36: updated 2026-12-18, 0 comments | held |
| 4 | CRAN has lt 1.0, published 2026-12-19 | crandb: 1.0, 2026-12-19 | held |
| 5 | lt's development version is 1.0.3, NEWS headed 1.1, and writes raw-HTML cells to CSV as text | its `DESCRIPTION`, `NEWS.md` and the new export test | held |
| 6 | the text #122 edits is on `origin/main`, written by move 16 | `R/chf_lt.R` 65-70, `man/chf_lt.Rd` 109, `research/table-functions.md` 35-44 | held |
| 7 | lt changed its export script, two lines of `lt.js`, documentation and tests since 1.0 | lt compare: `lt-export.js`, `lt.js` +2 -2, NEWS, an example, the site, three tests (and `DESCRIPTION`'s version) | held |
| 8 | its filters and icons are unchanged, the icons unencoded | lt compare lists no `lt-interactive.*` or `lt-query.js`; the stylesheet holds 5 raw `<svg` URLs | held |
| 9 | move 16 merged between the report and the writing, and closed three of the 7 | freeze 17:37 UTC, merge 17:47, pass 20:25; #115, #116, #120 closed 17:47 | held |
| 10 | `research/table-functions.md` is flagged at 3,458 words, with no issue filed | research check re-run: `words=3458 FLAG words`; no such open issue | held |
| 11 | nothing in flight edits the files #122 names | both searches re-run: no open pull request in this repo; hits elsewhere edit other repos; lt's three open pull requests are on other subjects | held |
| 12 | the sweep's own issue is #124 | issue #124 | held |
| 13 | Moves row 17: number, umbrella, batch, count, waiting state, lane, waits on, model | parser `list`: waiting, 7 cells; `next` and `free` print none; it ticks on a copy | held |
| 14 | Order row 22: 1 issue, waits on lt, its own umbrella | parser `members`: batch 22, move 17, #122 | held |
| 15 | section 22 is carried by move 17, #122 | the Moves row | held |
| 16 | Touches: 5 files | each exists and holds text the batch edits; no test, vignette or README reads the CSV of an HTML column | held |
| 17 | with lt 1.0, the floor, the CSV gives the HTML source | `DESCRIPTION` line 36; the table in `research/table-functions.md` | held |
| 18 | the development version writes it as text | as 5 | held |
| 19 | the help-page bullet then names only the checklist and the typed condition | `R/chf_lt.R` 65-70: those two and the CSV are the limits it names | held |
| 20 | in the research file: the entry's versions and dates, table, release sentence, Imports line, `**Verified:**` dates | lines 35, 37-42, 44, 55 and 3 | held |
| 21 | the wait is checked by crandb's version and that release's NEWS | the address answers, with `Version` | held |
| 22 | move 16 wrote the bullet and the table | PR #123's files | held |
| 23 | Posit Package Manager is installed from beside CRAN, and listed lt 1.0 a day after | `use-public-rspm: true`; dated snapshots: 0.5 on 2026-12-19, 1.0 on 2026-12-20 | held |
| 24 | so the check can fail for a day after a release | pak resolves lt 1.0 from CRAN beside the older snapshot | **false** (finding 1) |
| 25 | Done when: #115's reprex gives `a` and `b` and no tag | #115's body: cells `<code>a</code>` and a link reading `b` | held |
| 26 | #115 was answered at move 16's plan gate; chef leaves the filters to lt | move 16's archived plan, line 16; #115's body | held |
| 27 | no gate; member #122 | #122's body asks no decision | held |
| 28-30 | #115, #116 and #120 closed 2026-12-29 by PR #123 | their states and closing times; the pull request merged | held |

### planning/active/task_plan.md, "Changed at the go" and Phase 1

| # | claim | source | verdict |
|---|---|---|---|
| 1 | move 16 merged 2026-12-29 (v0.4.5), before the pass was written | PR #123, the release, the commit times | held |
| 2 | move 17 waits on the lt release alone; its row, the Order row and #122's line no longer name move 16 | the file; #122's body; the parser's umbrella check prints no difference | held (#122's line is on GitHub, not written by the script) |
| 3 | three issues listed under `## Closed and transferred` | the file | held |
| 4 | the research file is flagged and no issue is filed | as 10 above | held |
| 5 | lt on CRAN is still 1.0 | crandb, read again | held |
| 6 | Phase 1: frozen set, merge before the draft, re-read, scan, tick, lanes, #122's line, commit | f371e0a precedes 52d35b8; #122's body holds the line; the tick works on a copy; `lanes` prints no clash; the commit message matches | held for what is visible here; the scan's own run is not |

### planning/active/progress.md, last entry

| # | claim | source | verdict |
|---|---|---|---|
| 1 | merged `origin/main` with move 16 in it | f371e0a | held |
| 2 | 3 frozen issues closed, 5 files of batch 22 touched, 1 research file flagged | issue states; the diff 5070580..`origin/main` holds all 5; the research check | held |
| 3 | all 7 frozen issues placed | parser `unplaced` prints only #124, the sweep's own; the other three are closed and listed | held |
| 4 | move 17 ticks on a copy, no lane clash, no free move, waits on lt | parser re-run on a copy | held |
| 5 | #122's body carries the wait | #122's body | held |

## The script

- `backlog_edits.py` over `origin/main`'s file gives the branch's `planning/backlog.md` byte for byte.
- A second run refuses, names three markers, exits 1 and leaves the file unchanged.

## Private text

None found in the added lines. Kinds searched: home paths, host names and addresses, tunnels and ports, credentials.
