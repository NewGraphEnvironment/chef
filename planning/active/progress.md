# Progress — chf_kable(): pandoc reads each cell as Markdown, so a cell of '-' prints as a bullet (#26)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Gate: also escape a leading `| ` (line block), owner 2026-11-17
- Created branch `26-chf-kable-pandoc-reads-each-cell-as-mark` off origin/scaffold
- Scaffolded PWF baseline from issue #26 with approved phases
- Next: start Phase 1
- Phase 1: probe_markdown_cells.R measured 42 candidates; escape changed to a span around the whole cell text (a span around `*` alone breaks pandoc's emphasis nesting)
- Phase 2: tests for the escape (unit, restyle, escape = FALSE, pipe, header) and paged/web renders; all fail before the fix; render_chf_kable() gains print = FALSE
