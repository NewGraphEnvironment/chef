# Code check round 2, branch 92-backlog-sweep-2026-12-15

## Checklist read

- code-check.md: by heading. Read the prose (table rows skipped) of all fourteen H3s under `## Mechanisms`. Did not read the `## Rules that stand alone`, Security or Spreadsheets and PDFs headings, since the diff is markdown only and touches no code, shell, writer or credential; about 30 headings unread.
- code-check-r.md: no heading read (the diff contains no R); all headings unread.
- code-check-shell.md: no heading read (the only shell is the validation awk one-liner in task_plan.md, which I ran instead); all headings unread.
- code-check-spatial.md: no heading read (no spatial code); all headings unread.
- index, diff and changed files read from file.

## What was checked mechanically

- `git diff --stat origin/main...HEAD` after `git fetch`: the same six files as the diff; origin/main has not moved.
- `backlog_moves.sh list`: move 11 reads `open 11 #94 14: ... open B — opus`; no REFUSE. `lanes`: `FREE 4 10`, `FREE 4 11`, `FREE 10 11`. `next`: `/planning-init #56`.
- The `## Order` cell count with code spans masked: all 16 rows print 7.
- `backlog_moves.sh unplaced` over the frozen set plus #94: prints **nothing**. Before round 1's fix (`git show 36554ef:planning/backlog.md`) the same input printed `#92`. See the finding below.
- GitHub, read 2026-12-17: #68, #89, #92 and #94 are open, with the titles the plan gives. #92's body is OWNER and holds "### Answered at the plan gate, 2026-12-17 / - 1 #68: b". #68's body has 0 `- [ ]`, and its last comment (13:54:27Z) is the plan's comment word for word with the decision-b last sentence. No PR from this branch exists yet.
- Fix 1's siblings: edit 6 in task_plan.md and the line in backlog.md are now identical word for word. No other line in the diff says #68 is closed now or uses "closed 2026-12-15". Only review-round1.md quotes the old wording, and it does so as the defect it reports.
- Fix 2's siblings: a grep of every changed file for home-directory paths, user names and host names finds nothing. progress.md's resume block uses `chef` and `<chef checkout>`, and `../chef-92` is relative.

## Findings

- **[severity: fragile]** planning/backlog.md:187 (the `## Closed and transferred` line round 1 rewrote), with planning/active/task_plan.md:146 and :75 — the fix added "#92" to the #68 line ("when the pull request for #92 merges"). `backlog_moves.sh` reads `## Closed and transferred` as a placement and not as provenance (header lines 90-98). So the file now places #92 as a closed or transferred issue, and `unplaced` over the frozen set prints nothing where it printed `#92` before the fix. This contradicts the plan's own validation ("`backlog_moves.sh unplaced` against the frozen set prints nothing but #92") and its placed count, which puts #92 only "on the `**Verified:**` line". It does no harm once the PR merges, because #92 then closes. Until then, the file states something about #92 that the sweep's design keeps in provenance, and the committed acceptance line is false against the tree. The fix should keep the number out of the line ("when this pass's pull request merges"), or the validation line and the placed count should be updated to match.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Notes, not findings

- task_plan.md:27 still says #68 "closes only on the owner's word (`## Open decisions`, 1)". That heading no longer exists, because the decision was moved under "Decided at the gate". The pointer dangles, but the decision it points to is recorded at :20.
- progress.md has only the 2026-12-15 park entry. Its "Next" still reads "parked", though Phase 1's four boxes are ticked. It still needs a Phase 1 entry, presumably at `/planning-archive`.

## Verdict

1 finding (fragile), a side effect of round 1's fix 1. Fix 2 is clean. The parser's reads, lanes and the Order table are clean.

index, diff and changed files read from file
