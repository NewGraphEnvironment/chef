# Code check, round 3: backlog pass 2026-12-29 (#124)

Read at 7128635 against `origin/main` 258d62f, 2026-12-29.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`, by heading, 5 of 142: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "`package_version()` errors on a pre-release version string", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree". 137 not read.
- `code-check-shell.md`, by heading, 8 of 79: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh` CLI", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments", "awk `==` compares version strings as numbers, so `1.1` matches `1.10`", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages". 71 not read.
- `code-check-spatial.md`, by heading: 0 of 103; the diff uses no spatial tool.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without table rows, and 4 of the other 25: "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it". 21 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:262 and planning/active/backlog_edits.py:42 (batch 22's text), with the same words at planning/backlog.md:23 — "lt's development version writes it as text" is wider than what lt does. The export removes the tags and leaves character references as they are in the source, so a cell that shows `Smith & Sons` from `Smith &amp; Sons` still reaches the CSV as `Smith &amp; Sons`.
  - **Measured, 2026-12-29.** lt's two `inst/www/lt-export.js` files (tag `v1.0`, and head `b9a4ed9`, 1.0.3) were run in Node on one HTML column, through their own `text("csv", ...)`, with lt's footnote helpers stubbed:

    | cell | lt 1.0 | lt 1.0.3 |
    |---|---|---|
    | `<code>a</code>` | the source | `a` |
    | `<a href='https://example.com'>b</a>` | the source | `b` |
    | `Smith &amp; Sons` | the source | `Smith &amp; Sons` |
    | `p &lt; 0.05` | the source | `p &lt; 0.05` |
    | `<b>x&nbsp;y</b>` | the source | `x&nbsp;y` |

    The code agrees: its `plain()` replaces `<br>` and strips `<[^>]*>`, and nothing in the file decodes a reference. lt's own manual says only that "HTML tags in `lt_html()` columns are removed". "Into text" is the wording of lt's NEWS.
  - **Why it matters:** the batch has move 17 take the whole CSV sentence out of the help page's limit and say so in `NEWS.md`. Its proof cannot show the gap: #115's reprex holds only `<code>a</code>` and a link reading `b`, so it passes and chef then documents the CSV as plain text. A report whose HTML cells escape `&` or `<`, as HTML needs, still downloads the references with no limit named.
  - **Fix:** in batch 22, say that lt's development version removes the tags and leaves references such as `&amp;`. Have the browser read include one cell holding `&amp;`, and have the help page keep that part as a limit if the release still leaves it. Change `backlog_edits.py` with it, and #122's body, whose opening promises "the words its cells show". The wait, the state cell and the floor are not affected.
  - Not text an earlier round changed.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

Nothing else.

## The mechanism behind round 1's finding

A statement about how another system behaves was reasoned from something near it (a repository's lag, a changelog line) and written as fact, without running the case. Every place it reaches in this diff:

| # | statement about another system | measurement | verdict |
|---|---|---|---|
| 1 | lt 1.0 writes an HTML column's source to the CSV | the v1.0 script run here; the browser read in `research/table-functions.md` | held |
| 2 | lt's development version writes it as text | the same script at head, run here | **too wide** (finding 1); it came from lt's NEWS and a reprex with no reference in it |
| 3 | lt's change did not reach its filters or icons | the compare `v1.0...HEAD` lists neither `lt-interactive.js` nor `lt-interactive.css`; the stylesheet at head holds 5 raw `<svg` URLs | held |
| 4 | CRAN has lt 1.0 only | crandb: 1.0, published 2026-12-19 | held |
| 5 | the wait can be read at the crandb address | the address answers with `Version` | held |
| 6 | lt's NEWS wording may change before the release | none possible; written as a possibility | held |
| 7 | after the edit the bullet "names only the checklist and the typed condition" | true of 1.0.3 (the research table); none for a release not yet made | held for 1.0.3 |
| 8 | the check reads CRAN beside Posit Package Manager and takes the newer version from it (round 1's added bullet) | the run on `main` at 258d62f lists both repositories; `pak::pkg_deps()` for `lt (>= 1.0)` with Posit's 2026-12-19 snapshot (lt 0.5) beside CRAN gives 1.0 from CRAN; with that snapshot as CRAN it stops with "Can't install dependency lt (>= 1.0)" | held |
| 9 | the parser reads row 17 as waiting, and a tick closes it and batch 22 | run on a copy: `list` waiting, `next` and `free` NONE, `tick` flips both lines | held |
| 10 | #115, #116 and #120 closed by PR #123's merge | merged 17:47:31 UTC; the three closed 17:47:32 to 17:47:33 as completed | held |

Round 1's cut is complete: the sentence is in neither `planning/backlog.md` nor `backlog_edits.py`. It remains only in task_plan.md's dated Report.

## Claims

Sentences split by script from the added lines.

### planning/backlog.md

| # | claim | source | verdict |
|---|---|---|---|
| 1 | verified 2026-12-29 against 7 open issues | the frozen set; 4 open now, 3 closed by PR #123 | held |
| 2 | #122 was not placed, split from move 16, no comments; no activity on the singles since the last pass | #122: "Filed by backlog move 16", 0 comments; #12 and #36 last updated 2026-12-18, 0 comments | held |
| 3 | #122's premise read on CRAN and in lt's development version | re-read here | held |
| 4 | CRAN has lt 1.0 of 2026-12-19; development version 1.0.3, NEWS headed 1.1, holds the change; #122 waits on a release | crandb; lt's `DESCRIPTION`, `NEWS.md` and export script | held, but for "as text" (finding 1) |
| 5 | the text #122 edits is on `origin/main`, written by move 16 | `R/chf_lt.R` 65-70, `man/chf_lt.Rd` 107-109, `research/table-functions.md` 35-44 | held |
| 6 | what lt changed since 1.0: export script, two lines of `lt.js`, documentation and tests; not filters or icons | the compare: `lt-export.js`, `lt.js` +2 -2, NEWS, an example, the site, three tests, and `DESCRIPTION`'s version | held |
| 7 | move 16 merged between the report and the writing, and closed three of the 7 | park commit 17:38 UTC, merge 17:47, pass 20:25 | held |
| 8 | `research/table-functions.md` flagged at 3,458 words, no issue filed | research check re-run: `words=3458`, FLAG; none among the open issues | held |
| 9 | nothing in flight edits the files #122 names | no open pull request here; the searches re-run find items that edit other repos; lt's three open pull requests are on other subjects | held |
| 10 | the sweep's own issue is #124 | issue #124 | held |
| 11 | Moves row 17 | 7 cells; waiting; lane A; no `waits on`; `sonnet` | held |
| 12 | Order row 22 | 7 cells; one issue; its own umbrella | held |
| 13-15 | section 22's heading and carry line | the parser's `members`: batch 22, move 17, #122 | held |
| 16 | Touches: five files | each exists and holds text the batch edits | held |
| 17 | with lt 1.0, the floor, the CSV gives the source; the development version writes text | `DESCRIPTION` line 36; the runs above | first half held; second **too wide** (finding 1) |
| 18 | the batch raises the floor, takes the CSV sentence out, adds a NEWS bullet | each has its target on `origin/main` | held as instructions; taking the whole sentence out rests on finding 1 |
| 19 | the research entry's versions, dates, table and release sentence; the Imports line; the `**Verified:**` dates | `research/table-functions.md` lines 35 to 44, 55 and 3 | held |
| 20 | the wait is checked by crandb's version and that release's NEWS; the browser read decides | the address answers; the NEWS line exists at head | held |
| 21 | move 16 wrote the bullet and the table | PR #123 | held |
| 22 | Done when: the reprex gives `a` and `b` and no tag, and the rest | the run above gives `a` and `b`; #115's body | held, and it cannot show finding 1 |
| 23 | #115 was answered at move 16's plan gate; chef leaves the filters to lt | move 16's archived plan, line 16; #115's body | held |
| 24-25 | no gate; member #122 | #122's body asks no decision | held |
| 26-28 | #115, #116 and #120 closed 2026-12-29 by PR #123 | their states and closing times | held |

### planning/active/task_plan.md, "Changed at the go" and Phase 1

| # | claim | source | verdict |
|---|---|---|---|
| 1 | move 16 merged 2026-12-29 (v0.4.5), before the pass was written | PR #123, the release, the commit times | held |
| 2 | the differences are written by `backlog_edits.py`; move 17 waits on lt alone, in its row, Order row 22 and #122's line | the script's output equals the file; #122's body | held; #122's line is on GitHub, which the script does not write, and Phase 1 and 2 give it its own step |
| 3 | the three closed issues are listed | the file | held |
| 4 | the research file is flagged and no issue is filed | as 8 above | held |
| 5 | lt on CRAN is still 1.0 | crandb | held |
| 6 | the check takes the newer version from CRAN (round 1's bullet) | mechanism table, row 8 | held |
| 7 | Phase 1's ticked steps | f371e0a (merge) precedes 52d35b8 (pass), whose message matches; parser and #122's body re-read | held for what leaves a trace; the scan's own run does not |

### planning/active/progress.md, last entry

| # | claim | source | verdict |
|---|---|---|---|
| 1 | merged `origin/main` with move 16 in it | f371e0a | held |
| 2 | 3 frozen issues closed, 5 files of batch 22 touched, 1 research file flagged | issue states; `git diff --name-only 5070580 origin/main` holds all five; the research check | held |
| 3 | all 7 frozen issues placed | `unplaced` prints only #124, the sweep's own | held |
| 4 | move 17 ticks on a copy, no lane clash, no free move, it waits on lt | parser re-run on a copy | held |
| 5 | #122's body carries the wait | #122's body; the parser's umbrella check prints no difference | held |

## The script

- Over `origin/main`'s file it gives the branch's `planning/backlog.md` byte for byte.
- A second run refuses, names three markers, exits 1 and leaves the file unchanged.

## Private text

None found in the added lines. Kinds searched: home paths, addresses, tunnels and ports, credentials, references to issues in other repositories.
