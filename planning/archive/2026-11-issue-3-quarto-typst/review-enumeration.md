# Code-check enumeration — #3 (after round 3's fixes, commit 720a588)

Round 2 found a defect inside round 1's fix, so the loop ends on an enumeration rather than a quiet
round. Round 3 enumerated 66 claims in research/table-engine.md and the script headers
(`review-round3.md`, "Claim enumeration"): 60 held, 6 failed. This re-measures the 6, and every
number the round-3 fixes introduced, from the committed files.

| # | claim | producer | measured | verdict |
|---|---|---|---|---|
| 1 | header: runs 05:14–06:04 UTC | `results_quarto.csv` run_utc | 05:14:02Z–06:04:08Z | holds |
| 2 | all 67 breakable runs that printed read 0 rows missing, none stacks a row | `checks_quarto.csv`, `_brk` rows | 67 rows; 67 missing = 0; 67 stacked = 0 | holds |
| 3 | kept whole, none of the 31 runs that printed split a row | `checks_quarto.csv`, `_keep` rows | 31 rows; 31 split = 0 | holds |
| 4 | table row `kable_md`, breakable, 13 columns: 18 pages, 0, 0, header printed but overprinted, 2 split, 192, 2,820 | `checks_quarto.csv` `q_kable_md_brk`; header overprint from the page image of that configuration (smoke, `b3.png` equivalent) | 18, 0, 0, 18/18 header pages, 2, 192, 2,820 | holds |
| 5 | no Typst row labelled ids wrapped | `checks_quarto.csv` `ids_wrapped` | 0 of 103 | holds |
| 6 | check_outputs.R comment: squeezed pipe-table runs count 67 and 124 pieces while ids print whole | the comment's own rule over `q_kable_md_brk`, `q_kable_md_f7_brk`; whole ids by `pdf_data` | 67, 124; 120 of 120 ids whole in all 4 runs | holds |
| 7 | run_book.R header: 3 or 4 words past the margin | `checks_quarto.csv` `q_kable_html_c9_brk_keep` (4), `_cut300_` (3) | 4, 3 | holds |
| 8 | "coming soon" attributed to Posit's Typst-books post of 2026-03-31 | the post, fetched this session | quoted sentence is in that post, not the 1.9 release post | holds |
| 9 | `checks.csv` (#1's rows) unchanged | `git diff 9397033 HEAD -- research/table-engine/checks.csv` | empty | holds |

No row fails. The loop ends here.
