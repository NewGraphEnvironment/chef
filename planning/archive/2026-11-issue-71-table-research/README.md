## Outcome

Backlog move 7 (batch #64, the move's issue is #71): `research/table-engine.md`, 14,453 words grown one probe at a time, is now six topic files, each a current statement revised in place: `table-engine.md` (the engine choice), `table-functions.md` (the `chf_` functions as built), `table-pdf-sizing.md` (width, cell text, row height, type scale), `table-pdf-page-breaks.md` (whole rows, tall row, caption low, a table printed twice, a row beside its page-mates), `table-browser-measure.md` and `table-quarto-typst.md`. The plan named four files; the paged-PDF material was about 5,000 words, so it became two, and after review the files were renamed for what each answers (`table-pdf-sizing.md`, `table-pdf-page-breaks.md`, `table-browser-measure.md`) and the functions section was moved out of `table-engine.md`. Citations were repointed in `CLAUDE.md`, `R/`, `man/`, `inst/chf_kable/`, a test comment, two probe comments and `research/README.md`; `planning/archive/` keeps the old path as history. The research check reads every file `OK` (the old file read 12,798 prose words, FLAG).

## Measurement

Prose words by the research check: 12,798 before, 11,115 after across six files (1,291, 1,170, 2,255, 2,262, 1,775 and 2,362, as the check printed them), each under its 3,000 limit with no issue-headed heading. Run narration, "Revised <date>" notes and per-run timings were dropped; every number kept names the run it comes from. The review is the evidence that wrong figures are the risk in this kind of rewrite: four rounds found, in order, a claim widened from "the four 1.8.25 runs that timed out" to "the 1.8.25 runs"; first-run figures shown against the re-run after #46 and #54; re-run ranges miscounted inside the previous round's fix (+47 against +31 px, "every typography" against `bs`); and hedges dropped in transcription. Round 4 compared every cited CSV with its older revisions in git (22 cited, 14 with two or more revisions) and ended the loop.

## Evidence

`planning/archive/2026-11-issue-71-table-research/review-round*.md` and `review-verdict.md` (4 rounds, ended on an enumeration); `git log --follow research/table-engine.md` for the dated history of what was dropped.

## Owed

- [ ] Tick the "Carried by move 7" line under move 8 in `planning/backlog.md` by hand once the PR merges

Closed by: PR into `scaffold` (number in the PR body)
