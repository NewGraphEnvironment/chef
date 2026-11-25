# Progress — A readable type scale for chf_kable() tables in the paged PDF (#46)

## Session 2026-11-20

- Plan-mode exploration — phases approved by user
- Created branch `46-a-readable-type-scale-for-chf-kable-tabl` off origin/scaffold
- Scaffolded PWF baseline from issue #46 with approved phases
- Next: start Phase 1

## Session 2026-11-21

- Phase 1: probe_type_scale.R prints the four scales; results, web caption sizes and pictures
  committed. Finding: above ~9.75 px the 13-column table wraps, and wrap with long rows collapses
  columns to one letter (B page 14). Owner question on the scale is next.
- Phase 2: chf_kable_paged_type() adds `chf-kable-paged` and drops kableExtra's caption size in
  the paged PDF; chf_kable.css sets the caption (9 pt bold, zero specificity) and the cells' line
  height (1.3); chf_kable_type() feeds the estimate. test-chf_kable.R green (94 blocks, 1 Linux-only
  skip), including three print tests (caption 9 pt bold / 6.75 pt text; report caption rule wins;
  body line-height 1.6 does not reach cells).
- Phase 3: ?chf_font and ?chf_kable state the scale and the new limits; NEWS; research
  "Type scale (#46)" section and index; #45 body gains "What #46 changes"; #48 notes the probe
  and #50; filed #50 (wrap + long rows collapse columns).
- /code-check branch: 4 rounds. R1 three findings (pipe caption estimate, `:where()` specificity,
  probe control) fixed; R2 clean; R3 Bootstrap cell rule beat chef's line height, fixed at (0,2,3),
  Bootstrap padding filed #51; R4 found a gap inside R1's fix (pipe kable line height), fixed in the
  docs; ended by enumeration (12 table populations, 9 competing stylesheets). Verdict in
  review-verdict.md.
