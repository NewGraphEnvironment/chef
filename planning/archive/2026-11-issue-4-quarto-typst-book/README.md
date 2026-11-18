## Outcome

Retested Quarto with Typst for the long test table on Quarto 1.10.19 (Typst 0.15.1, Pandoc 3.10, bundled with RStudio 2026.11.0), as a page grid and as a Quarto book. The book renders to Typst through the bundled orange-book format, and Typst no longer hangs with rows kept whole at 7 pt, so the write-up makes Typst chef's second print renderer, built after pagedown. Four things stand in the way, and chef would supply each:

- a list of tables (orange-book's own is titled but empty for Quarto's tables);
- a letter page (orange-book forces A4);
- `kable_html` as the table path (kableExtra is refused, and gt printed worse with its CSS);
- handling for a row taller than a page.

That last one was the review's main finding. Kept whole, Typst runs such a row past the page foot and prints the rest of it nowhere. The row's id still prints, so no check saw it, and #3's "lost no row" was wrong for the same runs on 1.8.25. Three defects turned up upstream of chef, one in orange-book and two in Quarto's `juice` step for HTML tables. Each has an `upstream-draft` issue in our forks, tracked by #36, and none has been sent. The verdict and figures are in [`research/table-engine.md`](../../../research/table-engine.md), "Quarto with Typst"; #12's and #13's bodies carry the parts they need.

## Measurement

- **The grid and the book:** 110 Typst runs plus the book, 2026-11-18 00:00–00:12 UTC, `results_quarto.csv` and `checks_quarto.csv`; compared with 1.8.25 by `compare_quarto.R 638d1d7`.
  - The five 7 pt rows-kept-whole runs that timed out at 300 s on 1.8.25 print in 30 pages. The hung configuration renders in 4.1 s and its Typst source compiles in 0.5 s (`probe_typst_hang.R`).
  - The book, 9 columns at 9 pt with rows kept whole, prints in 35 A4 pages. No id is missing, stacked or split, and the header repeats on all 26 table pages. 6 rows taller than a page lose their end, with 49 words below the 2.5 cm bottom margin.
- **The cut-off rows** (`probe_tall_rows.R`):
  - With rows kept whole and full comments in a narrow column, rows lose their end: 6 at 9 columns, 7 at 7 pt, 13 at 13 columns. At 13 columns, 9 still lose theirs with comments cut to 300.
  - Rows allowed to split print no word below the page, 0 in all 36 runs.
  - 1.8.25 printed the same 79 words below the page at 9 columns kept whole. This changed #3's conclusion and the verdict (#13 gained a Typst note).
- **juice** (`probe_juice_cut.R`):
  - Under RStudio's bundled Quarto, `juice` never runs: Deno cannot write `deno.lock` beside RStudio's `package.json`. It failed the same way on 1.8.25.
  - Made to run, with its output written to a file, it returns the book's table 1,159 bytes short and Quarto drops the table. Through a pipe, every input lost about 40,000 bytes, so the cause is not pinned down.
  - The owner decided the grid would run as our machines do, with `juice` failing, plus `_juice` spot runs.
- **Wrong turns kept:**
  - The first `juice` decision (run the grid with it fixed) reversed when the fix turned out to drop the table.
  - A `rows_cut` column was dropped after failing its control (non-zero in 31 of 36 split runs).
  - `probe_tall_rows.R` went through three forms. A unique last word stood in for the end (an undercount), the page-number line broke the match, and a common ending matched other rows. The final form agrees with an independent reading of each row.
  - A claim that `juice` on 1.8.25 could no longer be checked was disproved by committed 1.8.25 rows.
  - The header check misread 6 pipe-table runs at 9 columns (re-baseline at 638d1d7, confirmed by a page image).
  - Four code-check rounds, the last an enumeration of 77 claims, each checked against its producer (`review-round1.md` to `review-round4.md`).

## Evidence

`research/table-engine/out/typst/q_*` (the 1.10.19 PDFs, and the book's Typst source `q_book*.typ`); the 1.8.25 PDFs at commit 638d1d7.

## Owed

- The second machine gets RStudio 2026.11.0 through the machine-setup issue, so both match.

Closed by: PR into `scaffold` (link added at merge)
