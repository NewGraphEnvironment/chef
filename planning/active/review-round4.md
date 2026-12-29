# Code check, round 4: backlog pass 2026-12-29 (#124)

Read at 43f8c49 against `origin/main` 258d62f, 2026-12-29.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`, by heading, 5 of 142: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "`package_version()` errors on a pre-release version string", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree". 137 not read.
- `code-check-shell.md`, by heading, 8 of 79: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "`gh` CLI", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments", "awk `==` compares version strings as numbers, so `1.1` matches `1.10`", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages". The longer of these were read to about their first 3,200 characters. 71 not read.
- `code-check-spatial.md`, by heading: 0 of 103; the diff uses no spatial tool.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without table rows, and 4 of the other 25: "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it". 21 not read.

index, diff and changed files read from file

## Clean

No issues found.

## Round 3's reworded text

lt's `inst/www/lt-export.js` at tag `v1.0` and at head (`b9a4ed9`, 1.0.3) was run in Node through its own `text("csv", ...)`, with lt's two footnote helpers stubbed (they do not touch cell text), on one HTML column:

| cell | lt 1.0 | lt 1.0.3 |
|---|---|---|
| `<code>a</code>` | the source | `a` |
| `<a href='https://example.com'>b</a>` | the source | `b` |
| `Smith &amp; Sons` | the source | `Smith &amp; Sons` |
| `<b>p &lt; 1</b>` | the source | `p &lt; 1` |
| `x<br>y` | the source | `x`, a line break, `y` |

- **True of the script.** "Takes the tags out" and "leaves character references such as `&amp;` as written" both hold, and so does batch 22's `Smith &amp; Sons` example, for lt 1.0 and for the development version.
- **"Done when" can be met.** The reprex with a `&amp;` cell gives `a` and `b` and no tag at head. The help page and `NEWS.md` are then written from that read, so it can be met whether or not the release decodes references.
- **#122 and batch 22 ask for the same work.** Both raise the floor, cut the help page's CSV sentence down to what is left or out, do one browser read with a `&amp;` cell added and note it in the research file, and add a NEWS bullet. Batch 22 also names the lines of the research file to bring up to date and the check run, and contradicts nothing in #122. The parser's umbrella check over #122's live body prints no difference.

## The mechanism of round 3: a statement about another system taken from nearby wording and not run

No new instance. Every place the old claim ("as text") is still written:

| place | what it is | acted on later? |
|---|---|---|
| `planning/backlog.md`, row 17's state cell; #122's "Waits on" line; batch 22's wait sentence | lt's NEWS wording, quoted as the thing to look for | meant; batch 22 says the browser read decides |
| `planning/backlog.md` line 21 | the pass of 2026-12-25, dated, already on `main` | no |
| `planning/backlog.md` line 85 and batch 21's section, line 254 | move 16's gate options, ticked, already on `main` | no |
| `research/table-functions.md` line 44, "The CSV reads as text from the first lt release" | on `main`, written by move 16 | yes, by move 17: batch 22 names this sentence ("on which release chef will require") as one to bring up to date |
| #115's body | closed; points to #122, whose body has the right statement | no |
| `task_plan.md`'s Report | dated, superseded by "Changed at the go" | no |

`R/chf_lt.R`, `man/chf_lt.Rd` and `NEWS.md` say only that with lt 1.0 the CSV carries the tags, which holds.

## Claims

Sentences split by script from the added lines.

### planning/backlog.md

| # | claim | source | verdict |
|---|---|---|---|
| 1 | verified 2026-12-29 against 7 open issues | the frozen set; 4 open now (#12, #36, #122, #124), 3 closed by PR #123 | held |
| 2 | #122 was not placed, split from move 16, no comments; no activity on the singles | #122's body and 0 comments; #12 and #36 last updated 2026-12-18, 0 comments | held |
| 3 | CRAN has lt 1.0 of 2026-12-19; development version 1.0.3, NEWS headed 1.1, takes the tags out and leaves references; #122 waits on a release | crandb; lt's `DESCRIPTION`, `NEWS.md`; the run above | held |
| 4 | the text #122 edits is on `origin/main`, where move 16 wrote it | `R/chf_lt.R` 65 to 70, `research/table-functions.md` 35 to 44; PR #123 | held |
| 5 | what lt changed since 1.0: export script, two lines of `lt.js`, documentation and tests; not filters or icons | lt's compare `v1.0...HEAD`: `lt-export.js`, `lt.js` +2 -2, NEWS, an example, the site, three tests, and `DESCRIPTION`'s version; no `lt-interactive` file | held |
| 6 | move 16 merged between the report and the writing, and closed three of the 7 | park commit 17:38 UTC, merge 17:47, pass 20:25 | held |
| 7 | the research file flagged at 3,458 words, no issue filed | the research check re-run: `words=3458`, FLAG; none among the open issues | held |
| 8 | nothing in flight edits the files #122 names | no open pull request here; lt's three open ones are on other subjects; the organisation search was not read item by item here, round 3 did | held |
| 9 | the sweep's own issue is #124 | issue #124 | held |
| 10 | Moves row 17 | parsed as waiting, lane A, no `waits on`, `sonnet`; the name matches the run above | held |
| 11 | Order row 22 | one issue, its own umbrella | held |
| 12-14 | section 22's heading and carry line | the parser: batch 22, move 17, #122; a tick on a copy flips both lines | held |
| 15 | Touches: five files | all five exist and parse as repo paths | held |
| 16 | with lt 1.0, the floor, the CSV gives the source; the development version takes the tags out and leaves references | `DESCRIPTION` line 36; the run above | held |
| 17 | the batch raises the floor, cuts the CSV sentence, adds a NEWS bullet | the sentence is in the help page's bullet on a column shown as HTML | held |
| 18 | the research entry's versions, dates, table and release sentence; the Imports line; the `**Verified:**` dates | `research/table-functions.md` lines 35 to 44, 55 and 3 | held |
| 19 | the wait is read at the crandb address and in that release's NEWS | the address answers with a version; the NEWS line exists at head | held |
| 20 | move 16 wrote the bullet and the table | PR #123 | held |
| 21 | Done when | the run above | held; can be met |
| 22 | #115 was answered at move 16's plan gate; chef leaves the filters to lt | `research/table-functions.md` line 44; #115's body | held |
| 23-24 | no gate; member #122 | #122's body asks no decision | held |
| 25-27 | #115, #116 and #120 closed 2026-12-29 by PR #123 | merged 17:47:31 UTC, closed 17:47:32 to 17:47:33 | held |

### planning/active/task_plan.md, "Changed at the go" and Phase 1

| # | claim | source | verdict |
|---|---|---|---|
| 1 | move 16 merged 2026-12-29 (v0.4.5), before the pass was written | PR #123; the release, 18:13 UTC; the pass, 20:25 UTC | held |
| 2 | move 17 waits on lt alone, in its row, Order row 22 and #122's line | the file; #122's body | held |
| 3 | the three closed issues are listed | the file | held |
| 4 | the research file is flagged and no issue is filed | as 7 above | held |
| 5 | lt on CRAN is still 1.0 | crandb | held |
| 6 | the check reads CRAN beside Posit Package Manager and takes the newer version | the check run on `main` at 258d62f lists both; that the newer one wins rests on round 1's probe, not re-run here | held |
| 7 | round 3's bullet: tags out, references left, the help page keeps that part unless the release decodes them | the run above; batch 22; #122's body | held |
| 8 | Phase 1's ticked steps | the merge f371e0a precedes the pass 52d35b8, whose message matches; the parser and #122's body re-read | held for what leaves a trace |

### planning/active/progress.md, last entry

| # | claim | source | verdict |
|---|---|---|---|
| 1 | merged `origin/main` with move 16 in it; 3 frozen issues closed; 1 research file flagged | f371e0a; issue states; the research check | held |
| 2 | 5 files of batch 22 touched | `git diff --name-only 5070580 origin/main` over the five lists all five | held |
| 3 | all 7 frozen issues placed | the parser's unplaced list holds only #124, the sweep's own | held |
| 4 | move 17 ticks on a copy, no lane clash, no free move, it waits on lt | the parser re-run | held |
| 5 | #122's body carries the wait | #122's body | held |

## The script

- Over `origin/main`'s file it gives the branch's `planning/backlog.md` byte for byte, so round 3's edits are in both.
- A second run refuses and names three markers it found; in the code the refusal returns before the write.

## Private text

None found in the added lines. Kinds searched: home paths, addresses, ports and tunnels, credentials, e-mail addresses, references to issues in other repositories.
