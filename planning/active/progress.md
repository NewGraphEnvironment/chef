# Progress — Warn in chf_kable() when a table is too wide for the paged PDF (#10)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user; gate decisions: warn and let words break in
  that table only; text width from `chef.width_paged`, default 589 px
- Created branch `10-warn-in-chf-kable-when-a-table-is-too-wi` off origin/scaffold
- Scaffolded PWF baseline from issue #10 with approved phases
- Next: start Phase 1
- Phase 1: `probe_table_width.R` measured each of #1's plain-layout kableExtra configurations in
  Chrome. Hung 742–752 px, printed 547–577 px, text width 589 px: the inference holds. Found what
  sets the width (bold headers, breaks after a hyphen before a letter, pandoc's non-breaking space
  after abbreviations, browser padding and spacing) — `findings.md`
