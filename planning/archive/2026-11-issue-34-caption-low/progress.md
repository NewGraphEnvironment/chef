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
- Phase 3: fork NewGraphEnvironment/pagedown, branch move-empty-table-fragment (7fbf08b), draft
  NewGraphEnvironment/pagedown#1 (upstream-draft); soul upstream-projects entry (58315114); fork
  probed (F, FB) and the draft's reprex verified. Nothing posted upstream.
- Phase 4: research/table-engine.md, research/README.md, CLAUDE.md; filed #38 (a table right after
  a heading at a chapter's start prints twice, pre-existing)
- Validation: full suite 128 tests 0 failed (before review fixes); devtools::check 0/0/1 (the note
  is "unable to verify current time", the check's time server, not the package)
- /code-check branch: round 1 clean; round 2: Shiny serves a dependency's whole src dir (moved the
  two files to inst/chf_kable/), probe output guards; round 3: the move ran after paged.js's own
  handlers read the page, so a moved heading kept its old page in the contents and running heads
  (moved to onOverflow, section climbs with its heading); round 4 (inside round 3's fix): heading
  and section steps ran once each, and the content-before guard was untested though it keeps
  paged.js from dropping the rest of the document (both fixed, tests added; caption-piece step
  removed as measured unnecessary). Probe re-run on the final onOverflow handler 16:33-16:42Z.
- Fork moved to onOverflow too (eadd634); soul entry revised (0f8b7136); #38 widened.
- Owner asked whether to fold #33 and #32 in (their bodies gained an Order section today naming
  one move); recommended finishing #34 first; answer pending.
- Mutation table on the final handler (findings.md) ends the code check; probe re-run on it and
  the fork (17:19-17:27Z): all 133 outcomes as before. Fork e9c3282, soul 9d39ebce.
- Final validation: 131 tests 0 failed 1 skip (Linux only); devtools::check 0/0/0; no lint added.
- Next: archive, PR into scaffold
