# Plan review — #3 (Plan agent, spawned 2026-11-13T05:07:45Z, delivered after the harness commit 2275bb3)

Findings, condensed, with what was done about each.

## Facts it settled from Quarto's bundled files

- No Typst list of tables: `lot` is `$pdf-all` only (`share/schema/document-toc.yml:77-81`,
  `format-aliases.yml:3`); the Typst template has only `toc`. `in_lot` measures our raw `#outline`.
- No Quarto file makes figures breakable; `make_typst_figure` (`share/filters/main.lua:23758ff`)
  wraps each table in `#figure(kind: "quarto-float-tbl")`.
- `typst-template.typ:29` justifies text, so cell text hyphenates.
- HTML cross-references join "Table" and the number with U+00A0 (`main.lua:13862`).
- HTML table processing carries inline `style` only (px to pt, `typst_css.lua:483`): kableExtra's
  inline font-size would carry, gt's id-scoped `<style>` does not.
- gt in Typst falls through to `as.tags()`, so it reaches Typst as raw HTML.
- kableExtra attaches HTML dependencies; `always_allow_html` applies to markdown/ipynb only
  (`share/rmd/execute.R:132-135`).

## Findings and disposition

| # | Kind | Finding | Disposition |
|---|---|---|---|
| 1 | Blocker | Quarto HTML/PDF names collide with #1's `out/web`, `out/*.pdf` | Already done: `q_` stems, `out/typst/`, `typst/` file prefix |
| 2 | Blocker | `norm()` misses U+00A0 | Already done (measured the same), checks.csv re-diffed unchanged |
| 3 | Blocker | No vertical overflow check | Covered by `ids_stacked`: measured, poppler clamps the overflowing rows to one y (722 pt), so a below-margin count would not fire; stacked ids does |
| 4 | Gap | kableExtra may be refused in Typst | Measured: refused; `prefer-html` markdown-only. kableExtra recorded once, `kable_html` added |
| 5 | Gap | Pipe-table widths starve narrow columns | Measured (comment 85%); `words_overlap` added, `tbl-colwidths: false` axis |
| 6 | Gap | No keep-rows-whole variant | Done: `rowkeep` (`#set table.cell(breakable: false)`), breakable runs only |
| 7 | Gap | Breakability not named | Done: `breakable` axis, `_brk` |
| 8 | Gap | Hyphenated header words vs `header_min` on `_c9` | Phase 3 spot-check checkbox |
| 9 | Gap | id-column slack tuned on paged.js | Phase 3 spot-check checkbox for any `ids_wrapped` TRUE |
| 10 | Gap | run_quarto.R mechanics | Already done as listed |
| 11 | Gap | LoT is a workaround | In the `.qmd` comment; write-up must say so |
| 12 | Gap | Book: no lot, smoke, numbering | Phase 4 checkbox; book source carries the outline |
| 13 | Ordering | Smoke before checks before grid | Followed |
| 14 | Assumption | `table.header` emitted and repeated | Measured by `header_pages`; keep `.typ` for kept runs (Phase 3) |
| 15 | Assumption | Caption form | Measured "Table 1:" in Typst, "Table 1.1:" in HTML |
| 16 | Assumption | Unresolved ref prints `?@tbl-engine` | Phase 3 checkbox: add the guard |
| 17 | Assumption | gt type size | Phase 3 spot-check |
| 18 | Assumption | poppler word extraction from Typst | Seen whole in the smoke page images |
| 19 | Scope | Grid size; 6.75 pt small type | Full grid kept (cheap); small type 7 pt, stem `_f7` in `out/typst/`, distinct from #1's px `_f9` |
| 20 | Scope | fpr_kable, fixed, wrap out of scope | Agreed: scroll box stripped by table processing; Typst hyphenation stands in for wrap |
| 21 | Acceptance | No decision rule | Written into task_plan.md before the grid results were read |
| 22 | Acceptance | Separate file for Typst columns | Done: `checks_quarto.csv` |
| 23 | Acceptance | Prose cannot be identical | Agreed: same sentences, Quarto `@tbl-engine` syntax, "After the table:" verbatim |
| 24 | Acceptance | Commit PDFs and `.typ`? | Phase 3 checkbox |
