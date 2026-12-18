## Checklist read

- `code-check.md`: the prose of the 14 H3 under `## Mechanisms` (table rows skipped); outside them 3 headings in full: "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers". 22 of its 39 H3 not read.
- `code-check-r.md`: 18 of 136 headings, long lines cut: A `data-raw/` script must load the source tree; Tests that silently do not run; testthat counts an uncaught error; A `skip_if_not()` skips only its own block; `expect_gt()` and friends; `paste()` with a zero-length argument; `strsplit()` drops a trailing empty field; Under `R CMD check`, tests run from a temp dir; A library call that dispatches on a global option; `vapply(..., USE.NAMES = FALSE)`; One very long table cell hangs paged.js; `kable()` with no `format`; `match()` treats NA as a matchable VALUE; Long non-ASCII text; A `pkg::` call in a test; A `function(...)` mock; `tryCatch()` nests its handlers; knitr and pandoc rewrite a caption. The rest not read.
- `code-check-shell.md`, `code-check-spatial.md`: index only; the diff has no shell or spatial code.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** research/table-engine/probe_caption_low.R:39 — The new comment says today's `rows_split` "counts the page boundaries whose text does not balance". It leaves out the 1 added when the table's first page does not balance (the helper's comment and decision 5 both state it), so a reader of a re-run's CSV takes the number for one more boundary than there is. Probe: `probe_caption_low.R B before=0 cases=row1_tall_unmarked` at 839fff3 writes `rows_split` 2, while the messages name one boundary (page 4) and the first page (3); `two_piece` at 5 paragraphs writes 3, with two boundaries (pages 7 and 8) and the first page (5). Adding "plus 1 if the first page does not" makes it true. The comment's other claims hold: the three committed files date from 2026-11-18, before #89; the footnote case reads 1 at 0 and 5 paragraphs; `two_piece` at 0, where no id prints, reads NA. Not a line round 1 changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Noted, older than this branch

- research/table-engine/probe_caption_low.R:228 — `again`, which the header says tells whether the closing sentence printed, matches the substring in "against", a word of the prose paragraph (line 77). It is therefore TRUE for any run with a paragraph before the table, and can sit beside a `rows_split` of NA that means the sentence is missing. In the committed cases file `row1_tall_unmarked` reads FALSE at 0 paragraphs and TRUE at 5 and 13. This branch only moved the expression to its own line.

## Probed and sound

- **CI's PDF reader.** The stored macOS prints, read by poppler 24.02.0 on Linux (`pdftotext -bbox`, its words put in place of `pdf_data()`), read 0 on all four unsplit prints. A Linux Chrome print is still unchecked.
- **Other page breaks and line heights.** The three print tests pass in Times New Roman. In Georgia and Verdana the long table's "reads 0" and "exactly 1" checks fail, but chef's own script warns there that row 119 is too tall for a page, or that the table is too wide for it, so the premise is gone. With chef's shipped default the existing 120-row test already fails on such a warning.
- **Locale.** Under `LC_ALL=C` the long print reads 0 and `text_fold()` gives the same text.
- **Fixture premises.** Asserted: consecutive table pages, more than two of them, "width" in the header, one page for five rows, one "After". No last printed line on either long table holds its row's id, so a moved line is never a whole row. The five-row table ends about 320 pt above the bottom margin.
- **The moved pick rule.** Old and new `rows_split_blind()` agree on 300 random tables (281 with a hit) and find none on the committed CSV; `cols_text_fiss` is identical, `pick()` is unchanged, and nothing else in the script came from the helper. Site 18597 is absent from the CSV, and the #88 archive names it as the row left out.
- **`data-raw/vignette_paged.R`.** Everything it reads from the helper is still there, and the messages its stop refers to are printed.
- **Recorded measurements reproduced.** One balancing height on each of the five prints, and 9 to 36 characters off with the last line gone; 13 and 12 with rows allowed to break; no quote, dash or ellipsis in either table; pdftools, poppler and pagedown versions.
- Every package the tests reach with `::` in the new code is in `DESCRIPTION`, and testthat's floor (3.2.0) covers the mock.
