# Progress — Backlog move 5: captions that read on any page, and the test data's licence line (#63)

## Session 2026-11-22

- Plan-mode exploration — phases approved by user
- Created branch `63-backlog-move-5-captions-that-read-on-any` off origin/scaffold
- Scaffolded PWF baseline from issue #63 with approved phases
- Next: start Phase 1
- Phase 2 (#58): dropped the Open Government Licence claim from `inst/testdata/README.md` and its three copies in `data-raw/` and `research/`; `git grep -i 'open government'` outside `planning/` now finds nothing
- Phase 1 (#60, #62): inline `caption-side: top` on every `chf_kable()` caption (`chf_caption_top()`) and on the caption `chf_dt()` hands DT; `width: 100%` on `chf_caption()`'s table; Bootstrap 5 render test via a shared `print_pdf()`; the article's interim rule out; NEWS bullet
- Plan review folded in (`review-63.md`); render test proven against each fix reverted; phone-width screenshots of the site build and the installed vignette checked
- Full suite 19:42-19:45 UTC: 158 tests, 0 failed, 0 errors, 1 skip; lint 0 on scaffold and branch; `check_pkgdown()` clean
- Issue bodies #60, #62, #63 record the gate decisions
- Commits: bf4e1b7, 24feb5a, 1851b5a, and the substring fix
- Next: second full suite run, `/code-check branch`, archive, PR
