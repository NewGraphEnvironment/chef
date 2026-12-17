# Code check round 1, branch 92-backlog-sweep-2026-12-15

## Checklist read

- code-check.md: by heading. Read the prose under `## Mechanisms`, "A guard that fails toward pass" in full and the opening of "A fixture that cannot reach the failure mode"; the remaining twelve mechanism H3s and every `## Rules that stand alone` / Security / Spreadsheets heading not read, since the diff is markdown only and touches no code, shell, data writer or guard.
- code-check-r.md: no heading read (the diff contains no R); all headings unread.
- code-check-shell.md: no heading read (the only shell is the validation awk one-liner in task_plan.md, which I ran instead); all headings unread.
- code-check-spatial.md: no heading read (no spatial code); all headings unread.
- index, diff and changed files read from file.

## What was checked mechanically

- `backlog_moves.sh list`: move 11 reads `open 11 #94 14: ... open B — opus` (seven cells, model `opus`); no REFUSE.
- `backlog_moves.sh lanes`: `FREE 4 10`, `FREE 4 11`, `FREE 10 11`.
- `backlog_moves.sh unplaced` over the frozen set plus #94: prints only `#92`.
- `backlog_moves.sh next`: `/planning-init #56`.
- `tick '#94' <pr-url>` on a scratch copy: `TICKED move 11 (#94): batches 14`, ticking the Moves row and section 14's carry line only.
- `## Order` cell count with code spans masked: all 16 rows print 7.
- GitHub: #94 open, titled as the plan says, body matches the plan's umbrella body word for word; #89, #68, #92, #56, #86, #80, #12, #78, #36, #15, #17, #81, #82, #84 open (15 open issues = frozen 14 + #94); #68's body has 0 `- [ ]` and 13 `- [x]`, edited 13:54:22Z, closure comment posted 13:54:27Z with the decision-b last sentence; #92's body is OWNER and holds "### Answered at the plan gate, 2026-12-17 / - 1 #68: b"; PR #69 and PR #87 did what the comment and edit 6 say; `bd37330` is "Open move 4 in planning/backlog.md"; `rows_split()` callers at test-chf_kable.R 1145 and 1651 as stated.
- Not a finding: the plan's line that #56's `in-flight` label "is gone" was true on 2026-12-15 (unlabelled 19:06Z); the label was re-added 2026-12-17 13:36Z by a new dispatch, and move 4's branch is now on origin. backlog.md states nothing about the claim, so nothing in the landed file is stale.

## Findings

- **[severity: bug]** planning/backlog.md:187 (and its source, planning/active/task_plan.md:128, edit 6) — the new `## Closed and transferred` line reads "#68: closed 2026-12-15 on the owner's word". Neither half holds: the owner's word is dated 2026-12-17 (#92's body, "Answered at the plan gate, 2026-12-17", which task_plan.md:20 itself records), and #68 is still open on GitHub; it closes only when this PR merges. Edit 6's wording was drafted at the 2026-12-15 park, before the answer existed, and was written verbatim. The sibling line above it (#45, "closed 2026-11-21") uses the real closure date, so the next sweep or a reader takes this as the date #68 closed. Write the answer's date (2026-12-17), or the merge date at merge, in the line.
  - **Rule:** none

- **[severity: security]** planning/active/progress.md:13 and :17 — the resume block names a local checkout path under the home directory (a machine-layout detail) in this public repo's `planning/`, which `/planning-archive` will carry into `planning/archive/`. The previous park's archived resume block (planning/archive/2026-11-issue-68-going-public/progress.md:13 and :16) writes the same two spots as a placeholder checkout and the bare repo name. Replace both with the same placeholder form before the archive.
  - **Rule:** none

## Verdict

2 findings (1 bug, 1 security). Parser reads, lanes, unplaced, tick and the Order table are clean.
