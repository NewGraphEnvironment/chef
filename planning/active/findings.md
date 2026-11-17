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

