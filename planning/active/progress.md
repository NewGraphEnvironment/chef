# Progress — chf_kable(): a fractional font size follows OutDec, so 10.5 reaches the CSS as "10,5px" (#18)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user
- Created branch `18-chf-kable-a-fractional-font-size-follows` off origin/scaffold
- Scaffolded PWF baseline from issue #18 with approved phases
- Next: start Phase 1
- Phase 1: added "a fractional size is written the same whatever OutDec and digits say" to
  `test-chf_kable.R`. On the unfixed code (`NOT_CRAN=true`, `devtools::test(filter = "chf_kable")`)
  it fails all 3 assertions (`font = 10.5`, `font = 12.75`, `chef.font_paged = 10.5`); every
  other chf_kable test passes, 1 skip.
