## Outcome

`chf_kable()` writes raw HTML that pandoc reads as Markdown, so a cell whose text started with a
list marker printed as a list without its marker, one starting with `|` as a line block that lost
its `</td>`, `[1]:` as a link reference whose text vanished, and `[^1]:` as a footnote that took
the rest of the table. `chf_pandoc_escape()` now wraps the whole content of such a `th` or `td`,
its spaces included, in a bare `<span>`, after `kable_styling()`. Inline Markdown and `smart` are
kept, as the owner decided (`--` still prints an en dash). The width estimate lost its 40 px list
term. Three plan changes came from measurement: a span around the marker alone breaks on `*`
(pandoc writes overlapping `<span><em></span>`), so the span takes the whole text; the plan review
found that a pipe or markdown kable becomes HTML inside `kable_styling()`, after the escape had
run, and that `#.`, `(@)`, `[1]:` and `[^1]:` also make structure; code-check round 1 found that
`column_spec(link =)` printed a wrapped cell twice, because kableExtra empties the cell's first
text node, which was the space before the span, so the span now holds the cell's spaces. Round 2
found that `header_separate()` splits a header's markup as text and cuts the span; that is a
documented limit. Round 3 enumerated kableExtra 1.4.0's 171 functions: only those two treat a
cell's markup as a string. The durable record is `research/table-engine.md` (the #26 revision in
the width section, and Limits).

## Measurement

`research/table-engine/probe_markdown_cells.R`, pandoc 3.9.0.2 through `pagedown::html_paged`, 51
candidate cells, each in its own document. Raw: 32 lists, 2 line blocks (row kept 1 cell of 2),
`[1]:` printed empty, `[^1]:` held the rest of the document in its cell; the 14 controls stayed
text. Through `chf_pandoc_escape()`: 37 of 37 wrapped, all text, rows whole, the paragraph after
the table in place. A spot check through pandoc 3.6.3 (RStudio's) matched.

Wrong turns, kept: the first probe put every case in one document, so the raw `[^1]:` swallowed
every later table and the raw `[1]:` made later `[1]` cells links; its `after_kept` check first
counted a paragraph pulled inside the cell as kept. Both fixed before the numbers above.

The width probe was not re-run: the old list model indented 0 of `table.csv`'s 1,573 cells and the
escape wraps 0, so no estimate can move.

Tests: `devtools::test()` 349 pass, 0 fail, 1 skip (chef#13) before code-check; `test-chf_kable.R`
206 pass after it. With the escape a no-op, 7 test blocks fail, both render tests among them.
`devtools::check()` 0 errors, 0 warnings, 0 notes; no lint added against scaffold.

## Evidence

`research/table-engine/results_markdown_cells.csv` (rows tagged `case-*`); `review-*.md` in this
directory.

Closed by: PR into `scaffold` (number on open)
