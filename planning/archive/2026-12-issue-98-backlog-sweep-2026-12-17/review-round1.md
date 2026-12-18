# Code check round 1, branch 98-backlog-sweep-2026-12-17

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness" under `## Rules that stand alone`. The other 12 headings there, and every Security and Spreadsheets heading, not read.
- code-check-r.md: none read (no R in the diff); all headings unread.
- code-check-shell.md: none read (the only shell is the resume block's plain git commands); all headings unread.
- code-check-spatial.md: none read (no spatial code); all headings unread.
- index, diff and changed files read from file

## Findings

- **[severity: security]** planning/active/progress.md:13 and :17 — the resume block names a local checkout path under the home directory (a machine-layout detail). The repo is public, and `/planning-archive` will carry the file into `planning/archive/`. This is the same defect round 1 of #92's sweep found and commit e9234c2 fixed, and no archived file carries such a path today. Put the same two placeholders in (`Repo chef`, and `cd <chef checkout>`) before the archive.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:187 (and issue #100, batch 15's "Why here") — it tells the build to point all three pointers at `research/table-quarto-typst.md`, "What chef would supply to print through Typst". That heading is right for `CLAUDE.md`, but not for the two issue bodies:
  - #36 cites the section for "#4's verdict", that Typst becomes chef's second print renderer. The verdict is in the file's opening paragraph (line 5), and the named section (lines 74-83) does not state it.
  - #12 cites it for the book format's own list being titled but empty, the `quarto-float-tbl` kind and the raw `#outline`. Those are in "The book" (lines 61-66). The named section has only one bullet, saying chef supplies a list of its own.

  A build that follows the line as written leaves two pointers at a section that does not hold what they cite, which is what #96 is meant to fix. planning/active/task_plan.md:33 notes "The book" for #12, but backlog.md and #100, the copies the next session reads, dropped it. Remedy in both: `CLAUDE.md` to "What chef would supply to print through Typst", #12 to "The book", and #36 to the file alone (#96 asks only for the file).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and holding

- Parser: `list` reads 12 moves (move 12 open, lane C, sonnet); `lanes` prints `FREE 11 12`; `next` names #94; `free` lists #94 and #100; `unplaced` over the 9 frozen issues plus #100 prints only #98. On a scratch copy, `tick 100` ticks the Moves row and the carry lines of sections 15 and 16 only.
- #100's body matches task_plan.md's draft except the decision line written at step 7, and agrees with backlog.md on batches, Touches and decisions. Decision 1 "a" on #98 matches option a as parked at d171e2a.
- #96's premise: `research/table-engine.md` has no Typst section, only the link on its Verified line; `CLAUDE.md`, #12 and #36 each cite it once; no other file outside `planning/` does. `research/table-functions.md` holds the function names.
- #99's premise: no `Config/DOI` in `DESCRIPTION`; `inst/CITATION` and the shared citation workflow at `v1` read it; Zenodo lists a concept DOI for chef.
- lt on CRAN is 0.5. #12, #36, #78 and #80 have no comments, and their last update is 2026-12-15 or earlier.
- `private_refs.sh` over the branch: 0 added. `origin/main` has not moved past afe1a55.

## Verdict

2 findings (1 security, 1 fragile).
