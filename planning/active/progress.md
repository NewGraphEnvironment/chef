# Progress — Evaluate lt as a table engine, print first: DT is maintenance-only (#75)

## Session 2026-11-30

- Plan-mode exploration — phases approved by user
- Created branch `75-evaluate-lt-as-a-table-engine-print-firs` off origin/main
- Scaffolded PWF baseline from issue #75 with approved phases
- Next: start Phase 1

## Phases 0 and 1, 2026-12-01

- Installed lt 0.5.32 and xfun 0.63.2 from yihui's r-universe; smoke test in the scratchpad
  (findings.md): both lt forms print, clipped by `.lt-wrap`'s overflow until it is made visible,
  then every row on every page; the caption is not numbered.
- Recorded DT's maintenance-only status in `research/table-engine.md` and `research/table-functions.md`.
- Plan review spawned 2026-12-01T01:24:42Z (background).
- Next: Phase 2, lt in the #1 harness.

## Phases 2-5, 2026-12-01

- Plan review returned (review-plan.md): 2 blockers, both confirmed. Ids split by lt's number format:
  fixed. A bare harness run re-rendering #1's evidence: narrowed only, so a bare run is #1's engines,
  as before the branch, and lt runs when named; a bare run still re-renders #1 under the installed
  packages. The gaps folded into the phases.
- Print: lt's wrapper clips; visible, it hangs at 13 columns and 9 pt as kableExtra does, and also at
  6.75 pt with rows kept whole. Its 5 px cell padding alone hangs it; with 1 px padding, its header
  borders hang it beside `.lt-table`'s own rule (both bisected, findings.md). With chef's print
  spacing it meets the bar.
  A tall row kept whole hangs as with kableExtra. Caption numbered only when written beside the table.
- Web and Shiny pass under a comma OutDec; frozen columns hold with 4 CSS rules and a 16-line script.
- Wrote "lt as the engine" in research/table-engine.md, the README row and the DT line in CLAUDE.md;
  filed #76 (move chf_dt() to lt).
- Next: /code-check branch, archive, PR.

## Code-check, 2026-12-01

- `/code-check branch`: 5 rounds, ended on an enumeration (review-verdict.md). Every round found
  research claims wider than their evidence; rounds 2-5 each found one inside the previous round's
  fix. The mechanism: a sentence names a population from the evidence in hand, or from a reviewer's
  list, and is not re-derived from the population's own source. Three twice-flagged sentences were
  cut back to what was measured. The print verdict is now scoped: lt needed four rules to print
  cleanly, and chef's handlers were not run on lt's markup.
- Next: archive, PR.
