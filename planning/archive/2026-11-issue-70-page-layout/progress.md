# Progress — Backlog move 6: how paged.js lays a table out across a page (#70)

## Session 2026-11-24

- Plan-mode exploration — phases approved by user
- Created branch `70-backlog-move-6-how-paged-js-lays-a-table` off origin/scaffold
- Scaffolded PWF baseline from issue #70 with approved phases
- Next: start Phase 1

## Phase 1, 2026-11-24
- Completed: `probe_page_layout.js` and `.R` (22 cases, `handler=` for an earlier handler); the full
  run on the handler as it was at 464956b (`results_page_layout_464956b.csv`, 17:33 to 17:37 UTC).
  #66 is a loop in paged.js between two breaks, not a hang; on a table's first row the PDF ends.
  #38 is paged.js's: an inline style sets the table aside, and the heading's rule lands on the
  paragraph after it. The headings-open-the-page fixture printed no caption.
- Plan review returned 17:23 UTC with 17 findings (`review-70.md`, each with its verdict): F2 (the
  budget is 1,500 on every page) and F7 (the first-row form) changed the work; F1 and F8 agree with
  what the probe had already shown.
- The plan's decisions 1 and 3 were corrected by measurement: `task_plan.md`, "Changed after the
  gate".
- Next: Phase 2 and 3, the handler's three steps and their print tests.

## Phases 2 and 3, 2026-11-24
- Completed: `chf_kable.js` gains three steps. `kept()`: a row that fits its page only without the
  rows after it keeps the page (#66). `shown()`: a `display` on each table tag, so paged.js keeps a
  heading with its table (#38). `moved()` moves the table alone where its headings open the page
  (#38). No stylesheet rule was needed; its comment names the new step.
- Five print tests, one rewritten (the headings-open-the-page test now asserts the caption);
  `ids_printed()` in the render helper counts each id.
- Each step disabled in turn turns its tests red (`findings.md`, the mutation table).
- `results_page_layout.csv`: all 22 cases on the new handler.
- The stub for paged.js's fault is `NewGraphEnvironment/pagedown#2`, with a reprex that uses no chef.
- Next: Phase 4, the docs and the research file; then the full suite and `/code-check branch`.

## Phase 4, 2026-11-24
- Completed: `?chf_kable` (the #66 limit becomes what the handler does; a new line for headings that
  open a page), the vignette's limits, `CLAUDE.md`'s print paragraph, and `research/table-engine.md`
  revised in place: the character budget corrected to 1,500 on every page, "The margin's blind spot"
  rewritten as "A row and its page-mates", #38's sentence under #34's limit replaced by its cause.
- Next: the full suite, lintr against `origin/scaffold`, `/code-check branch`.

## Code-check round 1, 2026-11-24
- `review-round1.md`: 2 bugs, 3 fragile. Both bugs came from giving the table tag a `display`
  (`shown()`): the heading's rule moved onto the table and two states left `moved()`'s hands.
- Fixed: `shown()` replaced by `unskipped()` in `afterParsed`, which takes the misplaced rule off
  the element after the table and leaves the table set aside. One more print test (a heading with
  no room for the caption below it). Comments, `CLAUDE.md`, the research file, #38's body and the
  fork stub now describe the replaced step; stale numbers in the planning files corrected.
- Each step disabled in turn again, and the first remedy put back: each turns its test red.
- Next: the full suite, then round 2.

## Code-check round 2, 2026-11-24
- `review-round2.md`: 1 bug, 3 fragile. `kept()` cut a table a report keeps whole after its first
  row; two parts of round 1's fix had no test.
- Fixed: a third measure in `kept()` (the row's own height beside the others is what puts it off
  the page); three print tests; the render helper's `after`; stale statements corrected.
- Not fixed, recorded: a forced break before a table still lands after it (paged.js's, not new).
- Next: the probe and the full suite on the committed tree, then round 3, which is asked for the
  mechanism since a round has now found gaps inside the previous round's fix.

## Code-check round 3, 2026-11-24
- `review-round3.md`: 2 bugs, 1 fragile, both bugs inside round 2's third measure, with the
  mechanism named and an enumeration of 21 decisions.
- Fixed at the mechanism: `kept()` reads no reason from the row's box. It runs after `moved()`
  declines, so only on a resumed table or one that opens its page, and asks what would print.
- Round 3's fixtures print on the handler as it stands; the sub-pixel one times out at 464956b.
- `review-enumeration.md`: the 19 decisions that remain, each against its property.
- Next: the full suite, then a fourth reviewer on the enumeration, since three rounds in a row
  found a defect inside the fix before.

## Code-check round 4, 2026-11-24
- `review-round4.md`: 1 bug, 2 fragile. Row 8 of the enumeration did not hold: `kept()` ran
  wherever `moved()` declined, and `moved()` declines behind a box that holds no text.
- Fixed: `kept()` asks for itself whether anything stands before the table on its page, node by
  node. One print test. Sentences corrected.
- Not changed, recorded: a `tbody` a report keeps whole on a table longer than a page prints one
  row to a page.
- The loop ends on `review-enumeration.md` as revised: this fix narrows `kept()` toward what the
  handler did before the branch, was checked by print and by mutation, and by no fifth reviewer.

## Validation, 2026-11-24
- Full suite on 3e4b685 (21:05 to 21:10 UTC): 0 failed, 773 passed, 1 skipped (the Linux-only temp
  directory test), 13 warnings, all at sites that warn on `origin/scaffold` too (a second
  `chf_kable()` warning escaping `expect_warning()`, and kableExtra's Bootstrap script calling
  jQuery in three print tests).
- `lintr::lint_package()`: 0 lints on the branch and on `origin/scaffold`.
- `/code-check branch`: four rounds, each of which found a defect inside the fix before it; ended
  on `review-enumeration.md` (`review-verdict.md`). Five reviewer agents in all with the Plan
  review, the working bound for one task.
