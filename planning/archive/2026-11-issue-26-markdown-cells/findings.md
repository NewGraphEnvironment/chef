# Findings — chf_kable(): pandoc reads each cell as Markdown, so a cell of '-' prints as a bullet (#26)

## Issue context

## Problem

`chf_kable()` writes its table as raw HTML into the knit, and pandoc parses Markdown inside HTML blocks (`markdown_in_html_blocks`). So pandoc reads every cell's text as Markdown:

- a cell that is `-`, `+` or `*` prints as an empty bulleted list, a bullet where a value belongs;
- `1. Culvert replaced` prints as a numbered list and loses its `1.`; `2019. Next` becomes a list starting at 2019;
- `*text*`, `` `text` ``, `H~2~O` and `m^3^/s` are rendered as emphasis, code, subscript and superscript;
- `smart` turns `--` into an en dash, `...` into an ellipsis, and straight quotes into curly ones, and joins an abbreviation (`e.g.`, `Ltd.`) to the next word with a non-breaking space.

Measured with pandoc 3.9.0.2 through `pagedown::html_paged` in the code review for #10 (`planning/archive/` of that issue, review round 3). `fpr::fpr_kable()` writes the same HTML, so the reports have this today; it is not new in chef.

## Why it matters beyond the bullets

#10's width check has to model pandoc's rewriting to estimate a table's width (the abbreviation join, the dashes and ellipsis, a list's 40 px indent). Inline formatting it does not model (a monospace code span) can make a table print wider than estimated.

## Options

- **Pass the table to pandoc untouched**, as a raw HTML block (```` ```{=html} ````). Cells print as written, and the width check can drop its pandoc model. But the reports rely on some of the rewriting: `options(knitr.kable.NA = "--")` prints an en dash today and would print `--`. bookdown's `(#tab:)` caption numbering would need checking under a raw block.
- **Escape the Markdown that changes structure** (a leading list marker) and keep the rest. Fixes the bullets, keeps `--` as an en dash; the width model stays.
- **Leave it**, and document that a cell is read as Markdown.

## Decisions

- **Escape the Markdown that changes structure, and keep the rest** (owner, 2026-11-16). `chf_kable()` escapes a leading list marker (`-`, `+`, `*`, `1.`, `2019.`, `a)`, `(1)`, a capital letter and period followed by two spaces) so the cell prints as written. Inline formatting and `smart` are left alone: the `--` NA placeholder still prints an en dash, and `*text*`, `H~2~O` and `m^3^/s` still render.
- The width check keeps its pandoc model. Once list markers are escaped, the 40 px list indent no longer applies to escaped cells, so the model's list handling goes with the fix. A code span still reads 6.9 px narrow, and that stays documented as a limit.



## Order

First in the `R/chf_kable.R` lane, run in its own worktree beside #16 and #4. #13 starts once this merges, because a row-height estimate there would build on the width model this changes.


## Phase 1: which leading marks pandoc turns into structure (2026-11-17)

`research/table-engine/probe_markdown_cells.R` → `results_markdown_cells.csv`, pandoc 3.9.0.2
through `pagedown::html_paged`, 42 candidates raw and 32 of them escaped.

- **Raw:** 29 candidates become a list (`-`, `+`, `*`, `- - -`, `* * *`, `1.`, `1)`, `2019.`,
  `(1)`, `a)`, `a.`, `(a)`, `A)`, `x.`, `i.`, `iv.`, `(iv)`, `B.  Russell`, `c.`, `d.`, `f.`,
  `n.`, `p. one`), and `| a` and `|` become a line block **and drop the cell's `</td>`**, so the
  row has one cell where it had two. Every control stays text (`B. Russell`, `B.`, `-5`,
  `1.5 m`, `1.x`, `x - y`, `# of fish`, `***`, `a | b`). `p. 12` stays text with a
  non-breaking space (the abbreviation join wins), but `p. one` is a list.
- **Escaped:** all 32 print as text, each row keeps both cells, and the text reads as written
  except where inline Markdown and `smart` apply, as decided (`- *a* b` → `- <em>a</em> b`,
  `1. x -- y` → `1. x – y`).

**Mechanism changed from the plan: the span goes around the whole cell text, not the mark
alone.** `<span>*</span> * *` makes pandoc pair the star inside the span with one after it and
write `<span><em></span> </em> *` (malformed). `<span>* * *</span>` prints `* * *`. A whole-text
span also keeps `smart`'s abbreviation join (`<span>p. 12</span>` → `p.&nbsp;12`), so
`chf_unbreakable()` needs no change for escaped cells.

**Pattern:** over-escaping is harmless (a span around text pandoc would not have made a list
changes nothing pandoc writes), so the escape keeps the width model's existing marker regex,
which already errs wide (`B.` alone, `p. 12`), plus a leading `|` before a space or the cell's
end. A multi-line cell `- a\n- b` raw is a two-item list that also loses `</td>`; inside a span
it prints `- a - b`.

## Phase 3: the width probe's estimates cannot move (2026-11-17)

`probe_table_width.R` estimates from `knitr::kable()` of `table.csv` subsets. The old list model
(`chf_pandoc_lists()` from origin/scaffold) indented 0 of the table's 1,573 cells (header and
body), and `chf_pandoc_escape()` wraps 0 of them, so every `est_px` and `est_page_px` is
unchanged by construction. The probe was not re-run in Chrome: it would measure the same tables
and the same estimates.

## Plan review: more marks, and a probe that isolates each case (2026-11-17)

The review's extra marks are now probe cases. Sharing one document let the raw `[^1]:` footnote
take every table after it, and the raw `[1]:` reference turn later `[1]` cells into links, so
each case is now knit alone with a paragraph after the table (`after_kept`). Re-run, 51
candidates: raw, 32 lists, 2 line blocks (1 cell of 2), `[1]: Smith 2019` printed empty, and
`[^1]: note` held the rest of the document in its cell (1 cell, paragraph lost); 14 controls
text. Escaped, all 37 text, 2 cells, paragraph kept; the two not as written are the inline cases
kept on purpose. pandoc 3.6.3 (RStudio's) spot-checked the same by hand.
