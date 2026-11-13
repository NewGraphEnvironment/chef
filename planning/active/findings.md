# Findings — Test Quarto with Typst as the print path for a long, wide table (#3)

## Issue context

## Question

Does Quarto rendering to Typst print the test table from #1 (120 public PSCIS assessments, 13 columns, comments up to 1,495 characters) with every row, whole rows, the header on every page, a numbered caption and a working cross-reference, inside the text block, without hanging?

#1 measured pagedown (paged.js printed through Chrome). There, a table too wide for the text block hung `chrome_print()` past 120 s, a scroll box clipped the table to 10 rows, and a row split across pages lost cells. Typst lays tables out itself, with no browser in the print path. If it passes, chef's print renderer can target Typst, and that class of hang goes away rather than being guarded against.

## Why now

The proposal in `research/table-engine.md` is moving from ports of the old helpers to one table definition with a renderer per output (PR #2). This test decides which print renderer is built first.

## Method

- [ ] Reuse `research/table-engine/table.csv` and the checks in `check_outputs.R` (ids_missing, split_rows, header_pages, overflow_words, caption_num, xref_ok, in_lot), extended to the Typst PDF
- [ ] One `.qmd` rendered to `typst` and to `html`, with the same page as #1: letter, 30 mm margins, 10 pt body
- [ ] Table paths: kableExtra HTML (through Quarto's HTML table processing), plain `knitr::kable()` markdown, and gt; DT stays the web path
- [ ] The variants from #1 where they apply: comments in full and cut to 300 characters, 13 and 9 columns, smaller type
- [ ] Each render in its own process with a timeout, timed, as in `run_engines.R`
- [ ] The book case: a Quarto book giving HTML and Typst from one source, with numbered tables and a list of tables

## Needs

A Quarto with Typst output. The test uses the copy bundled with RStudio (Quarto 1.8.25, Typst 0.13.0, Pandoc 3.6.3 on the test machine), and records the versions with the results, since each Quarto release ships its own Typst and Pandoc.

## Done when

`research/table-engine.md` carries a Typst section with its results table, and states which print renderer chef builds first.


## Environment (2026-11-12)

- `quarto` on PATH: 1.4.553 (`/usr/local/bin/quarto` -> `/Applications/quarto/bin/quarto`), too old; not used.
- RStudio bundled: `/Applications/RStudio.app/Contents/Resources/app/quarto/bin/quarto` 1.8.25, typst 0.13.0, pandoc 3.6.3.
- R: gt 1.3.0, kableExtra 1.4.0, knitr 1.52, pdftools 3.9.1, callr 3.7.6, xml2 1.6.0; no `quarto` R package.

## Errors Encountered

| Error | Resolution |
|-------|------------|
