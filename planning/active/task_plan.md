# Task: Backlog move 7: consolidate the table-engine research (#71)

Backlog move 7 in `planning/backlog.md`, batch 8 (#64): `research/table-engine.md` states what is known about
chef's table engine in its current form, with a fresh `**Verified:**` date, and a reader finds the answer without
reading a log of runs. One phase per batch, one PR into `scaffold`. Move 6 (#70) has merged.

## Decided at the gate

- 2026-11-25, mechanism, decided in the plan (owner may redirect): split into four topic files, each revised in
  place, none over about 3,000 prose words, none with 3 or more issue-headed headings (issue numbers go in prose
  and the header line, not headings):
  1. `table-engine.md` (path kept): the engine choice, the `chf_` names as shipped, the limits that remain.
  2. `table-paged-print.md` (became two files, below): paged-PDF rules (no scroll box, whole rows, width and the header-with-widest-row
     bound, column floor, row height, tall row, caption low, page layout and lone-row rule, pandoc cell text, type scale).
  3. `table-browser-fit.md`: fitting from the browser's layout (the handler, where it and the estimate part, warnings to R).
  4. `table-quarto-typst.md`: Quarto with Typst, page and book, HTML tables and juice.
  Refinement at Phase 1: the paged-PDF material is about 5,000 words, so item 2 is two files, `table-paged-size.md` (width, cell text, row height, type scale) and `table-paged-breaks.md` (whole rows, tall row, caption low, page layout). Five files.
- Why: one file cannot reach 3,000 words without dropping findings. Cost: six path citations move; archives keep the old path.
- Keep every evidence pointer; drop run narration, "Revised" notes and per-run tables the archives hold.

## Phase 1: Inventory
- [x] List every finding in the current file (heading, claim, number, quantifier, producer) in `findings.md`, each with a destination file or "dropped: held in <archive README>"
- [x] Check each surviving number and each `every`/`all`/`only`/`never` against its `results_*.csv` or archive README
- [x] Re-read `R/chf_kable.R` and `inst/chf_kable/chf_kable.js` for the shipped behaviour the files must state

## Phase 2: Write the topic files (one commit each)
- [x] `research/table-paged-size.md` and `research/table-paged-breaks.md` (the plan's `table-paged-print.md`, split)
- [x] `research/table-browser-fit.md`
- [x] `research/table-quarto-typst.md`
- [x] `research/table-engine.md` rewritten in place
- [x] Each opens with `**Verified:** · **Issues:** · **Produced by:**`

## Phase 3: Repoint citations and the index
- [x] `research/README.md`: one row per file
- [x] `CLAUDE.md` link to the file
- [x] roxygen in `R/chf_font.R` and `R/chf_kable.R`; `devtools::document()` regenerates `man/chf_font.Rd` and `man/chf_kable.Rd`
- [x] Comments in `tests/testthat/test-chf_kable.R`, `research/table-engine/probe_tall_row.R`, `research/table-engine/run_quarto.R`
- [x] The backlog tick waits for the merge (see Owed at the end); `planning/backlog.md` is not edited here
- [x] `planning/archive/**` untouched

## Phase 4: Verify, review, archive
- [x] `research_check.sh`: every `research/*.md` is `OK`
- [x] Every link, anchor and cited path resolves
- [x] Inventory has no unassigned finding; 10 numbers spot-checked against their CSV
- [x] `devtools::document()` clean (only the two `.Rd` files moved), the R and test edits are comments and parse, `pkgdown::check_pkgdown()` clean; the test suite was not run: no code line changed
- [x] Public-repo scrub of the new files
- [x] `/code-check branch`, `/planning-archive`, `/gh-pr-push` into `scaffold`

## Owed at the end (reported, done after merge)

- [ ] Tick the "Carried by move 7" line under move 8 in `planning/backlog.md` by hand once the PR merges

## Validation

- [x] Tests pass (no code line changed; comment-only edits parse)
- [x] `/code-check` clean (once over the branch with `/code-check branch`): 4 rounds, ended on an enumeration
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Each new file answers its question without a run log; the check script is green; the old per-run material stays
reachable through the archive READMEs and `git log --follow research/table-engine.md`.
