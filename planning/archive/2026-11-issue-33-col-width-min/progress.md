# Progress — chf_kable(): a col_width_min outside the table's columns stops with kableExtra's error (#33), with #32

## Session 2026-11-19

- Plan-mode exploration — phases approved by user
- Created branch `33-chf-kable-a-col-width-min-outside-the-ta` off origin/scaffold
- Scaffolded PWF baseline from issues #33 and #32 with approved phases
- Next: start Phase 1
- Phase 1 committed 616e781: col_width_min check, review findings 5-9 folded in, #41 filed
- Phase 2 committed 805f8c1: MAC_CHROMIUM_TMPDIR in render_chf_kable(); socket-safe cleanup
- Full suite at 805f8c1: 495 passed, 0 failed, 1 skipped (Linux-only #16 test); lints 0 vs 0 on origin/scaffold
- code-check round 1: one finding, reproduced: column_spec() styles no header cell (include_thead = FALSE),
  so the count is body rows only; fixed with tests
- code-check round 2: one finding, inside round 1's fix, reproduced: the count went through chf_kable_cells(),
  which drops spanning cells; kableExtra counts every element child. chf_kable_ncol() now reads the kable as
  kableExtra does (parser options, first table, tbody, element children), leaves out cell-less rows (#41),
  and a test checks it against column_spec() itself over nine shapes. #41's body gained the empty-row case.
- code-check round 3: clean; the loop ended by enumerating the nine choices the count shares with column_spec()
- Full suite at 7436364: 508 passed, 0 failed, 1 skipped
