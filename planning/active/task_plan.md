# Task: Retest Quarto with Typst for the long table on Quarto 1.9 or later, as a book (#4)

Does a Quarto book (1.9 or later) render to Typst with the test table from #1 printed cleanly, and does Typst still hang with rows kept whole at 7 pt?

## Decided at the gate (owner, 2026-11-17)

- **Quarto 1.10.19, through RStudio 2026.11.0-203**, installed on each machine by our machine-setup scripts, which keep one Quarto per machine (RStudio's bundled copy, versioned by their RStudio pin). The pin change is its own issue in the machine-setup repo, planned in a separate session.
- **Version:** 1.10.19 only. 1.11's `lot:` for Typst is recorded as the next thing to check, not tested.
- **Outputs overwrite in place.** Git keeps the 1.8.25 results. `git diff checks_quarto.csv` is the comparison. No guard: each row already records its Quarto, Typst and Pandoc versions.

## Phase 0: Quarto 1.10.19 on the machine (machine setup, outside this branch)

- [x] File the machine-setup issue: raise the RStudio pin to `2026.11.0-203` (bundles Quarto 1.10.19) and upgrade RStudio on each machine, one at a time. The R pin is already met, so only RStudio moves.
- [x] Start a separate session to plan that issue, and report its link. The machine change stays the owner's.
- [ ] Wait for this machine's bundled Quarto (`/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto --version`) to read 1.10.19. This uses a background `until` waiter with a cap, re-read in the foreground before going on. If it caps, report and stop with the branch pushed.

## Phase 1: Harness ready for 1.10.19

- [ ] Book list-of-tables variant. In `book/index.qmd`, make the raw `#outline` switchable by an env var (`CHEF_LOT=raw|quarto`). `run_book.R` renders `q_book` (the raw outline, as in 1.8.25) and `q_book_lotq` (no raw outline, `-M lot:true`). This answers whether the book lists tables itself.
- [ ] Check the book PDF's page size and text block against the 30 mm letter page `check_outputs.R` assumes (`margin_pt`): orange-book may set its own geometry. If it differs, check the book's overflow against its own margins and note it.
- [ ] Re-check the kableExtra refusal note (`is_html_prefered()`, `share/rmd/execute.R`) in 1.10.19's source, and update the comments in `run_quarto.R` and `index.qmd` that name 1.8.

## Phase 2: Grid and book on 1.10.19

- [ ] Before timing, confirm nothing else on the machine is printing through Chrome or Quarto (`ps`; #13's probes, a full `devtools::test()`). Note the start time with `date -u`.
- [ ] `Rscript research/table-engine/run_quarto.R`: the 110-run grid plus the control, in place, about 35 min.
- [ ] Then `run_book.R`, then `check_outputs.R`. `checks.csv` must come out byte-identical, since #1's PDFs are untouched.
- [ ] `git diff` `results_quarto.csv` and `checks_quarto.csv` against the 1.8.25 run, and summarise what moved in `findings.md`. Commit the outputs.

## Phase 3: The 7 pt rows-kept-whole hang

- [ ] If any 7 pt `_keep` run times out, run `probe_typst_hang.R` on 1.10.19 to place the hang in Typst or in Quarto.
- [ ] If it is Typst, add `probe_typst_hang_min.R`. It reduces the hang to a standalone `.typ` with a synthetic table and no Quarto template, then halves rows, columns and cell length while it still hangs under `table.cell(breakable: false)` and compiles without it. Search `typst/typst` issues for an existing report. If there is none, draft an upstream issue in the final report. Nothing is posted.
- [ ] If none hang, record that, with the Typst version.

## Phase 4: Write-up

- [ ] Revise `research/table-engine.md` "Quarto with Typst" in place:
  - the 1.10.19 table and the book result: renders, caption number, cross-references, list of tables, rows missing, stacked or split, words past the margin;
  - the hang;
  - the verdict on Typst as chef's second print renderer. The criterion: the book prints the 9-column table with 0 rows lost, stacked or split, a numbered caption, resolved cross-references and a list of tables, and does not hang in the configuration chef would use.
  - Update the header (Verified, Issues, Produced by, versions), and note 1.11's `lot:` as the next check.
- [ ] Add #4's answer to #12's body, under Order. Change `CLAUDE.md`'s engine paragraph only if the verdict changes it. Update the Quarto-versions memory.

## Owed at the end (reported, done after merge)

- [ ] The second machine gets RStudio 2026.11.0 through the machine-setup issue, so both match.

## Validation

- [ ] Tests pass. The package code is untouched; R CMD check runs on the PR.
- [ ] `/code-check branch` clean
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification:

- Each results row carries `quarto = 1.10.19` and its Typst and Pandoc versions.
- The control render succeeds.
- `checks.csv` has no diff.
- Every number in the revised section is read from `checks_quarto.csv` and `results_quarto.csv`, or from the probe output, never retyped from memory.
- The book's `in_lot` is checked from the PDF text for both variants.

