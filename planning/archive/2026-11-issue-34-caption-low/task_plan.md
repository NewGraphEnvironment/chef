# Task: chf_kable(): a table starting low on a page loses its caption when the first row moves to the next page (#34)

If we do this, a chf_kable() table that starts low on a page keeps its numbered caption in the paged PDF; if we never do, such a table prints without "Table N:" while cross-references still name it.

## Context

Under `.chf-kable tr { break-inside: avoid; }` (#7), a table that starts low on a page, whose
first row does not fit below the caption and header, sends row 1 whole to the next page. The
fragment left behind holds the caption and thead with no body row. pagedown 0.24's
`hideEmptyTables()` (`resources/js/hooks.js:592`) then hides it, and `repeatTHead()` (:661)
gives the next page a header with no caption. The PDF has no "Table 1.1:", though the
cross-references still print it. Reproduced in #13's code-check round 4 (8 to 10 paragraphs of
prose, row 1 at 1,050 characters, unmarked), and it happens on scaffold before #13 too.

What exploration found:
- `hideEmptyTables` hides a fragment with no `tbody > tr`, or one whose break falls on row 1's
  first cell. It decides the fragment is empty and hides it. It never moves the table.
- paged.js 0.1.43's `findOverflow` (paged.js:1675) honours `break-before: avoid` and
  `data-previous-break-after="avoid"` on the overflowing node by breaking at `nodeBefore()`.
  For row 1 that is the thead, and hooks.js:581 moves a break inside a thead past it again.
  So a CSS-only "avoid" probably lands back on row 1, but that is a guess until probed.
- Every render test starts its table near the top of a page (`render_chf_kable()`,
  `tests/testthat/helper-render.R:34`), so none can reach this case.
- There is no NewGraphEnvironment fork of pagedown, and no pagedown entry in soul's
  `research/upstream-projects.md`. The open upstream issues worth reading are rstudio/pagedown
  `#321` (last rows hidden) and `#299` (overflowing cell content lands in the wrong column on
  the next page).

## Decided at the gate (owner, 2026-11-18)

- **Target: the whole table moves.** Caption, header and row 1 go to the next page together.
  If several candidates do that, take the least invasive: CSS first, then a script chef ships.
  "Row 1 breaks in place" is the fallback only if no candidate moves the table cleanly. Fall
  back to it only after reporting the probe numbers.
- **Upstream: fork + draft.** Fix `hooks.js` on a NewGraphEnvironment fork of pagedown, file an
  `upstream-draft` issue on the fork, and draft the rstudio/pagedown issue text. Nothing is
  posted upstream without the owner's word.
- Branch from `origin/scaffold`, and open the PR into `scaffold` (CLAUDE.md "Branches").

## Phase 1: Reproduce and probe the candidates

- [x] `research/table-engine/probe_caption_low.R`: the 20-row test table through `chf_kable()`
      (pkgload from the source tree), with the tests' page set-up (letter, 30 mm margins, 10 pt,
      `caption { break-inside: avoid; break-after: avoid; }`) and chef's stylesheet. Before the
      table, 0, 4, 8, 10, 12 and 14 paragraphs of prose. Row 1's comment at about 1,050
      characters, unmarked, plus a short-row control. Each print is checked for: "Table 1.1:"
      present, its page against row 1's page, ids missing, `rows_split()`, row 1's cells in
      their columns, pages, and print time. Results go to `results_caption_low.csv`.
- [x] Reproduce on the scaffold tip with no new rule. (Planned as "8 to 10 paragraphs", from round
      4's set-up; in this book it is 3 to 7 and 13, findings.md.)
- [x] Candidate A, CSS: `break-before: avoid` on `.chf-kable tbody > tr:first-child` (alone,
      and with `thead { break-after: avoid; }`). Does paged.js move the break before the table?
- [x] Candidate B, chef script: a paged.js handler shipped in `inst/` beside `chf_kable.css` in
      the same `htmlDependency`. Where a table fragment on the page holds no body row, it moves
      the break token to the table (or the element before it), so the whole table moves.
      Scope it to `.chf-kable` tables, and check what it does beside pagedown's own handler.
      *Review (review-34.md) adds the guards B ships with:* (a) move each table at most once;
      (b) move only when printable content precedes the table on the page, checked structurally,
      not by a 1 px offset; (c) never move a continuation fragment (`data-split-from`); (d) a
      heading before the table with `break-after: avoid` moves with it; plus the caption-only
      tables a caption of several pieces leaves in front, `try/catch` around the body, and
      registration only `if (window.Paged)` (the dependency also joins the web book).
- [x] Candidate E, CSS, from the review: `.chf-kable { break-inside: avoid }`, with a 120-row table
      starting low as a control (it may push every long table to a new page, or not move it at all).
- [x] Candidate C, pagedown's `hooks.js` patched the same way, in a scratch copy, to confirm the
      fix belongs there and matches B.
- [x] Fallback D, for the record: `break-inside: auto` on the unmarked first row (breaks in place).
- [x] Read page images for each candidate at 8 and 12 paragraphs. Re-run #13's cases on the
      winner: row 1 marked tall (breaks in place, keeps its caption), a table at a page top,
      row 5 tall, a footnote, and a caption of two pieces. The winner must not regress them.
      Also, from the review: a heading right before the table, a 120-row table starting low (moves
      whole, no duplicated rows), and an unmarked row 1 too tall even for a page top (guards hold:
      the print ends in normal time, nothing after the table is dropped, no blank page). Re-run on
      B **as shipped** (in `<head>` via `knit_meta`), not through `after_body`.
- [x] Record the verdict in `findings.md`, with each candidate's numbers.

## Phase 2: Test first, then the fix in chef

- [x] `render_chf_kable()` gains `before = 0`, a number of prose paragraphs ahead of the table.
      Existing calls are unchanged.
- [x] Render test "a table starting low on a page keeps its numbered caption": place the table
      with a fixed-height spacer, not prose (the prose windows are a paragraph wide and move with
      the fonts on CI), and check from `pdf_data` that the fixture reached the case (space left
      below the spacer holds caption + header but not row 1), else fail with "fixture did not reach
      the case". Assert "Table 1.1:" prints exactly once, on row 1's page; every id prints; no row is
      split; "again" prints. Show it fails on the scaffold tip before the fix (restore-the-bug).
- [x] Render test that B's guards hold: an unmarked row 1 too tall for a page top prints in normal
      time with nothing dropped and no blank page (restore-the-bug: remove the guard).
- [x] Test that in the paged HTML (`print = FALSE`) chef's script comes after pagedown's hooks.js.
- [x] Ship the winning rule or script. A script joins `chf_kable_dependency()` (`R/chf_kable.R:771`),
      so it rides the same `knit_meta_add()`, from `inst/css` or a narrow directory of its own (never
      the package root). Add a unit test that the dependency carries it and checks `window.Paged`.
- [x] Roxygen: the "Rows kept whole" bullet and the "A row too tall" paragraph
      (`R/chf_kable.R:13-15`, `:29-38`) say what a table whose first row misses its page now
      prints, and the residual: a table at a page top whose row 1 does not fit still loses its
      caption (an estimate miss, footnotes, a wrong `chef.height_paged`). The `cache = TRUE`
      paragraph (`:79-81`) names the script too. Run `devtools::document()`. CSS comments in
      `inst/css/chf_kable.css` too; #13's `:first-child { break-before: auto }` rule stays.
- [x] NEWS line under the development version.

## Phase 3: Upstream (fork + draft; nothing posted)

- [x] Homework, kept in soul's `research/upstream-projects.md` (its own commit in soul):
      pagedown's contributors, stated policy, AI use, current load and response pace. Read upstream
      `#321` and `#299`.
- [x] Fork rstudio/pagedown to NewGraphEnvironment. On a branch from upstream's default, fix
      `hideEmptyTables()` to move an empty fragment's table to the next page rather than hide
      it, porting the measured patch with guards (a) to (d) and removing the fragment. Test it
      beside chef's handler (chef's must then do nothing). No planning files, and no `#N` in its
      commits.
- [x] Fork issue labelled `upstream-draft`: about 200 words, with thanks, a reprex, the options
      as we see them, an offer of a pull request, and a sentence saying Claude Code helped.
- [x] Report the draft to the owner. Upstream items in chef's GitHub text stay backticked.

## Phase 4: Docs

- [x] `research/table-engine.md`: a dated revision under the tall-row section, with the probe,
      the candidates' numbers and the verdict, and the upstream fork named.
- [x] `research/README.md` row for the new probe, if the index lists probes.
- [x] CLAUDE.md's print sentence ("keeps rows whole … except one too tall") gains what a table
      whose first row misses its page does.

## Owed at the end (reported, done after merge)

- [x] Post the upstream issue to rstudio/pagedown once the owner approves the draft. (Filed 2026-11-18 as `rstudio/pagedown#350`.)
- [ ] Close #34 by hand after the merge into `scaffold` (closing keywords do nothing there).

## Validation

- [x] Tests pass (`devtools::test()`, with the print tests run locally where Chrome is)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] `lintr::lint_package()` adds no lint; `devtools::check()` 0/0/0
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification (review-34.md adds): caption exactly once, no blank page, nothing dropped (the
"again" cross-reference prints), print time normal; a caption of two pieces has its numbered piece
on row 1's page; a heading before the table is not left alone; a 120-row table starting low moves
whole with no duplicated rows; the web book is unaffected.

Verification: the new render test goes red on the scaffold tip and green with the fix. The probe
CSV shows a numbered caption at every prose count, on the same page as row 1, with no id missing
and no row split. #13's render tests (first row taller than a page, row 5 tall) stay green.

