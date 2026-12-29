# Plan review: backlog sweep 2026-12-29 (#124)

Blockers raised: 0
Owner forks: 0

A `Plan` reviewer read the plan, the findings, the draft of the backlog file, #115, #120, #122, #124, move 16's pull request and branch, lt's CRAN record and its development version (2026-12-29). Its tables found the Touches line complete, no false statement on what a move reads, edits or waits on, and the counts and live states true. Each finding was probed before folding or declining.

1. **Ordering: no merge of `origin/main` before the draft is made.** Confirmed: the last sweep's plan had it. Folded into Phase 1.
2. **Gap: move 16 merging after the pass is committed conflicts in the Moves table.** Confirmed by a trial merge: one conflict, rows 16 and 17. Folded into Phase 2 with its resolution.
3. **Gap: if lt has released, `## Order` row 22 needs the correction too.** Confirmed. Folded into Phase 1, with the case of a release that lacks the change.
4. **Acceptance: batch 22's "Done when" left out the floor, the help page and the NEWS bullet.** Confirmed. Folded into section 22.
5. **Gap: the research file's `**Verified:**` line and the entry's own versions and dates go stale too.** Confirmed on move 16's branch. Folded into section 22; the file was on the Touches line.
6. **Assumption: "tests in place" is not true of the CSV's text.** Confirmed: the tests read the format setting and the button. The reason for `sonnet` is reworded; no test is added, since the CSV's text is lt's own behaviour and lt tests it.
7. **Assumption: the check named an exact line of lt's NEWS.** lt's author can reword it before the release. Folded: the browser read decides.
8. **Assumption: #115 was edited after the freeze.** Confirmed: its text now agrees with batch 22. Nothing changed; the set was frozen again.
9. **Scope: ask the owner whether #12 becomes a move.** Declined as an open decision: this pass changes nothing about #12, which every pass so far has kept as a single, and its reason still holds. The report says plainly that it can start today, on the owner's word.
10. **Gap: #122's body is written again after a review fix.** Confirmed in the sweep's procedure. Folded into Phase 2.

Unchecked by the reviewer, and read again here: CRAN's incoming folders hold no lt file (seven folders answered, 2026-12-29).

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/backlog_edits.py
DESCRIPTION
R/chf_lt.R
man/chf_lt.Rd
research/table-functions.md
NEWS.md
```
