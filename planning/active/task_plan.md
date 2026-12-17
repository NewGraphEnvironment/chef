# Task: Backlog move 11: a row-split check that sees any moved line (#94)

**If we do it:** the print tests and the paged figures' build count every row that splits across pages, so the Get started article's promise that the build stops on a split holds for any table. **If we never do:** a split that moves only words the next row shares, or only header words, passes every check, and a figure could print with a row cut in two.

One batch, 14 of `planning/backlog.md`, with one member: #89.

## Decided at the gate

No one approved this plan in the planning pane: it is parked for the coordinator's plan gate. The
choices below are mechanism, decided by the planning session on 2026-12-17 from measurements in
`findings.md`.

1. **#89's direction is not built, because its premise is false.** It says to count a split when
   any word above a table page's first id is not a header word. `chf_kable()` centres its cells, so
   a whole first row prints its own upper lines above its id: on the unsplit prints that band holds
   such words on 13 of 13 continuation pages of the PSCIS table and on 10 of 10 of the example
   table's. The rule would report a split on every page.
2. **The rule built instead balances characters.** From each page boundary to the table's end, the
   printed characters must equal one header per page plus the rows whose ids come after the
   boundary. Any difference is a split. It reads no positions inside the band and does not depend
   on what rows share. Measured: 0 characters off at all 24 boundaries of the three unsplit prints;
   23 of 23 planted one-line splits seen, where the current rule sees 17, and 23 of 23 for a lone
   header word and for a lone digit, where the current rule sees none.
3. **The first table page is balanced as well**, by finding a height on it below which the text is
   exactly the header and its rows. Without it, a row on the first page that lost its last line
   with nothing printing on the next page would pass.
4. **`cols_text` leaves `rows_split()`'s signature**: the rule reads every column. `id` stays, and
   the call `rows_split(pdf, tab)` in `research/table-engine/probe_caption_low.R` still runs. The
   probe does need an edit (review finding 2): two of its cases hit the new stops, outside its
   `tryCatch()`, and one stop would lose a whole run.
5. **The result is the number of page boundaries that do not balance, plus 1 if the first table
   page does not**, 0 only when every row prints whole. It is not a count of split rows: text a
   split row loses is missing at every earlier boundary too. Every caller compares it with 0, except the probe, which records it.

## Open decisions

1. Does the example table keep its current 120 sites, or is it picked again? The build left out one site whose split the old check could not see; the new check needs no such rule.
   a. Keep the current table, and move the rule into `data-raw/testdata_fiss.R` as the record of how it was picked. Nothing a user sees changes. (recommended)
   b. Drop the rule and pick again from today's catalogue. This changes the bundled table, its retrieval date, the two paged figures and the README figure.

## Phase 1: Batch 14, the check (#89)

This phase does not wait on open decision 1; in Phase 2 only the example table's and the figures' items do.

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" origin 94 94-backlog-move-11-a-row-split-check-that-s --batch 14` (`$T` is the helper tree `soul_published_tree` gives). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Edit #89's body: replace "A direction" with the measured finding (centred cells put the first row's own words in the band) and the character balance.
- [ ] Tests first, in `tests/testthat/test-chf_kable.R`. Print the PSCIS table once, then replace `pdftools::pdf_data()` with its doctored words (`local_mocked_bindings(.package = "pdftools")`). The undoctored print reads 0; each case below reads above 0, at every page boundary in a loop, since Linux breaks pages elsewhere than macOS:
  - the page's last printed line moved to just above the next page's first id;
  - a header word ("width") added just above the next page's first id;
  - a lone digit added there;
  - a line removed from the foot of page q - 1 and added above the first id of page q + 1, with page q untouched: the text of two splits that cancel on page q, which a page-by-page count would miss (for each page q with a table page on both sides);
  - the first table page's last line removed, printed nowhere. This one needs decision 3's first-page balance, which the prototype does not hold.
- [ ] Run those tests against the current rule before rewriting it, and record in `progress.md` which boundaries it misses (17 of 23 moved lines seen, no added word or digit, on macOS). Do not assert the old rule's misses.
- [ ] A table that fits one page, from doctored words with the heading, caption and "After the table:" on the same page: reads 0, and above 0 with a line removed. The prototype errors here (its loop counts backwards).
- [ ] Two `expect_error()` cases on doctored words: no id in the id column, and no "After the table:".
- [ ] One real split: the PSCIS table printed with `.chf-kable tr { break-inside: auto !important; }` (`js = TRUE`) reads above 0. This is the positive control that does not depend on the doctored words.
- [ ] Rewrite `rows_split(pdf, tab, id)` in `tests/testthat/helper-render.R` from the prototype in `findings.md`, with these differences:
  - Expected text is the cells of `knitr::kable(tab, format = "html")` with no `row.names`, the call `chf_kable()` makes; a subset of a table prints a row-name column, and `row.names = FALSE` would flag it whole.
  - Both sides go through one small function, in this order: `stringi::stri_trans_nfkc()`; curly quotes to straight ones, an en dash to `--`, an em dash to `---`; then white space removed. NFKC first, because pandoc writes a no-break space after "e.g." and Perl's `\s` does not match it. NFKC also opens a font's ligatures (Linux fonts, on CI) and turns an ellipsis into `...`.
  - Only words between the top and bottom margins count, so the page number is out.
  - Loop over the boundaries only when the table's last page is after its first. On any page holding "After the table:", the first page included, cut the words there.
  - The first page balances when some height on it has below it exactly the header and its rows.
  - Return a plain integer (the tests use `expect_identical(..., 0L)`). Where something does not balance, `message()` the page pair and the characters that differ, so a failure on CI can be read.
- [ ] Stop with a message, never return 0, when no id at all prints in the id column or "After the table:" is absent. **A single missing id is counted, not stopped on:** a split row can lose its id (two do in the example table's print with rows allowed to break), and its text stays in the expected side, so the balance is off.
- [ ] A test of the folding function that needs no browser: quotes, `--`, `---`, `...`, "e.g." with a no-break space, and a ligature. Neither test table holds any of these but the abbreviations, so no print test reaches them.
- [ ] Rewrite the comment above `rows_split()`: what it counts, what the number means (decision 5), and what it would read as a difference though no row split: text between the table's last row and "After the table:" (a footnote, `after =`), Markdown emphasis in a cell, and `digits`, `col.names` or `escape` passed through `kable_args`.
- [ ] Both existing `rows_split()` expectations still read 0 (the 120-row print and the low table).
- [ ] `data-raw/vignette_paged.R`, in the same commit as the signature: drop `cols_text` from the call, drop `cols_text_fiss` from the `stopifnot()` and its comment (keep `id_fiss`), and word the stop message for what the number now means.
- [ ] `research/table-engine/probe_caption_low.R`: `rows_split = tryCatch(rows_split(pdf, tab), error = function(e) NA_integer_)`, and a comment by "rows split" saying the committed results used the old rule and that the footnote case reads above 0 under this one.

## Phase 2: Batch 14, the builds that read it

- [ ] Before building: the same member re-check as Phase 1's first line, with the same stop.
- [ ] Open decision 1, as answered. On a:
  - move `rows_split_blind()`, `rows_tokens()`, `split_tokens()` and `cols_text_fiss` from the helper into `data-raw/testdata_fiss.R`, with `cols_text_fiss` as the default column set; drop its `source()` of the helper and the comment above it; remove `cols_text_pscis` if nothing reads it;
  - reword the comments on `shown_names()` and above `pick()`: the filter records how the committed table was picked, and the check no longer needs it;
  - **do not run the script**: it reads the live catalogue and overwrites the committed CSV. Check that it parses, that the moved `rows_split_blind()` returns nothing on the committed CSV, and that `git diff` shows the CSV unchanged.

  On b: delete them, run the script, and update `inst/testdata/README.md`, the figures and any prose or test that states the table's values.
- [ ] No `#89` left as an open limit: `git grep -n "#89" -- R tests data-raw vignettes research` is read line by line.
- [ ] Commit everything first, the planning files included (the script refuses any tracked change), then run `Rscript data-raw/vignette_paged.R`. On a, the PNGs come out byte-identical (compare with `cmp`) and the provenance file is restored, since the figures did not change; if a PNG differs, find out why before committing it.

## Owed at the end (reported, done after merge)

- [ ] Tick move 11 and batch 14 in `planning/backlog.md` at the merge.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] CI's Linux run reads 0 on the unsplit prints: its fonts differ from macOS's, and this rule compares every character. The new print tests are not among the run's skips
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the doctored-words tests fail on the current `rows_split()` and pass on the new one; the real split print reads above 0 and the unsplit ones 0, locally and on CI; the figures' script runs to its end on the example table; lintr adds nothing to the touched files.
