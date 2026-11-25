# Task: Retest Quarto with Typst for the long table on Quarto 1.9 or later, as a book (#4)

Does a Quarto book (1.9 or later) render to Typst with the test table from #1 printed cleanly, and does Typst still hang with rows kept whole at 7 pt?

## Decided at the gate (owner, 2026-11-17)

- **juice (decided mid-run, 2026-11-18):** RStudio's bundled Quarto cannot run its CSS-inlining step (juice); when juice is made to run it drops a large HTML table. The grid runs as our machines do (juice failing), with juice-on spot runs of `kable_html` and gt to measure the drop. The three defects (lockfile, 64 KiB cut, orange-book author) get `upstream-draft` issues in our forks (NewGraphEnvironment/quarto-cli#1 and #2, NewGraphEnvironment/orange-book#1), and #36 points to them for later. Done 2026-11-18; nothing sent.

- **Quarto 1.10.19, through RStudio 2026.11.0-203**, installed on each machine by our machine-setup scripts, which keep one Quarto per machine (RStudio's bundled copy, versioned by their RStudio pin). The pin change is its own issue in the machine-setup repo, planned in a separate session.
- **Version:** 1.10.19 only. 1.11's `lot:` for Typst is recorded as the next thing to check, not tested.
- **Outputs overwrite in place.** Git keeps the 1.8.25 results. `git diff checks_quarto.csv` is the comparison. No guard: each row already records its Quarto, Typst and Pandoc versions.

## Phase 0: Quarto 1.10.19 on the machine (machine setup, outside this branch)

- [x] File the machine-setup issue: raise the RStudio pin to `2026.11.0-203` (bundles Quarto 1.10.19) and upgrade RStudio on each machine, one at a time. The R pin is already met, so only RStudio moves.
- [x] Start a separate session to plan that issue, and report its link. The machine change stays the owner's.
- [x] Wait for this machine's bundled Quarto (`/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto --version`) to read 1.10.19. This uses a background `until` waiter with a cap, re-read in the foreground before going on. If it caps, report and stop with the branch pushed. (Read 1.10.19 at 2026-11-17 23:48 UTC, re-read in the foreground.)

## Phase 1: Harness ready for 1.10.19

Revised after the plan review (`review-plan.md`); each item names the finding it takes in.

- [x] Book list-of-tables variant (B3, O3). `book/index.qmd`'s raw `#outline` is switchable (`CHEF_LOT=raw|quarto`, default raw), and `run_book.R` renders `q_book` (raw outline, as in 1.8.25) and `q_book_lotq` (no raw outline, `-M lot:true`), HTML once, replacing every earlier book row.
- [x] kableExtra refusal re-checked at source: `execute.R` is identical in 1.8.25 and 1.10.19; comments that named 1.8 updated.
- [x] Keep the book's Typst source (`-M keep-typ:true`) and copy it to `out/typst/q_book*.typ` (G4, A2, A1): it shows whether `lot: true` reached orange-book's `list-of-table-title`, what each outline targets, and the figure kind.
- [x] `run_quarto.R`: a control row from another Quarto version is dropped when this run's control is written, so the file holds one version (B2).
- [x] `check_outputs.R` (G2-G5):
  - `header_tokens` from the columns the stem prints (`_c9`, the book's 9), not all 13;
  - a new `overflow_table_words` column, counted on table pages only, beside the all-pages count;
  - `in_lot` matched case-insensitively on the normalised text;
  - `caption_num` unchanged: G5 disproved, since Typst's list prints its entry as "Table 1 PSCIS ..." with no colon, so the colon form matches the caption alone.
- [x] Re-baseline 1.8.25 under the changed checks, before anything is overwritten: copy the main checkout's gitignored `out/web/*.html` into this worktree (B1), run `check_outputs.R` on the 1.8.25 PDFs, confirm `checks.csv` is byte-identical, and commit `checks_quarto.csv`. The later diff then shows only what the Quarto version moved.

Measured from orange-book at v1.10.19 (findings, "orange-book's page"): A4 paper, 3 cm side margins and 10 pt, whatever `_quarto.yml` says, because Quarto's show template passes none of them to `book()`. So the side margins equal `margin_pt`; the text block is about 17 pt narrower than the grid's letter page. Its own list of tables targets `figure.where(kind: table)`, not `quarto-float-tbl`.

## Phase 2: Grid and book on 1.10.19

- [x] Before the run (A1, A7): `echo $QUARTO` is empty, the version line printed is 1.10.19, and a smoke render of `q_book` shows the figure kind is still `quarto-float-tbl` in its kept `.typ` (A4).
- [x] Confirm nothing else on the machine is printing through Chrome or Quarto (`ps`), note `date -u` as the start, and re-check before each re-run.
- [x] `Rscript research/table-engine/run_quarto.R`: the grid plus the control, in place, about 35 min. If 1.10.19 accepts kableExtra for Typst, lift `run_quarto.R`'s base-size-only line and run its whole grid (G7).
- [x] Then `run_book.R`, then `check_outputs.R`. `checks.csv` gains no change to an existing row (it is stale by #10's six PDFs, findings), and is restored. Every `ok` Typst row's PDF is newer than the start, and every other row has none (A8).
- [x] Compare old and new by script, not by eye (review, Coverage): join `checks_quarto.csv` and `results_quarto.csv` on stem and output against the re-baseline commit's copies, write the table of what moved to `findings.md`, and commit the outputs.
- [x] juice-on spot runs (`CHEF_JUICE=on`, `only=`): `q_kable_html`, `q_kable_html_cut300`, `q_gt`, `q_gt_cut300`, `q_kable_html_c9_brk_keep`, `q_gt_c9_brk_keep`.
- [x] Look at the book's table and List of Tables pages as images before the write-up (G5, A5): the caption's form, a running header or page number counted as a split row or overflow, hyphenated header words.

## Phase 3: The 7 pt rows-kept-whole hang

- [x] Re-run each timed-out stem alone (`only=`) at a quiet time (A6). None timed out.
- [x] (Not needed: none timed out; `probe_typst_hang.R` compiled the old hung configuration in 0.5 s.) For a stem that still times out, give `probe_typst_hang.R` that stem's parameters (G6), and compile its kept `.typ` once with a 900 s limit before calling it a hang rather than slow (A6).
- [x] (Not needed.) If it is Typst, add `probe_typst_hang_min.R`. It reduces the hang to a standalone `.typ` with a synthetic table and no Quarto template, then halves rows, columns and cell length while it still hangs under `table.cell(breakable: false)` and compiles without it. Search `typst/typst` issues with the reduced example's terms. If there is no report, draft an upstream issue in the final report. Nothing is posted.
- [x] If none hang, record that, with the Typst version.

## Phase 4: Write-up

- [x] Revise `research/table-engine.md` "Quarto with Typst" in place:
  - the 1.10.19 table and the book result: renders, caption number, cross-references, list of tables, rows missing, stacked or split, words past the margin;
  - the hang;
  - the verdict on Typst as chef's second print renderer.
  - Update the header (Verified, Issues, Produced by, versions), and note 1.11's `lot:` as the next check.
- [x] The verdict's criterion, stated in the section (C1-C3): the book prints the 9-column table with 0 rows lost, stacked or split, a numbered caption, resolved cross-references, and a list of tables (saying whether it is the book format's own or one chef supplies, the raw outline), and does not hang at the size chef would use. Words past the margin: only unbreakable tokens, each named with how far past. 13 columns is out for the same page-width reason as on pagedown, cited from the section rather than retested as a goal. The book is on A4, and that is stated.
- [x] Add #4's answer to #12's body, under Order. (Done; `CLAUDE.md`'s engine paragraph names no Typst renderer, so it is unchanged; memory updated.) Change `CLAUDE.md`'s engine paragraph only if the verdict changes it. Update the Quarto-versions memory.

## Owed at the end (reported, done after merge)

- [ ] The second machine gets RStudio 2026.11.0 through the machine-setup issue, so both match.

## Validation

- [x] Tests pass. The package code is untouched; R CMD check runs on the PR. (No diff under `R/`, `tests/`, `DESCRIPTION`, `NAMESPACE` or `man/` against `origin/scaffold`.)
- [x] `/code-check branch` clean (four rounds, ended by round 4's enumeration of 77 claims; `review-round1.md` to `review-round4.md`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification:

- Each results row carries `quarto = 1.10.19` and its Typst and Pandoc versions.
- The control render succeeds.
- `checks.csv` has no diff.
- Every number in the revised section is read from `checks_quarto.csv` and `results_quarto.csv`, or from the probe output, never retyped from memory.
- The book's `in_lot` is checked from the PDF text for both variants.

