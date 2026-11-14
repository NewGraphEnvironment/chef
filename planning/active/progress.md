# Progress — chf_caption(): the numbered caption for a widget table, replacing my_tab_caption() (#9)

## Session 2026-11-14

- Plan-mode exploration — phases approved by user (Quarto: stop and point to tbl-cap;
  backwards compatibility not a constraint, the #17 forwarder adapts)
- Created branch `9-chf-caption-the-numbered-caption-for-a-w` off origin/scaffold
- Scaffolded PWF baseline from issue #9 with approved phases
- Next: start Phase 1
- Phase 1: five gitbook probes (`research/table-engine/probe_caption.R`). A tag in its own chunk,
  `cat()` under asis, and a tag prepended to the widget are all numbered; DT's own caption and a
  `_` label are not. Quarto is detected through `opts_knit$get("quarto.version")`. Plan review
  (Plan agent) spawned 16:41Z, running in the background.
- Phase 2: `chf_caption()` returns an htmltools tag; refuses a NULL, non-string or
  bookdown-unreadable label, and stops under Quarto. 40 expectations pass, including a gitbook
  render reading "Table 1.1:" and both references. Each guard (label pattern, NULL label,
  Quarto, tip_flag) mutated away in a scratch copy turns one test red.
