# Task: Backlog move 14: the research harness's result files (#107)

**If we do it:** re-running the harness's PDF checker on any machine keeps the rows it could not re-check, and the low-caption probe's `again` column says whether the closing sentence printed. **If we never do:** a re-run on a machine without the gitignored inputs silently drops committed evidence, and `again` reads TRUE whenever the probe's prose prints, whatever printed after the table.

## Decided at the gate

No plan gate in the planning session: these are its mechanism decisions (2026-12-21), for the plan gate to read.

- `check_outputs.R` merges by the `file` column rather than refusing to write, as `write_row()` in `run_engines.R` keeps the rows a run did not write (#78 offers both; #107 leaves it to the plan).
- The file's row order is kept, a re-read row is replaced where it stands, and a row for a new file goes at the end. The committed order of `checks.csv` is history, not a sort: a fresh run orders 24 of the rows it shares with the file differently.
- A re-read row whose values changed is written and listed (file, column, old, new), so it is seen before anyone commits it.
- A write stops if the columns differ from the file's or a `file` value repeats; a run that read nothing for a file leaves that file alone.
- `again` matches the closing sentence's "After the table:", as `rows_split()` does. The column keeps its name and the committed results are not re-run.
- No `NEWS.md` bullet and `Bump: none`: `research/` is outside the package build.
- The comments on #107, #78 and #103 ask for nothing (the one comment is the claim).

## Phase 1: Batch 18, the research harness's result files

- [ ] Before building: source soul's `skills/_shared/soul_shared.sh`, set `T=$(soul_published_tree <soul checkout> --offline-falls-back-to-head)`, then `bash "$T/skills/_shared/members_check.sh" origin 107 107-backlog-move-14-the-research-harness-s-r --batch 18`. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop. (Review: `T` needs the source first.)

### #78: `research/table-engine/check_outputs.R`

- [ ] Add one merge-and-write function and use it for both `checks.csv` and `checks_quarto.csv`, as decided above. Every line it needs stays clear of `probe_typst_columns.R`'s cut: the first line starting `pdfs <- sort` still starts the file loop, and nothing above it reads outputs or writes. (Review:) take only `write_row()`'s keep-what-was-not-written idea, not its code, which re-sorts: with `k <- match(new$file, old$file)`, replace `old[k[!is.na(k)], ]` and append `new[is.na(k), ]`. Compare column by column as character, NA-aware (`is.na(a) != is.na(b) | (!is.na(a) & !is.na(b) & a != b)`), never `!=` alone or `identical()` on rows. `checks.csv` has no `is.null(res)` guard today: a run that read nothing for either file must leave it untouched and not error.
- [ ] Update the header comment and the radix comment: what a run keeps, replaces and adds, and that a row is removed only by hand (and, while its input is still on disk, the next run adds it back).
- [ ] The six kableExtra PDFs from #10, as the answer under `## Open decisions` says: `kableExtra_c10.pdf`, `kableExtra_cut300_c10.pdf`, `kableExtra_cut300_f10_c12.pdf`, `kableExtra_cut300_f11_c11.pdf`, `kableExtra_f10_c12.pdf`, `kableExtra_f11_c11.pdf`. On (a) no code names them; the merge appends them. On (b) filter them out on a line after `pdfs <- sort(...)`, leaving that line as it is, and say why in the header comment.
- [ ] Prove the behaviour in scratch copies, before the run in this worktree (review: a bad merge leaves a file the next run treats as true). Copy the edited folder, not `git archive HEAD`: `mkdir -p <new dir>/research && cp -R research/table-engine <new dir>/research/`, then `cd <new dir> && Rscript research/table-engine/check_outputs.R`.
  - [ ] Alter a value in a committed row whose PDF is present, and an NA cell too (`ids_missing` of `flextable_flat_rowavoid_fixed.pdf` set to 0): both are listed.
  - [ ] Move a committed PDF out of `out/` and one out of `out/typst/`: their rows stay where they were.
  - [ ] Add a column to `checks.csv`, and in another copy repeat a row: each stops with an error and the file's md5 is unchanged.
  - [ ] Move every `out/typst/*.pdf` away: `checks_quarto.csv` keeps its md5. In another copy move every `out/*.pdf` away: `checks.csv` keeps its md5 and nothing errors.
- [ ] Run it in this worktree, which has no `out/web/`: the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv` stay, `checks_quarto.csv` is byte-identical, no changed value is listed, and `git diff` on `checks.csv` shows only the six added lines (or nothing, on (b)). A listed change is reported in the PR and not committed. Before any rerun here, after `/code-check` fixes included: `git checkout -- research/table-engine/checks.csv research/table-engine/checks_quarto.csv`.
- [ ] Evaluate the lines above `pdfs <- sort`, as `probe_typst_columns.R` does: `check_pdf()` and `check_overprint()` run on a committed PDF and nothing is written.
- [ ] `/code-check`, commit.

### #103: `research/table-engine/probe_caption_low.R`

- [ ] Before the change, `mkdir -p <scratch dir>` (`keep=` must exist), and run `pgrep -fl -- '--headless'`: if anything is listed, wait, and do not kill it. Then `Rscript research/table-engine/probe_caption_low.R none before=3 cases=row1_tall_unmarked,row1 out=<scratch file> keep=<scratch dir>`. Expect `again` TRUE for both (review: the #105 sweep's review recorded TRUE, TRUE unfixed), and read the kept PDFs to see "After the table:" absent from `row1_tall_unmarked`'s and present in `row1`'s. If the sentence's presence differs from that, stop and report; do not change `before=` or the cases.
- [ ] Set `again` from "After the table:" in the pages' text, white space collapsed.
- [ ] Update the header comment: what `again` says now, and that the committed results' `again` matched any "again", the prose's "against" included.
- [ ] After the same `pgrep` check, the same run to another scratch file: `again` FALSE for `row1_tall_unmarked`, TRUE for `row1`, both with status `ok`.
- [ ] `/code-check`, commit.

## Validation

- [ ] Tests pass (no package code changes; the runs above are the checks)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

## Open decisions

1. **Should the PDF check table gain rows for six older test PDFs (table-width runs, committed but never checked)?** A scratch run shows all six with numbered captions and nothing past the margins; two are missing one and two row ids.
   - (a) Recommended: add them. The committed table then covers every committed engine PDF; six rows are added to `checks.csv` and no existing row changes. Deleting them later does not last while the PDFs stay committed: the next run adds them again unless the checker is then told to skip them.
   - (b) leave them out. The table stays as it is, and the checker skips those six PDFs by name so no later run adds them.
   If not answered: the build adds them, as (a).
