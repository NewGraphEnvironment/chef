# Progress — chf_kable(): pandoc reads each cell as Markdown, so a cell of '-' prints as a bullet (#26)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Gate: also escape a leading `| ` (line block), owner 2026-11-17
- Created branch `26-chf-kable-pandoc-reads-each-cell-as-mark` off origin/scaffold
- Scaffolded PWF baseline from issue #26 with approved phases
- Next: start Phase 1
- Phase 1: probe_markdown_cells.R measured 42 candidates; escape changed to a span around the whole cell text (a span around `*` alone breaks pandoc's emphasis nesting)
- Phase 2: tests for the escape (unit, restyle, escape = FALSE, pipe, header) and paged/web renders; all fail before the fix; render_chf_kable() gains print = FALSE
- Phase 3: chf_pandoc_escape() wraps a th/td whose text starts with a list marker or | in a span, before kable_styling(); chf_pandoc_lists() and the 40 px term removed. chf_unbreakable() needs no change: a whole-text span keeps smart's abbreviation join (Phase 1). kable tests: 196 pass, 0 fail
- Phase 4: roxygen (a cell is read as Markdown), NEWS bullet, research/table-engine.md revision and README row; #26 body gains the | decision and the mechanism
- Plan review landed (review-plan.md): escape moved after kable_styling() (pipe/markdown kables were missed), #. (@) @. [1]: [^1]: added, nested-table cells left alone, limits documented; 203 kable tests pass, 7 guards fail with the escape disabled
- Validation: devtools::test() 349 pass / 0 fail / 1 skip (chef#13); lintr no new lints against scaffold; devtools::check() 0/0/0
- code-check round 1: column_spec(link =) printed a wrapped cell twice (fixed: span holds the cell's spaces); a research sentence understated the escape (fixed); 206 kable tests pass
- code-check round 2: header_separate() splits a wrapped header's markup (reproduced; documented as a limit, not inside round 1's fix)
- Probe now runs the escaped variant through chf_pandoc_escape() itself (the shipped form): 37 of 37 wrapped, all text, rows whole
- code-check round 3: Clean, with an enumeration of kableExtra 1.4.0's 171 functions: two touch a cell's markup as a string (column_spec(link =), fixed; header_separate(), documented). Loop ended: 3 rounds, no defect inside a previous fix
