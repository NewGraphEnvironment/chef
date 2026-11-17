# Task: chf_kable(): pandoc reads each cell as Markdown, so a cell of '-' prints as a bullet (#26)

`chf_kable()` writes its table as raw HTML into the knit, and pandoc parses Markdown inside HTML
blocks (`markdown_in_html_blocks`). So pandoc reads every cell's text as Markdown: a cell that is
`-`, `+` or `*` prints as an empty bulleted list; `1. Culvert replaced` prints as a numbered list
and loses its `1.`; `2019. Next` becomes a list starting at 2019; inline formatting and `smart`
also apply.

Branch `26-chf-kable-pandoc-reads-each-cell-as-mark` off `origin/scaffold` (9fd9b82). PR into `scaffold`.

## Decided at the gate

- Escape leading list markers (issue Decisions, owner 2026-11-16).
- **Also escape a leading `| `** (owner, 2026-11-17, at this gate). Probe: `| a` in a cell
  becomes a pandoc line block *and* pandoc drops the cell's `</td>`, so the row's later cells
  land inside it. The issue body's Decisions gains this line.
- Mechanism (mine): wrap the cell's text in a bare `<span>` (`<span>1. Culvert replaced</span>`).
  *Revised in Phase 1:* the plan first wrapped the mark alone, but `<span>*</span> * *` makes
  pandoc write `<span><em></span>`; a whole-text span does not (findings.md).
  Probed: pandoc 3.9.0.2 reads it as plain text, not a list; it survives a later
  `kableExtra::row_spec()` (kableExtra round-trips the HTML through xml2, which would decode an
  entity like `&#46;` back into a live marker); and it shows nothing extra where no pandoc runs
  (Shiny, the console viewer), where a backslash escape would print. Applied right after
  `kable()` writes the HTML, before `kable_styling()`, to `th` and `td` cells only (caption and
  footnote untouched).

## Exploration that shaped this

- `R/chf_kable.R`: `chf_pandoc_lists()` (l. 294–316) holds the marker regex the escape reuses;
  `chf_kable_width()` calls it and adds `40 * depth` (l. 263–271); `chf_unbreakable()` joins
  pandoc's abbreviations.
- Probes (pandoc 3.9.0.2, stdin): lists from `-`, `+`, `* * *`, `1.`, `1)`, `2019.`, `a)`,
  `(1)`, `iv.`, `a.`, `c. one`, `B.  x`; *not* lists: `# of fish`, `***`, `1.5 m`, `-5`,
  `B. ` alone, `-<b>x</b>`, and `p. 12` (abbreviation join wins). `c.`, `d.`, `f.`, `n.`, `p.`
  are both letter markers and pandoc abbreviations, so the exact rule for those is measured in
  Phase 1, not assumed.
- Tests touching the model: `tests/testthat/test-chf_kable.R:361–376`. Research text:
  `research/table-engine.md:349–354`. Roxygen: `R/chf_kable.R:35–40`.

## Phase 1: Measure which leading markers pandoc turns into structure

- [x] `research/table-engine/probe_markdown_cells.R`: each candidate cell (the issue's markers,
      roman and letter markers, `| `, the five abbreviation letters with a word and a digit
      after, and non-markers `B. x`, `-5`, `1.5`, `x - y`, `# x`) knit through (`-<b>x</b>` is in the tests)
      `pagedown::html_paged` as `run_engines.R` does, raw and span-escaped; records whether
      the cell came out as a list, a line block or text, and whether its text reads as written.
      Writes `results_markdown_cells.csv`.
- [x] Settle the escape pattern from the CSV (what to do with `p. 12`-type cells; whether a
      `[A-Z].` needs two spaces at a cell's end), written into `findings.md`.

## Phase 2: Failing tests

- [x] Unit: the escape wraps each marker the probe found and nothing in the non-marker set;
      header cells too; the whole text wrapped (`- - -` → `<span>- - -</span>`).
- [x] Unit: the span survives `kableExtra::row_spec()` / `column_spec()` after `chf_kable()`.
- [x] Render (paged and web, `render_chf_kable()`): cells `-`, `1. Culvert replaced`,
      `2019. Next`, `| a` print as written, with no `ul`/`ol`/line-block in the table body and
      every row keeping its cells; the `--` NA placeholder still an en dash; `*text*` still `em`.
- [x] Width: `- Electrofishing` measures as its text (no +40); replace the 40 px test.

## Phase 3: Implement

- [x] `chf_pandoc_escape()` (internal, in `R/chf_kable.R`), called on `kable()`'s HTML in
      `chf_kable()` before `kable_styling()`.
- [x] Remove `chf_pandoc_lists()` and the 40 px term from `chf_kable_width()`. The
      abbreviation join needs no change: a whole-text span keeps it (Phase 1).
- [x] Re-run `probe_table_width.R`; estimates for the test tables unchanged or explained.
      *Explained, not re-run:* no cell of `table.csv` was a list under the old model or is
      wrapped now (0 of 1,573), so the estimates cannot move (findings.md).

## Phase 4: Documentation

- [x] Roxygen: rewrite the Markdown paragraph (cells starting with a list marker or `| ` print
      as written; inline Markdown and `smart` still apply; code span still a limit);
      `devtools::document()`.
- [x] NEWS bullet; revise `research/table-engine.md` (the list paragraph, link the new probe)
      and its README index row.
- [x] Edit #26's body: add the `| ` decision.

## Plan review fixes (review-plan.md)

- [x] Escape after `kable_styling()`, so a pipe or markdown kable is escaped once it is HTML
- [x] Escape `#.`, `(@)`, `@.`, `[1]:` and `[^1]:` too; leave a cell that holds a table alone
- [x] Tests: the pipe test no longer pins the defect; new markers, nested table, footnote;
      render table gains `#. one`, `[1]: Smith 2019`, `[^1]: note`
- [x] Limits documented: `add_header_above()`, `column_spec(link = )`, a caption outside bookdown

## Validation

- [ ] Tests pass (`devtools::test()`, render tests included)
- [ ] `lintr::lint_package()` adds no lint (per-file compare against scaffold)
- [ ] `devtools::check()` clean
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the render tests prove the printed cells end to end through pandoc and pagedown;
the probe CSV is the evidence for the pattern; restoring `chf_pandoc_escape()` to a no-op must
turn the render and unit tests red.

## Owed at the end (reported, done after merge)

None.
