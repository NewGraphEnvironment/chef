# Progress — chf_dt(): the interactive table on DT, replacing my_dt_table() (#8)

## Session 2026-11-13

- Plan-mode exploration — phases approved by user
- Created branch `8-chf-dt-the-interactive-table-on-dt-repla` off origin/scaffold
- Scaffolded PWF baseline from issue #8 with approved phases
- Next: start Phase 1
- Phase 1: wrote `tests/testthat/test-chf_dt.R`; before `chf_dt()` exists, all 8 unit tests
  error and the knit test skips under `test_file()` (no `NOT_CRAN`)
- Phase 2: `R/chf_dt.R` (with `chf_css_size()`), `DT` in Imports, `chf_dt` exported; full suite
  131 pass, 1 skip (chf_kable tall row, #13), 0 lints. Parity with `my_dt_table()` identical on 4
  calls (findings.md). Plan review delivered (review-plan.md): no blocker; folded a
  dependency check and two Phase 3 additions
- Phase 3: NEWS line; research/table-engine.md revised note for #8; filed #17 (staticimports
  forwarders for `chf_dt()` and `chf_caption()`, once chef is public); edited #8's body
  (signature, forwarder box to #17) and #9's forwarder box to name #17, kept in both bodies
- /code-check branch round 1 (review-round1.md): 1 fragile finding, `format()` in
  `chf_css_size()` read OutDec/digits; fixed with `sprintf("%.15g")`, test added and shown to
  fail on the old line
- /code-check branch round 2 (review-round2.md): the diff is clean, and the round 1 fix holds
  (shown to fail on the old line). One fragile finding outside the diff: `chf_kable()` writes a
  fractional font through kableExtra's `paste0()`, which follows OutDec. Reproduced and filed as
  #18, outside #8's scope
- /code-check branch round 3 (review-round3.md): named the mechanism (a number turned into
  text reads OutDec/scipen/digits) and enumerated every value `chf_dt()` writes, built under six
  option sets. Two instances, both reproduced. (1) The lengthMenu labels `c(5, ..., "All")`
  read scipen: fixed with string literals, test fails on the old line. (2) DT 0.34.0 writes the
  filter slider's data-min/max with OutDec: upstream, filed as #19, not worked around
- /code-check branch round 4 (review-round4.md): the round 3 fix holds and its test fires. One
  doc finding, confirmed: `renderDT()` defaults to server-side processing, where the buttons
  export only the page on screen; roxygen now gives `server = FALSE` for Shiny
- /code-check branch round 5 (review-round5.md): Clean. It checked 15 behaviour claims across
  roxygen, NEWS and research against every output each names. The loop ended on a clean round
  from round 3 on, with no round finding a defect inside a previous fix. 5 rounds plus the plan
  review: 6 reviewer agents
