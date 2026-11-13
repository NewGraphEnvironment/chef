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
| `quarto render --to typst` refused kableExtra: "Functions that produce HTML output found in document targeting typst output … prefer-html: true" | `prefer-html` is honoured only for markdown outputs (`share/rmd/execute.R`, `is_html_prefered()`), neither via `-M` nor under `format: typst`. kableExtra recorded once at base size; `kable_html` (knitr HTML, no kable_styling) carries the HTML-table path |
| Quarto HTML caption/xref checks false | "Table" and its number joined by U+00A0; `norm()` now folds it (checks.csv unchanged, diffed) |

## Smoke findings (2026-11-13)

- **An unbreakable table figure stacks its overflow.** Quarto wraps a captioned table in a Typst
  `figure` (kind `quarto-float-tbl`), which is one unbreakable block by default. The 120-row table
  printed rows 197380–197387 on page 2 and drew every later row on top of one another at y = 722 pt
  (seen in the page image). `ids_missing` read 0, since the text is in the PDF: hence the new
  `ids_stacked` and `words_overlap` columns (`checks_quarto.csv`).
- `#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)` paginates it: 18 pages,
  every id on its own line, header repeated on each page (Typst repeats `table.header`, which
  Pandoc emits).
- Quarto 1.8 ignores `lot:` for Typst; a raw `#outline(target: figure.where(kind: "quarto-float-tbl"))`
  stands in, titled "List of Tables".
- The pipe table's column widths follow its dash counts, so the comment takes 85% and narrow columns
  overprint; `tbl-colwidths: false` gives equal columns (51 pages).
- Breakable runs split rows across pages (37 on the 51-page runs); the `rowkeep` variant
  (`#set table.cell(breakable: false)`) tests whole rows.

## Grid results (2026-11-13, runs 05:14–05:45 UTC, `results_quarto.csv`, `checks_quarto.csv`)

- 104 of 111 Typst renders ok, 5 timeouts, 2 refusals (kableExtra). HTML 8/8 ok, caption and
  cross-reference resolved in every one.
- **Unbreakable figure (Quarto's default): every one of the 36 runs stacks 109–114 ids** at the
  foot of page 2, 3 pages each. `ids_missing` 0 in all of them.
- **Breakable figure: of the 67 breakable runs that printed (72 less the 5 timeouts), none stacks
  an id; 63 read `ids_missing` 0, and the other 4 (kable_md at default widths, 13 columns) wrap
  their ids so the id columns are NA.** Header on every table page in every gt and kable_html run.
  Split rows: 0–37 without `rowkeep`; 0 in all 29 readable `rowkeep` runs.
- **13 columns at 9 pt never fits.** Best (gt, breakable, rowkeep): 93 words past the right margin,
  50 overprinted. kable_html: 177 and 266. Probe: the same `.typ` with `columns: (auto,) * 12 +
  (1fr,)` (Pandoc writes `columns: 13`, 13 auto columns) put 1,853 words past the margin, so the
  table's narrowest layout is wider than the text block, as #1 inferred for the pagedown hang.
  Typst prints it overprinted instead of hanging.
- **9 columns at 9 pt, breakable, rowkeep (gt, kable_html, either width rule; kable_md with
  `tbl-colwidths: false`):** 0 missing, 0 stacked, 0 split, 0 overprinted, header on every page,
  caption, xref and outline LoT TRUE. 3–4 words past the right margin by up to 12 pt (gt) or
  32 pt (kable_html): unbreakable tokens such as "Weyrhauser" and "(40-120mm" in the narrow
  comment column.
- `tbl-colwidths` changes nothing for gt and kable_html (identical checks): their HTML carries no
  widths. For kable_md it is the difference between a pipe table that overprints (default, widths
  from dash counts) and an equal-column one.
- **Typst hangs** (`quarto typst compile` on the kept `.typ` alone ran past 120 s) in 5 of the 12
  runs at 7 pt with rowkeep, none at 9 pt.
- **Book case: Quarto 1.8.25 refuses it**, "The typst format is not supported by book projects".
  Quarto 1.9 (2026-03-24) renders books to Typst through its orange-book extension; its blog
  post says list-of-tables support is "coming soon" (opensource.posit.co/blog/2026-03-31_typst-books-and-more).
- The deno "Failed writing lockfile" error appears in successful renders too: noise from the
  read-only RStudio bundle.
- Printed type size from word heights: gt and kable_html both follow the figure-level `set text`.

## Correction (code-check round 3, 2026-11-13)

`ids_wrapped` (id pieces > 50, tuned on #1's pagedown PDFs) mislabelled the 4 `kable_md` 13-column
breakable runs: every id prints whole there, and the squeezed numeric columns counted as pieces (67
and 124). The Quarto runs no longer infer it (`check_pdf(infer_wrapped = FALSE)`); all 67 breakable
runs read 0 missing, and all 31 rows-whole runs split none.
