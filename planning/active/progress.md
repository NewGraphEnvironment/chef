# Progress: chf_kable(): a table starting low on a page loses its caption when the first row moves to the next page (#34)

## Session 2026-11-18

- Plan-mode exploration: phases approved by the owner (target: the whole table moves; upstream: fork + draft)
- Created branch `34-chf-kable-a-table-starting-low-on-a-page` off origin/scaffold
- Scaffolded PWF baseline from issue #34 with approved phases
- Plan review (background Plan agent) folded: review-34.md, findings.md
- Phase 1: probe_caption_low.R reproduces the loss (3 to 7 and 13 paragraphs here); B (chef's
  paged.js handler) and C (pagedown patched) keep the caption everywhere; A1, A2 change nothing;
  D splits row 1; E moves tables that fit. #13's cases unchanged under B.
- Phase 2: inst/js/chf_kable.js (guards: once per table, content before it, no continuation,
  heading and caption pieces move with it; try/catch; window.Paged) in the chef-kable dependency
  (package root, all_files = FALSE); four tests. test-chf_kable.R 76 tests, 0 failed, 1 skip
  (Linux only). Restore-the-bug: handler off -> the low-table test fails (2); guards off -> the
  no-loop test errors (print timeout). No lint added.
- Next: Phase 3 (pagedown fork and draft), Phase 4 docs
