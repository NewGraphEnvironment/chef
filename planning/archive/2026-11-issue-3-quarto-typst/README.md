## Outcome

Tested whether Quarto rendering to Typst prints #1's long, wide test table (120 PSCIS assessments,
13 columns, comments up to 1,495 characters) better than pagedown. It does not change what chef
builds first: the pagedown renderer stays first, and Typst is the candidate for the second. Quarto
1.8.25 renders no book to Typst, and the reports are books. On a single page, Typst never hung at
9 pt and lost no row once the table's figure could break. But the 13-column table does not fit the
text block there either, and Typst hung with rows kept whole at 7 pt. Quarto's defaults lose the
table outright: rows past the first page stack at its foot while their text stays in the PDF.
Detecting that needed two new checks, rows stacked and words overprinted. The verdict and its
table are in [`research/table-engine.md`](../../../research/table-engine.md), "Quarto with Typst".
The retest on Quarto 1.9 or later, which renders books to Typst, is #4.

## Measurement

Quarto 1.8.25, Typst 0.13.0, Pandoc 3.6.3. The grid: 110 Typst runs (paths × truncation × size ×
breakable × rows whole × column widths) and 8 HTML runs, plus the book case.

- Typst renders took 2.2–4.3 s, HTML 3.5–4.7 s.
- **Unbreakable figure (Quarto's default):** all 36 runs stack 109–114 rows.
- **Breakable figure:** all 67 runs that printed read 0 rows missing and 0 stacked. With rows kept
  whole, all 31 that printed split no row.
- **13 columns at 9 pt:** 92–246 words past the margin and 50–266 overprinted (gt, `kable_html`).
- **9 columns at 9 pt, rows whole:** 0 overprinted, and 3–4 unbreakable words up to 12 pt (gt) or
  32 pt (`kable_html`) past the margin.
- **Hang:** 5 of 6 full-comment runs at 7 pt with rows kept whole. `probe_typst_hang.R` times out
  the kept `.typ`; without the rows-whole line it compiles in 0.6 s.

The wrong turns are kept in `findings.md`:

- `prefer-html` looked like the way to get kableExtra into Typst. It applies to markdown outputs
  only.
- The column probe's 1,853 words past the margin was first read as "the narrowest layout is wider
  than the page". Code-check round 2 showed it measures the other 12 columns' natural widths.
- `ids_wrapped`, tuned on pagedown PDFs, mislabelled 4 Typst runs whose ids print whole (round 3).

## Evidence

`research/table-engine/results_quarto.csv`, `checks_quarto.csv`, `research/table-engine/out/typst/q_*`,
and the probes `research/table-engine/probe_typst_*.R`.

Closed by: PR (stacked on PR #2), fixes #3
