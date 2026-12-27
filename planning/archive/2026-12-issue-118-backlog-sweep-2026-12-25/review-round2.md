# Code check, round 2: backlog sweep 2026-12-25 (#118)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness"; its other 24 headings not read (none names a tool or shape this diff uses).
- code-check-r.md: no heading read; the diff adds no R code (planning Markdown only).
- code-check-shell.md: no heading read; the diff adds no shell (the Resume block in `progress.md` is copied prompt text).
- code-check-spatial.md: no heading read; nothing spatial.
- index, diff and changed files read from file.

## Angle taken

Round 1 checked paths, table shapes, the code claims and issue titles. This round read each batch's prose and Done-when against its Touches line and against the code it names, compared the filed umbrella #120 (the live body is byte-identical to the saved copy) with `planning/backlog.md` and with the draft in `task_plan.md`, and checked counts and quantifiers against their members. Also checked: lt on CRAN is still 1.0 (crandb, published 2026-12-19); #12 and #36 were last updated 2026-12-18 with no comments; #119 was opened 2026-12-27, so "no open pull request" held on 2026-12-25; the knowledge-base issue closed 2026-12-24 and its repo is public; `chf_lt.js` adds `chf-frozen` to the table's wrapper, which is what the issue's `.lt-wrap.chf-frozen > table` selector expects; `pkgdown.yaml` has a `pull_request` trigger, so "the PR's pkgdown build" exists. Private text: the added lines and the umbrella body searched for home paths, host names, port forms and local env files; none found, and every repo the text names is public.

## Findings

- **[severity: fragile]** planning/backlog.md:244 (section 21), and #120's "Batch 21" section. Batch 21 has no Done-when (or "Proof:") line, while batches 17 to 20 each have one. The draft umbrella body in `planning/active/task_plan.md`:99 has one for batch 21 (the reprex read in a browser against the lt the PR requires; under (a) the documentation names each part lt still reads from the source and an `upstream-draft` holds the reprex; under (b) the checklist and an expression filter read `a` and `b`). It was dropped when the umbrella was generated from the backlog file (the backlog parser's `umbrella 16`), so move 16's plan, which reads #120 and section 21, gets no acceptance criterion for #115. `task_plan.md`:118 (the ticked step 7) says the umbrella was filed "with the title and body above", and `task_plan.md`:67 heads the draft "as step 7 will file it". Both are false: the filed body differs from the draft. It has a `**Waits on:**` line, different Why-here text, Touches without the draft's parentheticals, and no Done-when or "Decided at the gate" blocks for either batch. `progress.md`:98's `umbrellacheck 16` agreement could not catch this, because #120's body was generated from the same file it is checked against. Fix: add the draft's Done-when to section 21 and to #120, and correct the step 7 wording.
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/active/task_plan.md:13, the first "Decided at the gate" bullet. It says the batches share one move "because both edit `tests/testthat/test-chf_lt.R`, `R/chf_lt.R`, `research/table-functions.md` and `NEWS.md` ... two moves would clash on four files". After the Plan review folded `man/chf_lt.Rd` into both Touches lines (`task_plan.md`'s last gate bullet, and `review-plan.md` Gap 1), the batches share five listed files, not four. Also, section 20's own prose says `R/chf_lt.R` (and `man/chf_lt.Rd`) change "only if a rule moves into `lt_css()` or the documentation gains a limit", so "both edit `R/chf_lt.R`" holds only under that condition. This is a stale copy of a fact the Plan-review fold changed, and the count no longer matches its members.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/backlog.md:242 (section 20's Done-when), also in #120. The Done-when requires the browser test to show the whole filter box "with and without frozen columns", "and chef's own Get started article ... shows the same". The article's only live `chf_lt()` table (`vignettes/chef.Rmd`:97) uses the default `cols_freeze_left = 3`, which line 93 asserts. The chunk at line 115 is quoted Markdown, not run. So the article can show the frozen case only, and meeting "the same" literally means adding a table to the vignette, which no Touches line lists. That leaves the parallel-work checker blind to the edit. Either narrow the article clause to the frozen case, or add `vignettes/chef.Rmd` to section 20's Touches.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

index, diff and changed files read from file.
