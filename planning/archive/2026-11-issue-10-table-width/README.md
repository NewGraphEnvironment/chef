## Outcome

`chf_kable()` now warns in the paged PDF when a table cannot fit the text block on a page, and
marks that table (`chf-kable-wrap`, `overflow-wrap: anywhere`) so its words may break and the
PDF builds. The issue asked whether "a table wider than the page" was the cause of #1's hang.
Measured, the whole table's width was the wrong measure: paged.js lays a table out a page at a
time, so what has to fit is **the header with the widest row**. `chf_kable_width()` estimates it
from the kable's HTML, without a browser. It splits each cell into the runs Chrome cannot break,
models what pandoc does to the cell text first (abbreviation joins, dashes, ellipsis, lists),
and measures with R's Helvetica metrics. The width check and its assumptions are in
[`research/table-engine.md`](../../../research/table-engine.md), under `chf_kable()`'s Width
and Limits. The owner chose warning and wrapping, and the `chef.width_paged` option, at the
gate. Three review rounds each found where the model of pandoc or Chrome had been fitted to the
one bundled table. The last enumerated every transformation between kable's HTML and Chrome's
glyphs, which ended the review. pandoc reading cell text as Markdown went to #26. A tall-row
data point went to #13.

## Measurement

- **Chrome's narrowest width** (Chrome 157, `probe_table_width.R`): the tables that hung in #1
  are 742–752 px, those that printed 547–577 px, against a 589 px text block. #1's inference
  held for these tables.
- **The bracket** (three new prints just over 589 px): tables 587–600 px wide in Chrome printed
  in 4–5 s with every word inside the margins. This disproved the whole-table measure the plan
  was built on.
- **One row too wide** (`probe_wide_row.R`): a 9-column, 12 px table with one row that needs
  598 or 658 px printed, with 5–12 words past the margin, whether rows were kept whole or not.
  #1's table that hung needs 656 px for its **header** alone.
- **The check, header + widest row:** 707–709 px for the tables that hung, 512–560 px for every
  table that printed cleanly (14 runs). The nearest clean print is 29 px under the limit, where
  the whole-table measure left `chf_kable()`'s own default 9 px under.
- **The estimate against Chrome:** 0.5–1.0 px over in all 18 probe rows. It started 2.8–4.0 px
  over, and the first explanation, Helvetica's AFM against macOS's Helvetica, was wrong. Round 2
  found R's Latin-1 encoding measuring `-` as a minus sign.
- **Line breaks** (`probe_breaks.R`): 288 of 288 strings agree with Chrome within 0.5 px.
  stringi's ICU alone disagreed in both directions: it breaks after `/` and `!`, keeps
  `2019-07-09` whole, and won't break at a space before `)` or `,`.
- **Wrong turns kept:**
  - The planning estimate at 9 px was 11% short: `par(ps = 6.75)` is 6 pt, and `cex` rounds too.
  - Per-row figures were 24 px wide: a one-row slice keeps its row name, which kable prints as a
    column.
  - The first break rule was ICU plus two patches checked on 35 strings, and it failed on the
    next population.
- **#13:** 9 columns at 12 px with rows whole and full comments hang from the tall row, not the
  width.

## Evidence

`research/table-engine/results_table_width.csv`, `results_wide_row.csv`, `results_breaks.csv`;
the `kableExtra` rows of `results.csv` with `run_utc` 2026-11-16; PDFs
`research/table-engine/out/kableExtra_*c1[0-2]*`, `out/kableExtra_*f11_c11*` and
`out/wide_row/*`.

Closed by: the PR for branch `10-warn-in-chf-kable-when-a-table-is-too-wi` (into `scaffold`)
