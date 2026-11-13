# Task: Test Quarto with Typst as the print path for a long, wide table (#3)

Does Quarto rendering to Typst print the test table from #1 (120 public PSCIS assessments, 13
columns, comments up to 1,495 characters) with every row, whole rows, the header on every page, a
numbered caption and a working cross-reference, inside the text block, without hanging?

#1 measured pagedown (paged.js printed through Chrome). There, a table too wide for the text block
hung `chrome_print()` past 120 s, a scroll box clipped the table to 10 rows, and a row split across
pages lost cells. Typst lays tables out itself, with no browser in the print path. If it passes,
chef's print renderer can target Typst, and that class of hang goes away rather than being guarded
against.

**Done when:** `research/table-engine.md` has a Typst section with its results table, and says
which print renderer chef builds first.

## Decided at the gate

- **Branch base: stack on PR #2** (owner, 2026-11-12). The branch starts from
  `origin/1-pick-the-table-engine-render-one-long-ta`, which holds the harness and the table, not
  from `origin/main` (an initial commit only). #3's PR targets that branch, and is retargeted to
  `scaffold` once PR #2 merges.
- **Quarto by absolute path.** The `quarto` on PATH is 1.4.553 (`/Applications/quarto`). The
  harness runs RStudio's bundled copy, Quarto 1.8.25 with Typst 0.13.0 and Pandoc 3.6.3, through a
  `QUARTO` env var that defaults to that path. It writes all three versions next to the results.
- **No R `quarto` package** (not installed). Renders go through the CLI with `processx` (a
  dependency of callr), each with a hard timeout.
- CI on PR #2 fails `R CMD check` (empty `tests/testthat`, no examples). PR #2's test plan records
  this, and it is out of scope here.

## Phase 1: Harness for Quarto and Typst
- [x] `research/table-engine/table-engine.qmd`: the same page as #1 (`papersize: us-letter`, 30 mm
      margins, `fontsize: 10pt`). It keeps the same prose, so `xref_ok` and the `After` boundary
      still match. It has an `@tbl-engine` cross-reference before and after the table, a list of
      tables, and params for path (`kableExtra`, `kable_md`, `gt`), truncate, ncol and font.
- [x] `research/table-engine/run_quarto.R`: renders each configuration to `typst` and to `html` in
      its own process, with a timeout, timed. Starts with a control render of a trivial `.qmd` to
      Typst. Writes PDFs to `out/typst/`, HTML to `out/web/` (gitignored), and rows to
      `results_quarto.csv`, with the Quarto, Typst and Pandoc versions on each row.
- [x] Smoke-run one configuration end to end before the full grid.

## Phase 2: Checks extended to the Typst PDF
- [x] Extend `check_outputs.R` to read `out/typst/*.pdf` and the Quarto HTML through the same
      `check_pdf()` and `check_web()`. Adjust only what Typst output needs: the caption and
      cross-reference text, and the LoT heading if Quarto names it differently. Every adjustment is
      stated in a comment. `checks.csv` gains rows, and #1's rows are unchanged.
- [x] Run it over #1's PDFs again and confirm their rows are byte-identical. This shows the
      extension did not move the earlier results.

## Decision rule (written before the grid's results were read; plan review item 21)

Typst is built first if at least one path, at the base size (13 columns, 9 pt, full comments),
renders with no timeout and reads `ids_missing` = 0, `ids_stacked` = 0, `words_overlap` = 0,
`overflow_words` = 0, `header_pages == table_pages`, `split_rows` = 0 (or every split checked
against page images as cells continuing in place, none lost), and `caption_num`, `xref_ok` and
`in_lot` all TRUE. The write-up names every default chef would have to override to get there
(breakable figure, the outline as LoT, column widths, the HTML path). Otherwise kableExtra on
pagedown stays first.

## Phase 3: The grid
- [x] The grid in `run_quarto.R`: paths `kable_md`, `kable_html`, `gt` (kableExtra recorded once:
      Quarto refuses it in Typst) × full and cut-300 comments × {13 col 9 pt, 9 col 9 pt, 13 col
      7 pt} × {unbreakable, breakable, breakable + rowkeep} × {default widths, `tbl-colwidths:
      false`}, to Typst; HTML per path and truncation at the base size. (Plan review 19 suggested a
      smaller grid; the full grid costs about 4 s a render, so it runs whole.)
- [x] Check each PDF against page images where a check is borderline: a lost row, a split, or the
      header. Include the `_c9` runs' `header_pages` (hyphenated header words can drop below
      `header_min`, review 8), any Typst run with `ids_wrapped` TRUE (the 80 pt slack and
      `id_pieces` threshold were tuned on paged.js, review 9), and the type size each path actually
      printed (gt's size comes only from the figure rule, review 17).
- [x] Add `?@tbl` to `xref_ok`'s negative guards (an unresolved Quarto reference, review 16);
      re-diff `checks.csv`.
- [x] Decide which Typst PDFs to commit (#1 committed all of its PDFs) from their total size, and
      keep the kept runs' `.typ` for the `columns:` and `table.header` evidence (review 14, 24).

## Phase 4: The book case
- [x] A Quarto book (in a temp dir, from a committed source under `research/table-engine/book/`)
      that builds HTML and Typst from one source, with numbered tables and a list of tables.
      Record `caption_num`, `xref_ok` and `in_lot` for both outputs. First confirm that
      `quarto render --to typst` works on a book project in 1.8.25 at all, and record whether the
      book numbers tables "Table 1.1" or "Table 1" (review 12). The book carries the outline LoT too.

## Phase 5: Write-up
- [x] `research/table-engine.md`: add a Typst section with the results table, the versions, and the
      verdict on which print renderer chef builds first. Revise "The answer" and update the header
      line (Verified, Issues `#1, #3`, Produced by).
- [x] `research/README.md`: update the row so it covers Typst.
- [x] (n/a: Typst did not win, so CLAUDE.md and dev/dev.R keep kableExtra) If Typst wins, update the engine paragraph in `CLAUDE.md` (above the marker) and the engine
      line in `dev/dev.R`.
- [x] Edit issue #3's body: tick the Method boxes and link the section.

## Validation

- [x] Every configuration has a row in `results_quarto.csv`, including timeouts and errors
- [x] `checks.csv` rows for #1's PDFs are unchanged (diffed)
- [x] Tests pass (none yet: no package code on this branch)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] `R CMD build` still ships no `research/` (`.Rbuildignore` already lists `^research$`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the claims in the Typst section come from `checks.csv` and `results_quarto.csv`
rows, each spot-checked against page images. Every quantifier in the verdict ("every row", "all
configurations") is walked against the rows before it is written.
