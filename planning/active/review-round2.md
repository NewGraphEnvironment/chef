# Code-check round 2: chef#1 branch (against 1868973)

## Checklist read

- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms`, with the `|` table rows skipped. The first five I read in full. For the other nine I read the opening paragraphs. Under "Spreadsheets and PDFs" I read "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers" and "Verify PDF links from the annotations, not the extracted text". I did not read the other 23 headings outside Mechanisms.
- **code-check-r.md**: read "Read-back shape must match write-back shape", "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "Regenerated binaries churn git even when nothing changed" and "Rscript reads a script as it runs, so never edit a script while a run of it is in flight". From the index only: "`tempfile()` lives in the session tempdir…", "`$` on a list partial-matches…", "`nzchar(NA)` is TRUE…", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`tryCatch()` nests its handlers…" and "`normalizePath()` renames through a symlink…". I did not read about 112.
- **code-check-spatial.md**: read "bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query". I did not read about 94.
- **code-check-shell.md**: read none, because the diff has no shell code (all 72 unread).

How I checked: I read every changed file. I compared every number and quantifier in `research/table-engine.md` and in the project section of `CLAUDE.md` with `results.csv` and `checks.csv`, and re-derived them from the committed PDFs with `pdftools`. All probes were read-only scripts under the scratchpad. Nothing in the repo was run or written, apart from this file.

## Findings

- **[severity: bug]** research/table-engine.md:10-11 and CLAUDE.md (project section, "kableExtra was the only engine that put every row of a long table into the pagedown PDF"). These sentences are contradicted by the file's own results table, line 73. `flextable_flat_c9.pdf` has 0 rows missing, the header on 25 of 25 table pages, and 0 words past the margin (`checks.csv`). That meets all three criteria in the sentence ("all 120 rows … header repeated on every page and nothing past the margins"). The flextable `_rowavoid_fixed` runs (next finding) also printed the 13-column table at 9 pt. The data does separate kableExtra from flextable on two things: flextable's caption number and cross-reference (`??`), and the hangs in its default layout. "Only engine that put every row" is not one of them. The lead claim of the deliverable, and the CLAUDE.md line built on it, need to name the property that actually separates the engines.
  - **Rule:** none

- **[severity: bug]** research/table-engine.md:13 ("flextable hung on the full-width table"), :26-28 ("in kableExtra and in flextable. It printed when it had fewer columns, smaller type, or a fixed layout"), :158-162 (Limits: "Why fixed layout plus `break-inside: avoid` hangs … the 1,495-character comment … makes a row taller than a page, which the rule cannot honour"). The invocation `kableExtra flextable_flat avoid=1 fixed=1` (listed at :167) produced two flextable runs. Both are `ok` in `results.csv`: `flextable_flat` with whole comments, 13 columns, 9 pt, 27 pages, 5.1 s; and with comments cut, 24 pages, 4.8 s. Neither run appears in the results table or the prose, and both contradict the three passages above:
  - The flextable "fixed" runs never got a fixed layout. flextable writes `.cl-eefbcfb5{table-layout:auto;width:100%;}` (`out/web/flextable_flat_rowavoid_fixed_paged.html`). A class selector outranks the `table { table-layout: fixed; }` rule in the Rmd's `fixed-layout` chunk, so for flextable the diagnostic tested only `overflow-wrap: anywhere` plus `tr { break-inside: avoid; }`. The page images show auto-width columns with words broken mid-word ("strea / m", "197, / 380").
  - So flextable did not hang on the 13-column, 9 pt table once long words could wrap. Rebuilding the wrapped ids from the first column, 119 of 120 are present; 197446 is not found. And `break-inside: avoid` with the 1,495-character comment did **not** hang in flextable. The explanation offered in Limits is therefore contradicted by the one run that holds the comment and the rule while dropping kableExtra's fixed layout. "smaller type" also does not apply to flextable, which hung at 6.75 pt (:72, :102).
  - **Rule:** none

- **[severity: fragile]** research/table-engine/check_outputs.R:52-60, 88 → checks.csv rows `flextable_flat_rowavoid_fixed.pdf` and `flextable_flat_cut300_rowavoid_fixed.pdf`. These rows report `ids_missing` 119, `table_pages` 1, `header_pages` 0 and `split_rows` 0. The PDFs print the table across about 23 pages. Each id wraps onto two lines ("197," then "380"), so no single word equals an id. The thousands-separator `gsub` at :48 joins only within one word. The committed CSV therefore says flextable lost 119 rows when it lost at most one. The research file does not cite these rows today, but `checks.csv` is committed evidence and reads as truncation. A row whose ids are fragmented should be marked unreadable, not counted as missing.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "A proxy is not the property"

- **[severity: bug]** research/table-engine/check_outputs.R:66-79 (`split_rows`). The loop examines page p only when page p-1 carries a first-column id. It also never looks past the last page that carries an id. A split whose continuation lands on a page with no id therefore goes uncounted: the table's last row, or any row taller than about a page. This is the same undercount as round-1 finding 2, one axis over (that fix widened the slack only).
  - In `kableExtra_f9.pdf` and `fpr_kable_noscroll.pdf`, the last row (204365) continues onto page 18, which carries no id. Page 18 opens with the repeated header and the end of that row's comment ("…fish passage issues."), so the true count is 10, not 9.
  - Walking every page, the counts are: `kableExtra_fixed` 8 (reported 6), `kableExtra_cut300_fixed` 12 (11), `kableExtra_c9` 8 (6), and `flextable_flat_c9` 22 (19). `kableExtra_fixed.pdf` has 12 table-area pages with no id at all.
  - The two `rowavoid` kableExtra runs stay at 0, and every page of those runs carries an id, so the recommendation stands. But the results table at research/table-engine.md:73, :75, :76, :78 and :81 reports figures the PDFs do not support. The check fails toward "not split".
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: bug]** research/table-engine.md:29: "the table's longest word is 17 characters". The longest word in `table.csv` is 19 characters (`Chuchinka-Colbourne`, road_name). 17 is the longest word in the comments (`boulder-dominated`). This sentence carries the argument that the long cell was not the cause, so its number should say "the comments' longest word is 17".
  - **Rule:** none

- **[severity: fragile]** CLAUDE.md, project section. Round-1 fix 3 reworded the width mechanism as an inference in `research/table-engine.md` (:31-32), but CLAUDE.md still states it as fact: "keeps a table no wider than the text block (a too-wide table hung `chrome_print()`)". CLAUDE.md also says "gt stopped after a page", while the research file and `checks.csv` show `gt_visible` running to 2 table pages in four runs (`gt_visible_c9`, `_cut300_c9`, `_f9`, `_cut300_f9`). The fix landed in one of the two places that state the claim. CLAUDE.md is the copy every later session loads.
  - **Rule:** none

## Checked and not a defect

- The round-1 fixes hold as written:
  - The `_cut` regex parses `_cut300_f9`, `_cut300_c9` and `_cut300_fixed`.
  - The six control rows are kept, one per invocation, all ok at 2.8 s.
  - `write_row()`'s key keeps the base and diagnostic configurations apart.
  - `unlink(pdf)` runs only on the paged run. Every committed PDF postdates `table.csv` (19:59:02Z) and has an `ok` paged row; no PDF exists for a run that timed out.
- Every other cell of the results table matches `results.csv` and `checks.csv`: print times, pages, rows missing, header pages, words past the margin, caption and cross-reference, and the List of Tables.
- These claims match the data: "5 of the 8" split runs with an id missing; the 3-6 s print range; "40 of 40" web pages; "at most two pages" for gt; 99-109 ids missing for gt; comment lengths 606, 732 and 1,495; 120 × 13.
- The installed package versions match line 5.
- The missing ids in `kableExtra_c9` (125175, 125253), `kableExtra_cut300_f9` and `fpr_kable_noscroll_cut300` (204365), and `kableExtra_*fixed` (197398) are absent from the full text, not broken words. No crossing id appears in any other cell of the table, so `ids_missing` cannot be masked by a quoted id.
- `fpr#71`, `#96` and `#129` resolve to the issues described. fpr and staticimports are public. No URL or project name remains in the history of `table.csv`.
- Not reported as findings:
  - `gt_visible.pdf` and `gt_visible_cut300.pdf` print no caption at all (`caption_num` FALSE). The file makes no claim to the contrary, but the fact is unreported.
  - The `ncol` comments at table-engine.Rmd:23 and run_engines.R:17 say "the first ncol columns plus the comment". The code keeps ncol - 1 columns plus the comment, which is 9 in total, as the research file says.
  - `results.csv` holds `NA` rather than `""` in `message` for the earliest rows. On the first read-back, an all-empty column is read as logical. This is harmless.

## Triage (main session)

| # | Finding | Verdict | Fix |
|---|---------|---------|-----|
| 1 | "only engine that put every row" contradicted by flextable at 9 columns | Real | Claim restated as the full 13-column table with readable cells and a numbered caption |
| 2 | flextable "fixed" runs printed at 13 columns and were not reported; its class rule overrides `table-layout: fixed` | Real, confirmed in the HTML and the page image | Row added; mechanism stated; new `wrap` diagnostic shows `overflow-wrap: anywhere` alone stops the kableExtra hang too (ids break) |
| 3 | Wrapped ids read as missing rows | Real | `id_fragments` column; "ids wrap" in the table |
| 4 | split_rows misses the last row and rows taller than a page (inside round 1's fix) | Real; also missed rows continuing in a non-comment cell (page 6→7 of kableExtra_f9) | Rewritten: pages carrying words found only in the previous row; f9 now 10, rows-whole runs 0 |
| 5 | Longest word 17 vs 19 | Real | "comments' longest word 17 (the table's 19)" |
| 6 | CLAUDE.md still states width as fact; "gt stopped after a page" (round 1's fix landed in one place) | Real | Reworded |
