# Plan review for #112 (backlog sweep 2026-12-23)

Blockers raised: 0
Owner forks: 0

A `Plan` reviewer read the plan, the findings, `planning/backlog.md`, `R/chf_lt.R`, `tests/testthat/test-chf_lt.R`, `tests/testthat/helper-render.R`, `NEWS.md`, `CLAUDE.md`, `research/table-functions.md` and issues #111, #112, #12 and #36 on 2026-12-23. Each finding was probed by the planning session before it was folded or declined.

## Blocker

None.

## Gap

1. Batch 19's Touches lacks `research/table-functions.md`, which records what `chf_lt()`'s `knit_print()` writes. **Folded**: probed (the file's `chf_lt()` and caption paragraphs describe `knit_print()`); added to the Touches line in the draft, the findings diff, the report and the umbrella body.
2. The "draft report to lt in our own records" named no place. **Folded**: probed (`gh repo view` finds no lt fork in the organisation); the gate now keeps it as an `upstream-draft` issue in the conventions repo, as the conventions say when there is no fork.
3. `NEWS.md` has no development heading after the 0.4.3 release. **Folded**: probed (`head NEWS.md` opens `# chef 0.4.3`); the Touches line says a new development heading.
4. `man/` and `tests/testthat/helper-render.R` need no edit. **Accepted**: nothing changed.

## Ordering

1. The build phase cites `review-plan.md` before it existed. **Folded**: this file is it.
2. The build writes the frozen set from `findings.md` every time, where `/backlog-sweep` step 5 writes it only when absent. **Declined**: the build order for a coordinator's sweep in `/planning-init` says to write it every time, replacing whatever file is there, so an earlier run's set cannot stand.

## Assumption

1. #111's premise holds. **Confirmed**: re-run by the planning session (5 unencoded SVG URLs in the first print's string, `knit_meta` holds only chef's own dependency); the reviewer's self-contained render shows the quote rewrite the issue describes.
2. lt writes its stylesheet only with the first lt table a knit prints, so "covers every table" over-claims. **Folded**: probed (first print 5 URLs, second 0); the batch text and umbrella say the rewrite covers a page whose first lt table is a `chf_lt()` one.
3. `lanes` reads clean only with `BACKLOG_ROOT` set. **Folded**: the findings say so; step 4's block sets it, as the build's step 7 run over `planning/backlog.md` needs no root.

## Scope

1. #12 and #36 stay singles. **Accepted**: both have open asks and no activity since 2026-12-18.

## Acceptance

1. A test checking only for no unencoded URL passes vacuously after an earlier print. **Folded**: the Done-when asks for a test from a fresh knit that also finds the five encoded URLs.
2. "Read back in a browser" named nothing to read. **Folded**: the filter button's computed `mask-image` is a `url(...)`, not `none`.
3. The batch gate was in builder terms. **Folded**: each choice now says what changes for the owner and that the rewrite can be dropped once lt ships encoded icons. It stays batch 19's gate for move 15's own plan, not an open decision of this sweep.
4. The umbrella is public-safe and the counts are right (`1 moves, 1 batches, 0 closures, 3/4 placed`; a tick of move 15 on a copy printed `TICKED move 15 (#9015): batches 19`). **Accepted**.

## Files the plan names

planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
R/chf_lt.R
tests/testthat/test-chf_lt.R
research/table-functions.md
NEWS.md
