# Progress — DT's filter slider breaks on a fractional column when OutDec is a comma (#19)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user
- Gate: chef pins OutDec while DT::datatable() runs; the DT report is drafted, not sent
- Created branch `19-dt-s-filter-slider-breaks-on-a-fractiona` off origin/scaffold (CLAUDE.md: scaffold is the integration branch)
- Scaffolded PWF baseline from issue #19 with approved phases
- Next: start Phase 1
- Plan review (Plan agent, 22:17 UTC) folded in: force `dat` and the options before the pin, a restore-after-error test, the scipen test reframed as "does the browser read it"; `review-plan.md`
- Phase 1 65478da (browser: 0 of 3 sliders, noUiSlider throws); Phase 2 6d2a2cf (tests); Phase 3 66d7108 (pin), d60b7ff (probe before/after: 3/0/0 -> 3/3/3)
- Phase 4: fork NewGraphEnvironment/DT, branch `slider-bounds-outdec` e51d349, draft NewGraphEnvironment/DT#1 (not sent); DT entry in our upstream notes; chef d7d6715
- Phase 5: research/table-engine.md DT block; #19 body edited (corrected claim, boxes, Decisions)
- Next: /code-check branch, archive, PR into scaffold
