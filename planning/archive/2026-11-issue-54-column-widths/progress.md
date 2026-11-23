# Progress — Backlog move 2: column widths, col_width_min on every table and readable columns in a wrapped table (#54)

## Session 2026-11-21

- Plan-mode exploration — phases approved by user
- Created branch `54-backlog-move-2-column-widths-col-width-m` off origin/scaffold
- Scaffolded PWF baseline from issue #54 with approved phases
- Next: start Phase 1
- Plan review returned (spawned 08:33Z); findings and verdicts in `review-54.md`, corrections folded into `task_plan.md`
- Phase 1: failing tests for #41 (four shapes, identity with column_spec, walker) and #50 (pick, floor cap, col_width_min column, stylesheet, done-when print test); all red on scaffold for the reported reasons
- Phase 2: `chf_style_cells()` walker (by element position, every body, no footer or nested table); `chf_kable()` writes the min-width itself on HTML tables, LaTeX keeps `column_spec()`; #41 tests and the identity guard pass
- Phase 3: built the decided pick, measured 44 pages at 11 px (scaffold 14), asked the owner again; built a floor of 2.5 em on every cell instead (17 pages); done-when print test passes and still fails on scaffold
- Phase 4: probe_row_height.R re-run (unwrapped rows unchanged; wrapped columns hold the floor, estimate within ~1 px of Chrome); print tests pass; full suite 0 failed / 0 error / 1 skip; research/table-engine.md revised; CLAUDE.md names the floor
- Phase 5: kableExtra main (1.4.1.1) checked in a scratch library (3 errors, 1 silent no-op); fork NewGraphEnvironment/kableExtra made, draft issue #1 (upstream-draft), upstream-notes entry pushed; nothing posted upstream
- /code-check branch round 1: 1 finding (a style attribute over two lines or in capitals got a second style attribute); fixed with (?is), cls argument dropped as unused, width_min = NULL writes nothing; Phase 1 text corrected
- /code-check branch round 2: Clean; closed one case it noted (col_width_min with width_min = NULL now takes chef's floor on body cells)
- /code-check branch round 3: 1 finding inside round 1's fix (an existing style with no closing ';' swallowed chef's declaration); fixed with a separator, and the estimate reads min-width per declaration in any case, without !important; round 3 enumerated the mechanism's reach (9 matchers, 8 agreements)
- /code-check branch round 4: enumeration complete (19 pattern calls, 10 agreements); 1 finding inside round 3's fix (the separator check read the entity-encoded style, so one ending in &quot; looked closed); fixed by reading the style decoded, as the browser does
- /code-check branch round 5: Clean, enumeration complete (26 calls, 20 with a pattern, 11 agreements); verdict written. Final suite: 154 tests, 0 failed, 0 error, 1 skip; no lints
