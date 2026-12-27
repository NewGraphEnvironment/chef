# Code check, round 3: backlog sweep 2026-12-25 (#118)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness"; its other 24 headings not read (none names a tool or shape this diff uses).
- code-check-r.md: no heading read (139 not read); the diff adds no R code (planning Markdown only).
- code-check-shell.md: no heading read (78 not read); the diff adds no shell (the Resume block in `progress.md` is copied prompt text).
- code-check-spatial.md: no heading read (103 not read); nothing spatial.

## The mechanism behind round 2's findings

Each fact in this pass was written once, in the plan session's draft, and now lives in four or five copies: `findings.md`'s "Draft of the append", `task_plan.md`'s report and its draft umbrella, the `planning/backlog.md` sections, and #120's body. Different routes kept them: a hand fold after the Plan review, the append, the umbrella generator. Every mechanical check run on them compares one copy with a copy made from it. `umbrellacheck 16` compares #120 with the file #120 was generated from, and COVERAGE and TICK parse the file itself. No check compares a claim with the thing it describes: what the article's tables freeze, how many files two Touches lines share, what a workflow produces. Round 2's (a) and (b) are copies that drifted. Its (c) is a Done-when that names an artifact without anyone reading what that artifact can show. Rules: code-check.md "Verification that reads its own output" and "Documentation Staleness" (list every copy of a fact by the claim it makes).

## Where it reaches, and what each check found (HEAD 34f168a, origin/main 336852f, 2026-12-27)

- **Counts.** "5 open issues" on the Verified line held on 2026-12-25. Six are open today, the sixth being the umbrella #120, which the Moves row names. Also checked: "(2 issues)", the Order rows' 1 and 1, "five files in all" (the intersection of the two Touches lines is `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`), "4/5 placed", the Placed count, "Moves 1 to 15 are all ticked", "three in the conventions repo, one an `upstream-draft` on lt's icons" (an org search finds three, one of them the icons draft), "Blockers raised: 1", and "3 findings" in `progress.md`. All hold.
- **Touches.** The two Touches lines read the same in the file, #120, the report and the draft append, apart from the draft umbrella's bracketed notes, which the paragraph under task_plan's umbrella heading names.
- **Batch prose and Done-when, file against #120.** The two `#11x:` paragraphs are byte-identical between `planning/backlog.md` and the live #120 body. The live body is identical to the saved copy.
- **Facts against their source.** These hold:
  - `NEWS.md` still opens with the 0.4.4 release on origin/main.
  - The Get started article's one live `chf_lt()` call (`vignettes/chef.Rmd`:97) takes the default `cols_freeze_left = 3` (`R/chf_lt.R`:101). Lines 115 and 151 are inside quoted chunks.
  - #115's reprex cells are `<code>a</code>` and a link reading `b`, so the "`a` and `b`" in batch 21's Done-when is right.
  - lt has no NewGraphEnvironment fork.
  - The staticimports forwarder issue is open.
  - `_pkgdown.yml` sets no `as_is`, so chef's script and stylesheet reach the article.
  - PR #119 merged into main; it is not an open PR, and no PR is open now.
  - origin's branch tip (the park baseline) is an ancestor of HEAD, so the history rewrite needs no force push.
  - The tree of the old commit named in `review-round1.md`'s sha line differs from c07e7ca only by the one `progress.md` rewording.
- **Done-whens against what can produce them.** Batch 21's can be produced. Batch 20's fails on one of its two routes: finding 1.

## Findings

- **[severity: fragile]** planning/backlog.md:243 (section 20's Done-when), the same sentence in #120's "Batch 20", and its source in `review-plan.md` (Acceptance 2) and the last "Decided at the gate" bullet of `task_plan.md`. The Done-when lets the article check be met "in a local `pkgdown::build_article()` or the PR's pkgdown build". The PR's pkgdown build cannot show it. The shared pkgdown workflow builds on a pull request but deploys only `if: inputs.deploy && github.event_name != 'pull_request'`, and it uploads no artifact. The built article is thrown away with the runner, so no one can open the page in a browser and look at the filter box. A move plan that takes this route can tick the Done-when on a green pkgdown job, which says nothing about the box. Round 2 checked only that a `pull_request` trigger exists. The local route has a trap of its own. `build_article()` renders in a fresh `callr` process (`new_process = TRUE`, pkgdown 2.2.0), where the article's `library(chef)` loads the installed chef, not the branch. Unless the branch is installed first, it shows main's stylesheet and the box still clipped. That fails toward a false failure, not a false pass. This clause is change (2) from round 2, and the Plan review's fold (Acceptance 2) wrote it. Fix: drop "or the PR's pkgdown build", say "after installing the branch", and regenerate #120 from the file.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/active/task_plan.md, the paragraph under "### Umbrella for move 16, as drafted for the report" (change (4)). It says #120's batch sections "carry the file's wording: a `**Waits on:**` line, ...". In the live #120, `**Waits on:** no other move.` sits in the head, before `## Batch 20`. It is not in a batch section, and it is not in the paragraph's own list of the head's parts ("the If-we-do-it line, the pointer and the split sentence"). The substance is right: the filed body has a Waits-on line and the draft lacks one. Only its place in #120 is described wrongly. Fix: name it as part of the head the generator added.
  - **Rule:** code-check.md "Documentation Staleness"

Private text: the added lines and the umbrella body were searched for home paths, host names, port and tunnel forms, local env files and private repository names. None found; the only repository named by owner/name is chef.

index, diff and changed files read from file.
