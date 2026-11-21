# Plan review for #54 (Plan agent, spawned 2026-11-21T08:33Z, delivered by reply)

Verdicts by the session, each probed or reasoned against the code (2026-11-21).

## Blockers raised

1. **Stopping rule uses `page` (header + widest row), a lower bound; a page of many rows needs up to `table`.**
   - **Declined.** `page` is the same measure that decides whether a table is wrapped at all (#10). A table that is never wrapped is only held to `page` ≤ text block either, and the research recorded tables with `table` > 589 and `page` ≤ 589 that printed (`pscis_10` at 12 px).
   - A picked table is therefore no worse than an unwrapped table chef already accepts. The owner's gate wording names the header and widest row.
   - Recorded in findings as a known limit shared with the wrap decision.
2. **The print test's premise cannot key on ids, which break mid-number on `scaffold`.**
   - **Accepted.** It was already seen in the probe of the full table at 11 px: pages 10 to 14 hold no whole id. The premise keys on the comments' opening words instead; the comment column prints whole on both trees.
3. **A picked `col_width_min` column would lose the caller's min-width to the later floor declaration.**
   - **Accepted, already in the design.** The floor goes on the header cell only in such a column, and its body cells take the class alone. A test asserts one min-width per cell.

## Gaps

- **Column = element index, not colspan.**
  - **Accepted.** `column_spec()` (`xml_child(row, j)`), `chf_kable_ncol()` and `chf_kable_cells()` all count element children. The walker counts elements and styles whatever element sits at j, as `column_spec()` does.
  - The walker test is rewritten to match.
- **`<td>` directly under the second `<tbody>`.** **Accepted:** the column count resets at `<tbody>` as well as at `<tr>`.
- **tfoot skip, continue to the next tbody.** Already in the design.
- **Two-body test needs a column of 2 or less.**
  - **Disproved for our fixture.** `chf_kable_ncol()` reads 3, since the first tbody's row is `[1, x, 3]`; probed in R.
  - The reviewer's shape had no `<tr>` after `<tbody>`.
- **How `chf_kable_height()` learns the picked set.**
  - **Accepted.** It reads the `chf-kable-break` header cells and their floor from the HTML it is given, so the picker, the estimate, the test and the probe cannot drift. No `chf_kable_pick()` is passed around.
- **The floor in CSS.** Written with `sprintf()` in px, from the px the table is measured at (body size for a caption of several pieces). `width_min` is escaped. All accepted.
- **Tie-break.** **Accepted:** the next column is picked by `page` saving, then by `table` saving.
- **The floor cap ignores each column's widest character.** **Accepted as a comment:** it is the same limit as today's every-cell wrap.
- **The identity guard is too narrow.**
  - **Accepted:** add a list-marker cell (span) and a cell with no style.
  - Probed: `column_spec()` writes `style="min-width: 1in; "` on an unstyled cell.

## Ordering

- **A Chrome `min-width` probe before Phase 3.** **Accepted:** a quick print of the long-comment page with the class and floor added by hand.
- **The row-height probe has no paged.js and no 11 px.** Noted; the print test covers 11 px.

## Acceptance (print test)

- **Threshold.** Set it in pt, between the widest group measured on `scaffold` and the floor content (about 20.6 pt), after measuring both. The starting candidate is 15 pt.
- **Header band.** Words from the top margin down to the first comment's opening word.
- **Premise brittleness.** Accepted as a risk. The premise is asserted, so a move fails loudly; the fixture is re-sized if the fix moves the rows.

## Stale text

The CSS comment, `R/chf_kable.R` comments (`:290`, `:481`, `:563`, `:600`, `:615`, `:657`, `:228`, `:253-263`), the warning text at `:315`, the test comment at `:974-976`, and NEWS.md.

- **Accepted.** A NEWS step is added.

## Scope

`chf_mark_rows()` is left as it is: it reads only the first tbody, a separate matter.
