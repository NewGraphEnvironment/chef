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
- Plan review (Plan agent, spawned 23:55Z) delivered after Phase 1: `review-plan.md`. B2, B3 and
  G1 were already settled by Phase 1's measurements; B1, B4, G4–G9, A1, O2 and AC1–AC2 folded into
  Phases 2–4 as checkboxes; S1 (pin cell padding) not taken, since it changes the look
- Phase 2: `chf_kable_width()` (internal) estimates the narrowest width from the kable's HTML:
  ICU line breaks, pandoc's abbreviation joins, Helvetica AFM via a PDF device at 12 pt scaled,
  bold headers, browser padding and spacing. 2.8–4.0 px over Chrome in all 18 probe rows.
  Bracket prints (10 col 12 px, 11 col 11 px, 12 col 10 px, up to 600 px in Chrome) all printed
  inside the margins: the whole table's width over-warns. Header alone 656 px in the table that
  hung; header + widest row ≤ 584 px in every table that printed. `probe_wide_row.R` running to
  test one too-wide row under a header that fits
- Measure corrected by evidence: `probe_wide_row.R` showed one too-wide row prints past the margin
  rather than hanging; a too-wide header hangs. The check now uses the header with the widest row
  (`chf_kable_width()[["page"]]`): 710–712 px for the table that hung, 515–563 for every table
  that printed. Full-comment rows-whole runs at 9 col 12 px hang from the tall row (#13)
- Phases 3–4: tests for the warning, the wrap class, the option, non-HTML tables, type sizes,
  line breaks, non-Latin-1 text, devices, the stylesheet and two print tests (the 12 px table
  now prints, with the warning in the document; the default prints with none). `chf_kable_fit()`
  warns and marks the table; `chf_font_px()` reads the size; roxygen states the check and its
  assumptions. Unit run: 0 failures
- Phase 5: `research/table-engine.md` revised (header, answer item 3, the Width bullet, Limits,
  invocation count); NEWS line. Full suite 2026-11-16 00:26 UTC: 94 tests, 0 failed, 0 errors,
  1 skipped (#13)
- Code check round 1 (`review-round1.md`): 4 findings, all fixed. ICU breaks after `/` and keeps
  `2019-07-09` whole, the opposite of Chrome; pandoc joins abbreviations after `(`, `/` and quotes;
  the PDF device took its family from `pdf.options()`; a run count read 12 for 14
- Code check round 2 (`review-round2.md`): 3 findings, all fixed; the first was inside round 1's
  fix (ICU patched on a sample still differed from Chrome). `probe_breaks.R` derived the rule from
  Chrome over the whole population (288 strings); all agree after the fix. `<br>` now becomes a
  line break, so no abbreviation joins across it. R measured `-` as a minus sign: the estimate's
  error against Chrome went from 2.8–4.0 px to 0.5–1.0 px. Width and wide-row probes re-run
- Code check round 3 (`review-round3.md`): enumerated every transformation between kable's HTML
  and Chrome's glyphs, end to end. Fixed the narrow members: a leading list marker (pandoc makes
  a list, 40 px per level), pandoc's `--` `---` `...`, a word-initial hyphen before a non-ASCII
  letter, the stand-in for non-Latin-1 characters (Æ, 1 em). Re-verified with the reviewer's
  end-to-end probe (107 values, 54 sequences: only a code span, 6.9 px, and a 0.9 px case stay
  narrow) and `probe_breaks.R` (288 of 288). Code spans, HTML cells and later styling are
  documented limits; pandoc's Markdown reading of cells filed as #26
- `/code-check branch` complete: 3 rounds (4, 3 and 1 findings plus round 3's enumeration), ended
  by the enumeration. Full suite 2026-11-16 01:18 UTC: 100 tests, 0 failed, 0 errors, 1 skipped
