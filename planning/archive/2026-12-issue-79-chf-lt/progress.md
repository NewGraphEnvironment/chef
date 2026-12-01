# Progress — Backlog move 8: chf_dt() on lt (#79)

## Session 2026-12-01

- Plan-mode exploration — phases approved by user
- Created branch `79-backlog-move-8-chf-dt-on-lt` off origin/main
- Scaffolded PWF baseline from issue #79 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-01

- Completed: member re-check (FREE #76); `probe_lt_gaps.R`; CSV download in `probe_lt_shiny.R`; results in `research/table-engine.md`. All three gaps hold.
- Next: Phase 2, chf_lt() tests first

## Phase 2, 2026-12-01

- Completed: `chf_lt()` and its tests (7d9f80b); `chf_dt()` removed; DESCRIPTION on lt with `Remotes: yihui/lt`.

## Phase 3, 2026-12-01

- Completed: `chf_lt.js` (offsets on the wrapper, through `LT.onMount`), per-table sticky rules, `chf_lt_output()`, chromote tests on a real knit (frozen through scroll, paging and a resize; comma `OutDec` sliders), Shiny frozen-column probe; the Plan review's findings folded (`review-plan.md`). Vignette and README calls swapped to `chf_lt()`.
- Next: Phase 4 prose and research; full test suite

## Phase 4, 2026-12-01

- Completed: vignette and README prose, `chf_caption()` links, NEWS, research files, CLAUDE.md; issues #80, #81, #82 filed; #17 and #56 updated. Full suite green (177, 1 Linux-only skip); lint 0.
- Next: `devtools::check()`, pkgdown article, `/code-check branch`

## Phase 5 and validation, 2026-12-01

- Completed: #79 and #76 bodies (decisions), #17 and #56 bodies (forwarder targets `chf_lt()`), issues #80, #81, #82 filed. `devtools::test()` green; `R CMD check` 0/0/0 at 58d1b84; pkgdown article built and checked in Chrome.
- Code check: seven rounds (findings in `review-round1.md` to `review-round7.md`, fixes in deee878, f497e82, 25541b7, dc75af3, 0cd5ac2, c7545c3, 899fba5); ended by the owner's decision after round 7, with the open items listed in `findings.md`.
- Next: `/gh-pr-push`
