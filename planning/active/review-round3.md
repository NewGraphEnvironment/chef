# Code-check round 3, #3 (diff base 9397033, HEAD a6937bd)

## Checklist read

- **code-check.md**: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that
  cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's
  scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and
  prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work;
  Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data
  outlives the fix; Serialization loses meaning silently; One fact derived twice), with the openings only of the
  last eight, plus "Extracted PDF text carries corrupted glyphs". Not read: the other 28 H3s (stand-alone rules,
  Security, the other three under Spreadsheets and PDFs).
- **code-check-r.md**: Read-back shape must match write-back shape; `sort()` and `order()` collate by
  `LC_COLLATE`; One very long table cell hangs paged.js; `tempfile()` lives in the session tempdir; `strsplit()`
  drops a trailing empty field; `normalizePath()` renames through a symlink; Base `file.info()` has no inode column
  (read in passing). Not read: the remaining ~150.
- **code-check-shell.md**: none read. The diff has no shell scripts; the R code calls processx, not a shell.
- **code-check-spatial.md**: none read. Nothing spatial in the diff (PDF coordinates only).

## Findings

- **[bug]** research/table-engine.md:185 and :202–203 — "ids wrap" is false for the four `kable_md`
  default-width 13-column breakable runs (`q_kable_md_brk`, `_brk_keep`, `_f7_brk`, `_f7_brk_keep`). All 120 ids print
  as whole words in all four PDFs, and in all 103 Typst PDFs (measured with `pdftools::pdf_data`). The page image of
  `q_kable_md.pdf` page 2 shows whole six-digit ids in the first column. `ids_wrapped` is check_pdf's proxy
  (`id_pieces > 50`: digit tokens within 80 pt of the leftmost id that are not ids). Its 50 threshold was calibrated
  on #1's pagedown PDFs. At its default widths the pipe table gives the comment 85% of the width, which squeezes the
  other 12 columns into about 80 pt. The numeric cells of diameter, length, slope and score ("36", "31", "18", ...)
  then fall inside the id window: 67 pieces at 9 pt, 124 at 7 pt. What follows from that:
  - The table row `kable_md, breakable, 13 columns` reports "ids wrap" for rows missing, header and rows split. The
    PDF has 0 rows missing.
  - "63 read 0 rows missing; in the other 4 ... the ids wrap, so they cannot be counted" should read 67 of 67, with
    no exception.
  - `ids_stacked = 0` for those runs is a real reading, not a vacuous one, because the ids are whole.

  The checker comment at check_outputs.R:130–133 ("Measured on the committed PDFs: readable runs carry 2 to 24
  pieces ...; wrapped runs carry 232 to 295") now runs over the committed Typst PDFs too, and is false there.
  Readable Typst runs reach 27 (`q_kable_md.pdf`) and 31 (`q_kable_md_f7.pdf`). The runs flagged "wrapped" carry 67
  and 124 pieces, and none of their ids wraps. The header and split columns for those four runs are unmeasured, not
  "ids wrap". The squeezed headers hyphenate ("cross-", "ing"), so `header_pages` may also misread there; the
  9-column `kable_md` default runs read 0 or 1 header page of 16–17. The write-up makes no claim about those runs.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** research/table-engine.md:240–241 — "its release notes say a List of Tables there is 'coming soon'"
  cites the wrong page. Neither the 1.9 release post (opensource.posit.co/blog/2026-03-24_1.9-release, dated Mar 24,
  2026) nor the 1.9 changelog (quarto.org/docs/download/changelog/1.9) mentions a list of tables or "coming soon".
  The sentence is in a separate post dated Mar 31, 2026, "Typst Books, Article Layout, and `typst-gather`"
  (opensource.posit.co/blog/2026-03-31_typst-books-and-more): "List-of-Figures and List-of-Tables support is coming
  soon." planning/active/findings.md:89–90 cites that post correctly, and the write-up re-attributed it. The
  orange-book claim and the 2026-03-24 date do hold, from the release post and the changelog.
  - **Rule:** none

- **[fragile]** research/table-engine.md:7 — "runs 2026-11-13 05:14–06:14 UTC". No committed artifact produces
  06:14. `results_quarto.csv` `run_utc` spans 05:14:02Z–06:04:08Z, the probes print to the console and record no
  time, and `checks_quarto.csv` has no time column. The nearest committed instant is commit a6937bd at 06:14:47Z,
  which is a commit time, not a run time.
  - **Rule:** none

- **[fragile]** research/table-engine/run_book.R:3–5 — the header calls kable_html, 9 columns, breakable and rows
  kept whole "the configuration that printed cleanly in the grid". In the grid that configuration has 3 or 4 words
  past the margin, up to 32 pt (`q_kable_html_c9_brk_keep`: Weyrhauser 32.0, forspawn- 23.0, salmonids. 13.0,
  (40-120mm 20.0), as table-engine.md:224 itself says. "Printed best in the grid" would hold.
  - **Rule:** none

No code defects found otherwise:
- `check_outputs.R` re-run in a detached worktree (with `out/web/` copied in) reproduced `checks.csv` and
  `checks_quarto.csv` byte for byte, and `checks.csv` is unchanged from 9397033.
- `run_book.R` re-run in the same worktree changed only the two `q_book` rows' `render_s` and `run_utc`, so the
  read-back round-trips (message stays `""`).
- `probe_typst_hang.R` printed: render timeout 60.6 s, keep compile timeout 121.1 s, no_keep compile ok 0.6 s.
- `probe_typst_columns.R` printed base 177 / auto 1,853 overflow words.
- The worktree was removed. No client, host or private-repo reference in the committed text.

## Mechanism

The shared assumption is that **a number or label measured on one population or instrument still describes the
artifact once it is carried to another, without being measured there again.** Each earlier instance has this
shape:
- A render-time range taken from a subset of runs.
- "111 runs" counted on a different grid.
- Row ranges, word counts and "it fits" true for one path, one truncation or one rows-whole setting, then written
  as general.
- A probe's count carried to a conclusion the probe did not measure.
- A header window and producer list carried over from before the last runs.

This round's instance is the same move inside the instrument. check_pdf's `ids_wrapped` threshold, and the
comment that justifies it, were measured on #1's pagedown PDFs and applied unchanged to Typst PDFs. The write-up
then reported the checker's label ("ids wrap") as an observation about the PDF. The citation is the same move again:
a sentence from one Quarto page attributed to another.

Where it reaches (checked this round):
- **check_pdf reused for Typst**:
  - `ids_wrapped`: fails (finding 1).
  - `header_tokens` and `header_min`: built from all 13 column names. It holds for the gt and `kable_html` 9-column
    runs (header_pages equals table_pages), and is unverified for squeezed or hyphenated headers.
  - `left_col` + 80 pt: calibrated on pagedown's shifted id column. In Typst it swallows the squeezed pipe-table
    columns.
  - split detection via the word "After": holds.
  - `margin_pt` at 30 mm: matches the Typst page.
- **check_overprint**: its constants (exact-y stacking, 1 pt overlap tolerance) were "measured on the first
  unbreakable Typst run". The stacked counts agree with the page image for the base runs (rows 197380–197387 or
  197380–197385 apart, the rest in a band).
- **The write-up's quoted ranges**: each depends on a scope word ("Quarto's defaults", "full comments", "9 pt",
  "13 columns"). Every one was re-measured below and holds under its stated scope. Two would fail if the scope word
  were dropped:
  - Row 1's render range is 3.1–3.9 s once `tbl-colwidths: false` runs are included.
  - The 9-column gt/`kable_html` render range is 3.3–3.6 s.
- **Citations and the header**: findings 2 and 3.
- **Headers of committed scripts**: finding 4. The probes' headers hold.

## Claim enumeration

Artifacts: R = results_quarto.csv, C = checks_quarto.csv (joined on stem and output), P = committed PDFs under
out/typst measured with `pdftools::pdf_data`, I = a page image I rendered from a committed PDF, probe = the
committed probe's printed output from this round's run.

| # | claim (short) | artifact | measured | verdict |
|---|---|---|---|---|
| 1 | header: runs 2026-11-13 05:14–06:14 UTC | R run_utc; probes record none | 05:14:02–06:04:08 | **no committed producer** (end) |
| 2 | Quarto 1.8.25, Typst 0.13.0, Pandoc 3.6.3 | R quarto/typst/pandoc | one unique triple on all 121 rows | holds |
| 3 | Quarto 1.8.25 will not render a book to Typst | R q_book typst message | "WARN: The typst format is not supported by book projects" | holds |
| 4 | Typst never hung at 9 pt | R status, font_pt 9 | 0 timeouts at 9 pt (5 timeouts, all f7) | holds |
| 5 | lost no row once its table could break | P whole ids; C ids_missing, ids_stacked | 67/67 breakable ok runs: 120/120 ids whole, 0 stacked | holds (but see #23) |
| 6 | none printed the full 13-column table cleanly | C overflow_words, 13-col ok runs | min 13 (gt cut300 f7), all > 0 | holds |
| 7 | needed three settings Quarto does not make | write-up's own list | breakable rule, rows-whole rule, LoT outline = 3 (list below has 5 items incl. path and widths) | holds under that reading |
| 8 | hung with rows kept whole at 7 pt | R timeouts | 5 timeouts, all f7 brk keep | holds |
| 9 | Quarto 1.9 renders books to Typst | external: 1.9 changelog, release post | "Add support for Typst book projects", orange-book bundled | holds |
| 10 | each render its own `quarto render`, 300 s limit | run_quarto.R:89,101 | timeout_render 300; timeouts at 302.3–302.6 s | holds |
| 11 | clean grid render 2.2–4.3 s Typst | R grid typst ok render_s | 2.2–4.3 | holds |
| 12 | 3.5–4.7 s HTML | R grid html ok render_s | 3.5–4.7 (book html 3.3 excluded as not grid) | holds |
| 13 | control render succeeded | R control | 1 row, ok, 0.8 s | holds |
| 14 | four switches | run_quarto.R grid | path, breakable, rowkeep, colwidths (+ truncate, size) | holds |
| 15 | all 110 Typst runs in R, with the book's two | R | 110 grid typst + 2 q_book | holds |
| 16 | each combination in full and cut 300, at 3 sizes | run_quarto.R:63–65 | yes (kableExtra base only, stated) | holds |
| 17 | row 1: Quarto defaults, any path, 13 col 9 pt: 3.1–3.7 s | R, default colwidths | 3.7, 3.6, 3.1 (cwoff gt 3.9 outside) | holds (defaults scope) |
| 18 | row 1: pages 3, missing 0, stacked 112–114, header 1/1, split 0 | C | 3; 0; 114,114,112; 1/1; 0 | holds |
| 19 | row 1: past margin 38–124, overprinted 1,018–2,134 | C | 38,76,124; 1047,1018,2134 | holds |
| 20 | row gt brk 13: 3.9 s, 51, 0, 0, yes, 37, 134, 50 | R, C q_gt_brk | 3.9, 51, 0, 0, 33/33, 37, 134, 50 | holds |
| 21 | row gt brk keep 13: 3.7 s, 37, 0, 0, yes, 0, 93, 50 | R, C q_gt_brk_keep | 3.7, 37, 0, 0, 36/36, 0, 93, 50 | holds |
| 22 | row kable_html brk keep 13: 3.7 s, 37, 0,0, yes, 0, 177, 266 | R, C | 3.7, 37, 0, 0, 36/36, 0, 177, 266 | holds |
| 23 | row kable_md brk 13: "ids wrap" for missing/header/split | P, I | 120/120 ids whole; 67 non-id digits from squeezed numeric columns | **fails** |
| 24 | row kable_md brk 13: 3.2 s, 18, stacked 0, 192, 2,820 | R, C q_kable_md_brk | 3.2, 18, 0, 192, 2820 | holds |
| 25 | row gt brk 13 7 pt: 4.2 s, 35, 0,0, yes, 24, 19, 10 | R, C q_gt_f7_brk | 4.2, 35, 0, 0, 27/27, 24, 19, 10 | holds |
| 26 | row brk keep 13 7 pt: timeout in 5 of 6 | R | 5 of 6 full-comment (kable_md default ok) | holds |
| 27 | row gt/kable_html brk keep 9 col: 3.3–3.5 s | R, default colwidths | 3.5, 3.3 (cwoff 3.6, 3.4) | holds (defaults scope) |
| 28 | same row: 29 pages, 0, 0, yes, 0, 4, 0 | C | 29, 0, 0, 28/28, 0, 4, 0 (both paths) | holds |
| 29 | row kable_md cwoff brk keep 9: 3.0 s, 29, 0,0, yes, 0, 4, 0 | R, C | 3.0, 29, 0, 0, 28/28, 0, 4, 0 | holds |
| 30 | all 103 Typst PDFs: "Table 1:", xrefs, in LoT | C caption_num/xref_ok/in_lot; P text | 103/103 each; "Table 1: PSCIS" literal in 103/103 | holds |
| 31 | all 9 HTML pages (8 grid + book) numbered and resolved | C web rows | 9/9 caption_num and xref_ok | holds |
| 32 | all 36 unbreakable runs stack rows at the foot | C ids_stacked, !breakable | 36/36, stacked 109–114 | holds |
| 33 | pipe table image: 197380–197387 on own lines, then a band | I q_kable_md.pdf p2; P | unstacked ids 197380–197387; black band below | holds |
| 34 | gt and kable_html: 197380–197385 | P q_gt, q_kable_html | unstacked 197380–197385 each | holds |
| 35 | none of the 67 breakable printed runs stacks a row | C, P | 67 ok breakable; stacked 0 in all; ids whole in all | holds |
| 36 | 63 read 0 missing; other 4 ids wrap, cannot be counted | C, P | 63 by checker; all 67 have 120/120 ids; none wraps | **fails** (same as #23) |
| 37 | header on every table page in every gt and kable_html run | C header_pages vs table_pages | equal in all 68 ok gt/kable_html Typst runs (44 breakable) | holds |
| 38 | splits rows unless kept whole, up to 37 | C split_rows | max 37; keep runs 0 | holds |
| 39 | split row's cells carry on in place under the header | I q_gt_brk.pdf p4 | continuation cells under repeated header, in their columns | holds |
| 40 | kept whole, no readable run split a row | C split_rows, rowkeep | 0 in every readable keep run | holds |
| 41 | Pandoc writes 13 automatic columns | probe_typst_columns.R stopifnot on `columns: 13,` | passed (kable_html) | holds (kable_html measured) |
| 42 | breakable gt/kable_html 13 col 9 pt: 92–246 past, 50–266 overprinted | C | 92,93,95,134,175,177,179,246; 50, 266 | holds |
| 43 | other 12 columns take more than the text block; comment gets no width | probe; P auto.pdf | all 1,853 overflow words start at x 532 > text edge 527 | holds |
| 44 | its 1,853 word fragments print past the margin | probe (auto.pdf) | 1853 | holds |
| 45 | rows whole, 9 col: 3 or 4 words past | C | gt 4,4,3,3; kable_html 4,4,3,3; kable_md cwoff 4,3 | holds |
| 46 | up to 12 pt (gt) or 32 pt (kable_html) | P | gt max 12.0; kable_html/md cwoff max 32.0 | holds |
| 47 | split allowed, full comments: 5 words | C | 5, 5, 5 | holds |
| 48 | the fifth up to 16 pt and 38 pt | P | chris_culvert_id: 16.0 (gt), 38.0 (kable_html, md cwoff) | holds |
| 49 | pipe default widths 9 col breakable: 152–188 past, 666–1,852 overprinted | C | 188,188,152,152; 1850,1852,666,666 | holds |
| 50 | tbl-colwidths changed nothing for gt and kable_html | P | pdf_data identical in 34/34 cwoff/default pairs | holds |
| 51 | the comment gets 85% of the width (dash counts) | table.csv via knitr::kable(format = "pipe") | 1496 / 1754 = 85.3% | holds |
| 52 | with tbl-colwidths: false it prints like the other two | C | c9 identical to kable_html; 13 col 246/278 vs 246/266 | holds (approximate) |
| 53 | 5 of 6 full-comment 7 pt keep runs hung, none of the cut-300 | R | 5 timeouts; 0 cut300 timeouts | holds |
| 54 | hung .typ compiled alone ran past 120 s; without the rule 0.6 s | probe_typst_hang.R | timeout 121.1 s; ok 0.6 s | holds |
| 55 | at 9 pt, rows kept whole never hung | R | 0 timeouts among 9 pt keep runs | holds |
| 56 | book rendered to HTML | R q_book html | ok 3.3 s; C web/q_book.html caption and xref TRUE | holds |
| 57 | Quarto 1.9 (2026-03-24), bundled orange-book | external: release post, changelog | Mar 24, 2026; "bundles the orange-book extension" | holds |
| 58 | its release notes say a List of Tables is "coming soon" | external | not in release post or changelog; in the 2026-03-31 blog post | **fails** (attribution) |
| 59 | Quarto ignores `lot:` for Typst | not tested in a committed run | — | holds only as stated practice (runs used the raw outline) |
| 60 | Limits: one Quarto with Typst 0.13.0 and Pandoc 3.6.3 | R | one triple | holds |
| 61 | Limits: page images read for base and 9-column runs | process statement | — | not checkable (no record) |
| 62 | run_quarto.R header: HTML once per path and truncation, base size | run_quarto.R:71–77; R | 8 HTML rows: 4 paths x 2 | holds |
| 63 | run_book.R header: configuration "printed cleanly in the grid" | C q_kable_html_c9_brk_keep | 4 words past, up to 32 pt | **fails** |
| 64 | probe_typst_columns.R header: 12 columns too wide, comment no width, fragments all past margin | probe, P auto.pdf | 1853/1853 past, all at x 532 | holds |
| 65 | probe_typst_hang.R header: about three minutes; timeout then clean | probe | 60.6 + 121.1 + 0.6 s plus startup; timeout then ok | holds |
| 66 | check_outputs.R:130–133: readable 2–24 pieces, wrapped 232–295, "on the committed PDFs" | P (Typst PDFs it now reads) | readable Typst up to 31; "wrapped" 67 and 124, none wrapped | **fails** (scope) |
