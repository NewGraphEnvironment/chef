# Plan review — chef#1 (Plan agent, 2026-11-12)

Spawned ~19:11Z against the baseline `2325167`; delivered after the first full harness run.
Findings as the reviewer reported them, with the disposition beside each.

| # | Tag | Finding | Disposition |
|---|-----|---------|-------------|
| 1 | Blocker | One shared R process cannot survive a hang in knit/pandoc; package loads leak between engines | Already done before the review landed: each run is its own `callr::r(timeout = 300)`. Adding `cleanup_tree = TRUE` and writing each row to `results.csv` as its run ends |
| 2 | Blocker | A killed `render_book` leaves `_main.Rmd`; gitbook and html_paged clash on output dir | Not applicable as built: `rmarkdown::render()` on a per-run temp copy, never `render_book` |
| 3 | Gap | Header repeat by `pdf_text()` matching cannot tell pass from fail | Adopted: `pdf_data()`, the header label sequence on one line above the first id on each table page |
| 4 | Gap | Page breaks / overflow / truncation only visual | Adopted: every id present; split rows; words past the right margin. PNGs stay as confirmation |
| 5 | Blocker | flextable HTML sits in a shadow DOM (`ft.shadow`), so paged.js cannot split it | Confirmed by the run: flextable paged timed out. Adding `ft.shadow = FALSE` and recording both |
| 6 | Fairness | fpr_kable `scroll_box(500px)` clips in print; gt overflow container; kableExtra `font_size` is px | fpr_kable run as shipped and with `scroll = FALSE`; gt containers off; font units checked in rendered CSS; each engine's call recorded |
| 7 | Assumption | Caption numbering per engine; fpr_kable passes `label = NA` | Tested per engine; checks fail on a literal `(#tab:` as well as `??` |
| 8 | Assumption | List of Tables likely empty for every raw-HTML engine (`loft.lua` reads pandoc Table nodes) | Tested; recorded as a shared limit if so |
| 9 | Gap | Time knit and print separately; 120 s is below the reports' 300 s | Already separate. Keep 120 s print timeout (a clean print here takes < 10 s), say so |
| 10 | Ordering | Build the 300-character variant into the run list for every engine | Adopted |
| 11 | Scope | DT not exercised | Adopted: one web-only DT run with the `my_tab_caption` raw caption |
| 12 | Gap | Naming proposal needs signatures, outputs, captioning, scroll, forwarders, imports, an alternative scheme, fpr issues closed | Adopted as the proposal's required contents |
| 13 | Acceptance | Proof not checkable | Adopted: row count, mechanical checks on every "pass", each fail names its cause |
