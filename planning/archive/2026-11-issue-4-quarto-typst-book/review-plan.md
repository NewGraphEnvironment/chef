# Plan review — #4 (Plan agent, 2026-11-17)

I reviewed the plan for #4 against the issue and the harness code it names. I read files only and ran nothing.

One thing I checked: in this worktree, `research/table-engine/out/web/` does not exist. It is gitignored (`.gitignore:3`). `out/typst/` holds 103 PDFs, all from 1.8.25, and there is no `q_book.pdf`, because 1.8.25 refused the book. `results_quarto.csv` has 121 rows: 1 control, 118 grid rows and 2 `q_book` rows. The main checkout `research/table-engine/out/web` in the main checkout has 107 HTML files, 9 of them `q_*` from 1.8.25.

## Blockers

**B1. Plan line 30 ("`checks.csv` must come out byte-identical") will fail.**
- `check_outputs.R:198-201` builds `checks.csv` from the PDFs and from `out/web/*.html`. Here `out/web` holds only the `q_*.html` pages `run_quarto.R` writes, and `:199` filters those out.
- So the 44 `"web/…"` rows in `checks.csv` (#1's DT, flextable and other pages) will disappear. The diff will look like a regression.
- **Change:** before running `check_outputs.R`, copy #1's non-`q_` HTML from the main checkout's `out/web` into this worktree. Or say that `checks.csv` is restored with `git checkout` and is not evidence. Add this to Phase 2.

**B2. The 1.8.25 control row survives, so the results file mixes versions.**
- `run_quarto.R:141` keys control rows by `run_utc` ("control rows are all kept", `:130-132`). The rerun adds a 1.10.19 control row next to the 1.8.25 one (`2026-11-13T05:14:02Z`).
- Verification line 61 ("each results row carries `quarto = 1.10.19`") then fails, and "the control render succeeds" (line 62) is ambiguous.
- **Change:** at the start of `run_quarto.R`, drop rows whose `quarto != v_quarto`, or at least drop old control rows. The plan needs a step for this in Phase 1.

**B3. `run_book.R` cannot take a second book stem as it stands.**
- `run_book.R:243` drops only `stem == "q_book"`. If `q_book_lotq` is added, every later run of `run_book.R` duplicates its rows.
- `:214-216` and `:229` hard-code the `q_book` paths and stem. `render_book()` needs a stem argument and must pass `CHEF_LOT` through `env` (`:220`).
- **Change:** replace rows by stem and output, as `write_row` does (`run_quarto.R:141-142`). Render HTML once only: `CHEF_LOT` changes only a raw Typst block, so a `q_book_lotq.html` adds a duplicate web row to `checks_quarto.csv` and nothing else.

## Gaps

**G1. The book's margin is a step, not a decision (plan line 23).**
- `check_outputs.R:36` uses one fixed `margin_pt` (30 mm) for every PDF, and `:125` checks both sides against it.
- A book template often sets inside and outside margins that alternate between odd and even pages, and orange-book may ignore `margin:` in `_quarto.yml:13-15`.
- "Check the book's overflow against its own margins and note it" clashes with line 64 ("every number read from `checks_quarto.csv`"). A hand-checked number is not in the CSV.
- **Change:**
  - Read the page geometry from the 1.10.19 bundled orange-book template (`share/extensions/…/typst-template.typ`, its `set page(`).
  - Then give `check_pdf()` a per-file margin, per page if odd and even differ (for example from the `q_book` stem). Then the CSV number is the right one.
  - If margins are wider than 30 mm, words past the real margin are missed and the check passes silently. If narrower, every line counts and the number is inflated.

**G2. `overflow_words` counts every page of the PDF, not only the table (`:122-126`).**
- In the book, that includes the cover or title page, the Contents, chapter-opening pages and running headers or page numbers. Orange-book places page numbers in the outer margin (worth confirming).
- One margin number per page would turn the 1.8.25 "4 words past margin" into about 30 without any table word moving.
- **Change:** for the book, count overflow only on `table_pages`, or record it in a new `overflow_table` column.

**G3. The header check has almost no slack at 9 columns.**
- `header_tokens` (`:38`) comes from all 13 column names, 26 tokens, so `header_min` is 16 (`:39`). The 9-column header carries only 17 of them.
- Two header words hyphenated or broken in a narrow column make `header_pages` 0. That is what `q_kable_md_c9_brk_keep` shows (17 table pages, 0 with a header).
- The same hyphenation splits row words, so `split_rows` (`:117-119`) undercounts and passes silently. Orange-book probably sets `par(justify: true)` (to confirm), and Typst then hyphenates by default.
- **Change:** take the header tokens from the columns actually printed (`ncol`, which can be read from the stem `_c9`, or from `q_book`). Confirm whether the book hyphenates by looking at the kept `.typ`.

**G4. `in_lot` can fail silently, and cannot tell a Quarto list from the raw one (`:141`, `:151`).**
- The fixed, case-sensitive "List of Tables" misses a title set in capitals ("LIST OF TABLES") or worded differently ("Tables", "Index of Tables"). The fixed "PSCIS stream crossing" misses an entry that wraps between "stream" and "crossing".
- In `q_book` (raw outline plus whatever Quarto adds), any matching page gives TRUE.
- How to tell them apart:
  - Render both variants with `-M keep-typ:true` and copy the `.typ` out of the temp dir before `:211` deletes it.
  - Record how many `outline(` calls it has and their `target:`. The raw one is the only one with `target: figure.where(kind: "quarto-float-tbl")`.
  - Count the pages matching `(?i)list of tables` in each PDF. In `q_book_lotq`, any list is Quarto's or orange-book's own.
  - Orange-book's own list, if it prints one, may target `figure.where(kind: table)`. That would be a titled but empty list for Quarto floats, and the write-up should say so.
- **Change:** add these to Phase 1, and match `in_lot` case-insensitively on the text after `norm()`.

**G5. `caption_num` can be satisfied by the List of Tables (`:149`, `:55`).**
- It runs on the whole PDF text, so the entry "Table 1.1: PSCIS stream crossing…" passes it even if the caption itself is unnumbered or broken. In every raw-outline run, `caption_num` and `in_lot` are not independent checks.
- **Change:** leave out `lot_page` when testing `caption_num`. Look at the book's caption page by eye before Phase 4 writes "numbered caption", since orange-book may change the separator, and a FALSE should not be read as "unnumbered".

**G6. The hang probe has one configuration hard-coded (`probe_typst_hang.R:248-249`).**
- It always renders kable_html, 13 columns, 7 pt, full comments. On 1.10.19 the timeouts may fall on other stems (1.8.25 had 5: gt and kable_html with and without `_cwoff`, and `q_kable_md_f7_brk_keep_cwoff`).
- **Change:** take the stem's parameters as an argument, and probe a stem that actually timed out (plan line 35).

**G7. If kableExtra renders on 1.10.19, the grid only half-tests it.**
- `run_quarto.R:77` runs kableExtra at the base size only, because of the refusal described at `:24-27`.
- **Change:** plan line 24 should say that if 1.10.19 accepts it, `:77` is lifted and kableExtra runs the whole grid.

## Assumptions to verify, cheaply, before the 35-minute run

**A1. The figure kind is still `"quarto-float-tbl"`.**
- `table-engine.qmd:30-31` and `run_book.R:194-195` depend on that name, as do the raw outlines (`index.qmd:6`, `table-engine.qmd:33`).
- If 1.9 or 1.10 renamed it, nothing errors: figures stay unbreakable, the 9 pt and 7 pt sizes are not applied, and the raw outline lists nothing. The grid would reproduce the "stacked" result everywhere.
- **Check:** grep one kept `.typ` from 1.10.19. Add this to Phase 1.

**A2. `-M lot:true` on `quarto render --to typst` in a book project.**
- That is plausible: Quarto merges `-M` into each format's metadata, and project renders pass it to every input.
- But findings line 37 puts Typst `lot:` in 1.11 (`#14081`). So on 1.10.19, `q_book_lotq` will most likely show no list from Quarto.
- Plan line 22 ("answers whether the book lists tables itself") should say it answers this for 1.10.19 only. The kept `.typ` (G4) proves the flag arrived and was ignored, rather than never sent.

**A3. Orange-book honours `papersize: us-letter`, `fontsize: 10pt` and `margin:` (`_quarto.yml:9-15`).**
- If it does not, the book and grid PDFs differ in more than the template, and comparing them reports the template as a table-engine result.
- **Check:** read the extension's `typst-show.typ`.

**A4. Orange-book's styling of outline entries handles figure entries.**
- A show rule written for chapter headings could fail to render, or render oddly, with the raw outline in `q_book`.
- A Phase 1 smoke render of the book covers this. Make it explicit.

**A5. Words in the running header can count as a split row.**
- The split check (`:118`) counts words with `y > margin_pt` (85 pt) above the first id. A running header below 85 pt adds its words, such as the book title "Table engine test book" or "Results".
- "Table" appears 9 times in `table.csv` comments, so it can falsely match a previous row's tokens.
- **Check:** confirm the header's y on a book page, or set the region's top from the measured text block.

**A6. "Timeout" is not "hang".**
- The grid limit is 300 s (`run_quarto.R:89`) and the probe's is 120 s (`probe_typst_hang.R:260`). A newer Typst that is merely slower would read as a hang.
- **Change:** run one compile of the kept `.typ` with a long limit (for example 900 s) before writing "hangs".
- Rerun each timed-out stem alone (`only=`) at a quiet time. Plan line 28 checks contention only at the start, while the #16 and #26 worktrees are live and the run takes 35 minutes.

**A7. `QUARTO` should not be set in the environment.**
- Both scripts use `$QUARTO` before the RStudio path (`run_quarto.R:40`, `run_book.R:187`).
- Record `echo $QUARTO` and the version line printed at `run_quarto.R:54` at the start of Phase 2. Line 61 only catches a wrong version after the run.

**A8. The PDFs on disk carry no version.**
- `render()` deletes the old output first (`run_quarto.R:98`, `run_book.R:216`), so a finished run leaves no stale PDF. An interrupted or partial run (`only=`, path subset, crash) leaves 1.8.25 PDFs that `check_outputs.R` reads (`:206`) as current, because `checks_quarto.csv` has no version column.
- **Change:** add a Producer column to `checks_quarto.csv` from `pdftools::pdf_info(f)$keys` (it carries the Typst version). Alternatively, check that every `ok` Typst row has a PDF newer than the `date -u` start, and every non-`ok` row has none.

## Ordering

**O1.** Except the geometry and smoke-render checks, Phase 1's edits do not need 1.10.19 (the `CHEF_LOT` switch, the `run_book.R` fix in B3, the control-row fix in B2, the `check_outputs.R` fixes in G1–G5, the probe argument in G6). They can be done while Phase 0 waits on the machine, so the wait in plan line 18 need not block them.

**O2.** Put the `out/web` restore (B1) and the A1 kind check before line 29. Do the margin decision (G1) before `check_outputs.R` runs, not after the numbers exist.

**O3.** `CHEF_LOT` should default to `raw` when unset, so the `q_book` render is the same document as in 1.8.25. Turning the raw block in `index.qmd:3-7` into an R chunk with `results="asis"` is needed and safe.

## Acceptance (plan line 44, the verdict criterion)

**C1. Does a list chef supplies itself count?** On 1.10.19, Quarto's own list is unlikely (A2). Without an answer, the verdict depends on an unstated choice. Say whether a raw `#outline` counts as "a list of tables", or say that the verdict waits for 1.11.

**C2. Words past the margin have no threshold.** 1.8.25's best had 3 or 4 words, up to 32 pt past (`table-engine.md`, section line 78). Say what is tolerated, and measure it against the book's real margins (G1).

**C3. "The 9-column table" is a narrowing of the issue.** The issue asks about the test table from #1, which has 13 columns. Say in the verdict that 13 columns is excluded by the same page-width limit as pagedown, and cite the line, so the narrowing is not silent.

## Coverage of the issue

- All four Method items and the Done-when are covered:
  - `run_book.R` and the recorded version: Phase 2 and line 61.
  - The grid rerun and diff: lines 29-31.
  - The book's own list of tables: line 22, but see G4 and A2.
  - The 7 pt hang and minimal example: Phase 3, with G6 and A6.
  - Done-when: Phase 4.
- Line 31's "`git diff` and summarise" over about 120 changed rows, where every `render_s` and `run_utc` moves, invites retyping. Join the old and new files on stem and output (read the old with `git show HEAD:…`) and summarise that, in keeping with line 64.

### Critical Files for Implementation
- research/table-engine/check_outputs.R
- research/table-engine/run_book.R
- research/table-engine/run_quarto.R
- research/table-engine/book/index.qmd
- research/table-engine/probe_typst_hang.R
