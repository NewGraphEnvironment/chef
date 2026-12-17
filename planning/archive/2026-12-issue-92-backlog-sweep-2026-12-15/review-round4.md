# Code-check round 4: merge 887896c (origin/main 09c1789 into the sweep branch)

## Checklist read

- code-check-shell.md "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's"
- code-check-shell.md "A failed `git fetch` leaves the comparison you make next reading stale refs"
- code-check.md "A shared working tree, and what generators leave in it"
- code-check.md "Documentation Staleness"

index read from file

## What was checked

- `git diff 0af0671 887896c -- planning/backlog.md`: exactly main's four tick edits (Moves row 10
  to `- [x]` with `done: .../pull/93`; the carry lines of sections 11, 12 and 13 to `- [x] ...
  (merged in .../pull/93)`). Nothing else.
- `git show --cc 887896c -- planning/backlog.md`: the only conflict hunk keeps main's ticked row 10
  and the branch's row 11 (`#94`) after it. No other hand-resolved lines.
- `git diff 09c1789 887896c -- planning/backlog.md`: only the sweep's edits (the 2026-12-15
  `**Verified:**` paragraph, the split-provenance sentence, row 11, the `headless` column, Order
  row 14, section 14, the #68 closure line). Row 10 and sections 11 to 13 equal main's.
- `git diff 09c1789 887896c --stat`: only `planning/` differs from main (the #92 archive and
  `planning/backlog.md`). The #86 archive, `R/`, `man/`, `tests/`, `research/`, `CLAUDE.md`,
  `NEWS.md`, `DESCRIPTION`, `CITATION.cff` and `vignettes/` are byte-equal to main.
- `git diff c509d00 887896c -- planning/archive/2026-12-issue-92-backlog-sweep-2026-12-15`: empty,
  so the branch's archive came through untouched. `planning/active/` holds only `.gitkeep` on both
  sides and in the merge.
- No conflict markers anywhere in the tree at 887896c (`git grep` exit 1).
- `backlog_moves.sh list`: parses, 11 moves, 10 `done`, moves 4 and 11 `open`. `lanes`:
  `FREE 4 11`. `next`: `/planning-init #56`. `unplaced` against the live open-issue list: `#96`
  and `#92` only, as expected (#92 the sweep's own issue, #96 filed 2026-12-17T15:15Z after the
  frozen set).
- Every path in section 14's **Touches** exists at 887896c, and `rows_split()` /
  `rows_split_blind()` are where the section says (`tests/testthat/helper-render.R`,
  `data-raw/testdata_fiss.R`); main's #86 did not touch either file.
- origin/main is still 09c1789 (via `gh api`), so the merge brought in the current main. The
  merge is not pushed yet (the remote branch is at c509d00).

## Clean

No issues found.

Note, not a defect of the merge: section 14 (`planning/backlog.md:174`) gives as its reason for
keeping #89's measurement out of `research/table-engine.md` that it is the file "which move 10
edits". Move 10 merged in PR #93 with this merge, so that reason is now past tense; the
instruction itself (the measurement goes in the move's own findings) still stands on its own.
Reword at the next sweep if wanted.
