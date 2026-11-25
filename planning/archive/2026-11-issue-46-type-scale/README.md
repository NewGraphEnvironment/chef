## Outcome

`chf_kable()` tables in the paged PDF now print their caption at 9 pt bold, below the report's 11 and 12 pt headings, where kableExtra had printed it at 16 px (12 pt). The cells' lines are 1.3 times the type size, set by chef. Four candidate scales were printed side by side. The owner kept the table text at 9 px (6.75 pt): the 13-column test table fits the page only up to about 9.75 px, and above that its words break mid-word. chef removes kableExtra's inline `font-size: initial !important` in the paged PDF. The caption rule (`:where(.chf-kable-paged > caption)`) has zero specificity, so a report's own caption rule wins. The cell rule sits at (0,2,3), above kableExtra's Bootstrap table rule, so neither that rule nor a report's body line height reaches the table. The row-height estimate reads the same numbers from `chf_kable_type()`. The web book keeps kableExtra's caption, because its theme sets no caption size. Doing the line height here, rather than through `chef.line_height`, took away #45's hazard for tables, so this did not wait on #45. The durable record is `research/table-engine.md`, "Type scale (#46)". Two defects found on the way were filed: #50 (in a wrapped table, a page of a few long rows collapses the other columns to one letter wide) and #51 (kableExtra's Bootstrap stylesheet pads cells and captions beyond the estimate).

## Measurement

- **Printed sizes match each scale exactly.** Read from `pdftotext -bbox` word boxes, whose height is the point size (9.997, 12.000 and 6.750 for 10 pt, 16 px and 9 px). The issue's "1.6 × pt" came from another reader, and `pdftools::pdf_data()` rounds heights to whole numbers; its `font_info = TRUE` size is exact.
- **13-column table width needed** (chef's estimate, against a 589 px text block): 545 px at 9 px, 572 at 9.5, 586 at 9.75, 600 at 10, 654 at 11, 709 at 12. The 9-column cut needs 395 to 514 px. This is what moved the owner to keep 9 px. My draft candidates (A, B, C at 10 to 12 px) would all have wrapped every wide table.
- **Web:** gitbook computes the caption at 11 px without kableExtra's inline size and 16 px with it. This turned "remove it everywhere" into "paged only".
- **Cell line pitch**, four line breaks in one cell: 35.1 pt expected at 1.3. Before round 3's fix, Bootstrap's 1.43 printed 39 pt. After it, the test is green.
- **Mutations:** each new CSS rule, the override removal and the estimate's caption size turn a test red when broken (findings.md).
- **Full suite:** 146 blocks, 0 failed, 0 errors, 1 Linux-only skip.

## Evidence

`research/table-engine/results_type_scale*.csv`, `research/table-engine/out/type_scale/*.png`. The probe `research/table-engine/probe_type_scale.R` reproduces only from a2ddc45; it refuses to print on a later tree.

Code-check: 4 rounds, ended by enumeration (`review-verdict.md`, `review-round*.md`). Round 4 found a gap inside round 1's fix: a pipe or markdown kable takes the report's line height.

Closed by: PR into `scaffold` (number on open)
