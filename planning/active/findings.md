# Findings — Retest Quarto with Typst for the long table on Quarto 1.9 or later, as a book (#4)

## Issue context

## Question

Does a Quarto book (1.9 or later) render to Typst with the test table from #1 printed cleanly, and does Typst still hang with rows kept whole at 7 pt?

## Why

#3 tested Quarto 1.8.25 (Typst 0.13.0, Pandoc 3.6.3). On a single page, Typst never hung at 9 pt and lost no row once the table's figure could break. But Quarto 1.8.25 refuses Typst for a book project ("The typst format is not supported by book projects"), and the reports are books. Quarto 1.9 renders books to Typst through its bundled orange-book extension, and its release notes say a list of tables is coming. Each Quarto release ships its own Typst, so the 7 pt hang may also move. The results are in `research/table-engine.md`, "Quarto with Typst".

## Method

- [ ] Run `research/table-engine/run_book.R` with `QUARTO` pointing at Quarto 1.9 or later, and record the version.
- [ ] Run `run_quarto.R` again on that version; diff `checks_quarto.csv` against the 1.8.25 run.
- [ ] Check whether the book's own list of tables replaces the raw `#outline` stand-in.
- [ ] Re-run the 7 pt rows-kept-whole configurations; if any still hang, reduce one to a minimal Typst example.

## Done when

`research/table-engine.md` records the newer Quarto's results, and says whether Typst becomes chef's second print renderer.


## Order

Independent of the package code (`research/table-engine/` and `research/table-engine.md` only), so it runs in its own worktree beside #16 and #26. It needs Quarto 1.9 or later installed, which is a change to the machine and goes to the plan gate. Time renders only while nothing else on the machine prints through Chrome or Quarto (#13's probes, a full `devtools::test()`): contention for the CPU reads as slow renders and false timeouts. #12 waits on its answer.


## Plan-time measurements (2026-11-17)

Our machines keep one Quarto each: RStudio's bundled copy, versioned by the machine-setup scripts' RStudio pin. Measured from `rstudio/rstudio` `dependencies/common/install-quarto` at each release tag:

| RStudio | bundled Quarto |
|---|---|
| 2026.01.0+392 (the pin at plan time; this machine) | 1.8.25 |
| 2026.05.1+225 | 1.9.37 |
| 2026.08.2+200 | 1.9.38 |
| 2026.10.1+239 | 1.10.18 |
| 2026.11.0+203 (newest) | 1.10.19 |

Quarto 1.11 is the first to support `lot:` in Typst documents (quarto-cli changelog 1.11, `#14081` there), and no RStudio ships it yet. 1.9's changelog adds Typst book projects through the bundled orange-book extension (`#13954` there); 1.10's fixes orange-book's `list-of-table-title` template pipe rendering empty (`#14524` there).

## kableExtra under Typst, at source level (2026-11-17)

`src/resources/rmd/execute.R` is byte-identical at quarto-cli tags `v1.8.25` and `v1.10.19`. `is_html_prefered()` still honours `prefer-html: true` only for markdown outputs (and ipynb), so kableExtra's HTML dependency is still refused for Typst. The grid's `q_kableExtra` Typst row confirms it on the installed version.

## Typst tracker, before the hang retest (2026-11-17)

Searched `typst/typst` issues for a hang or infinite loop with unbreakable table cells (`breakable cell hang`, `table.cell breakable false`, `table hang`, `table infinite loop`, `breakable table`): no report matches. Nearest: `#8780` there (content with a relative height disappears in unbreakable rows), `#4560` there (slow compilation with many tables). Re-search with the minimal example's terms if the hang persists.

## orange-book's page (quarto-cli v1.10.19, read 2026-11-17)

Source: `src/resources/extension-subtrees/orange-book/_extensions/orange-book/` at tag `v1.10.19`.

- `typst-show.typ` calls `book.with()` with title, author, date, lang, colour, logo, `outline-depth`, `list-of-figure-title` (when `lof`), `list-of-table-title` (when `lot`) and `supplement-chapter`. It passes no paper size, margin or font size.
- orange-book 0.7.1's `book()` (`typst/packages/preview/orange-book/0.7.1/lib.typ:311`) defaults to `paper-size: "a4"`, `margin: (x: 3cm, bottom: 2.5cm, top: 3cm)`, `font-size: 10pt`, and sets the page inside its show rule (`:342-350`), after `page.typ`'s `set page`. So the book is A4 with 3 cm side margins, whatever `_quarto.yml` says. 3 cm is `check_outputs.R`'s `margin_pt` (30 mm); the A4 text block is 595 - 170 = 425 pt wide against letter's 442 pt.
- It draws a running header (`:351`) and sets `par(justify: true)` for body text (`:614`, `:620`), so justified text hyphenates.
- Its lists (`:606`, `:608`) target `figure.where(kind: image)` and `figure.where(kind: table)`. Quarto's tables are figures of kind `quarto-float-tbl` (`src/resources/filters/customnodes/floatreftarget.lua:1014`, `"quarto-float-" .. ref`), so its list of tables is expected to come out titled but empty for them. To confirm from `q_book_lotq`.

## Re-baseline of 1.8.25 under the changed checks (2026-11-17 22:18-22:19 UTC)

`check_outputs.R` on the 103 1.8.25 Typst PDFs and the 9 `q_*` web pages copied from the main checkout's gitignored `out/web/`. Compared column by column against the committed `checks_quarto.csv` by script:

- `header_pages` moved for 6 rows, all pipe tables at 9 columns and default widths: `q_kable_md_c9` 0 -> 1, `_c9_brk` 1 -> 17, `_c9_brk_keep` 0 -> 17, `_cut300_c9` 0 -> 1, `_cut300_c9_brk` 0 -> 16, `_cut300_c9_brk_keep` 0 -> 16. Page 3 of `q_kable_md_c9_brk_keep.pdf`, rendered at 80 dpi, shows the header repeated, overprinted and hyphenated ("stream cross- ing id"). The zeros were the check, not the PDF (review G3).
- No other existing column moved. `overflow_table_words` (new) equals `overflow_words` in 83 of 103 PDFs.
- G5 disproved: page 1 of `q_gt_c9_brk_keep.pdf` reads "List of Tables Table 1 PSCIS stream crossing ..." for the list's entry and "Table 1: PSCIS stream crossing ..." for the caption, so the colon form matches the caption alone. `caption_num` is unchanged.

`checks.csv` came out with 12 more rows and none changed: 6 kableExtra PDFs and 6 web pages (`kableExtra_c10`, `_cut300_c10`, `_f10_c12`, `_cut300_f10_c12`, `_f11_c11`, `_cut300_f11_c11`) that #10 committed (49fe09d) after `checks.csv` was last written (16f01eb). That is outside #4, so `checks.csv` was restored with `git checkout`; the byte-identity check for Phase 2 is "no existing row changes".

## First renders on 1.10.19 (2026-11-17 23:48-23:55 UTC)

Installed: RStudio 2026.11.0+203, bundled Quarto 1.10.19, Typst 0.15.1 (9dfd3a08), Pandoc 3.10. `$QUARTO` unset. Load average 10 on 10 cores from desktop apps (Word, Google Earth, Chrome, two Claude sessions); no Quarto, Typst, R or headless Chrome running.

Two defects, neither reported in `quarto-dev/quarto-cli`, `rstudio/rstudio` or `quarto-ext/orange-book` (searched: `deno.lock package.json`, `juice failed lockfile`, `juice Operation not permitted`, `orange-book author`, `expected content, found array author`):

1. **A Typst book with no author does not compile.** `error: expected content, found array` at `@preview/orange-book:0.7.1/lib.typ:584:48` (`#text(size: title-main-3, weight: "bold", author)`): `book()` defaults `author: ()`, and `typst-show.typ` passes `author` only when the book has one. Both book renders failed this way; with `author: "chef"` in `book/_quarto.yml` the book compiles.
2. **`juice` cannot run from RStudio's bundled Quarto, so HTML tables reach Typst without their CSS.** For Typst output, Quarto inlines each raw HTML table's `<style>` CSS with `quarto run share/scripts/juice.ts` (`src/resources/filters/normalize/astpipeline.lua:47-82, 110`, v1.10.19). Deno finds RStudio's own `package.json` in `/Applications/RStudio.app/Contents/Resources/app/`, above the script, and tries to write `deno.lock` beside it: `Failed writing lockfile ... Operation not permitted (os error 1)`. The app is `root:admin` (the machine-setup scripts install it with `sudo cp -R`). Quarto logs `(E) Running juice failed`, keeps the un-inlined HTML (`:70-72`) and the render exits 0. Reproduced on `juice.ts` alone, outside the sandbox: it fails by default, and with `DENO_NO_PACKAGE_JSON=1` it inlines (`<td style="color: red;">`). It affects gt (its styles are in a `<style>` block); `kable_html` carries no CSS. 1.8.25 ran the same `juice` step (`astpipeline.lua` at v1.8.25), and it failed the same way there: four 1.8.25 timeout rows in `results_quarto.csv` at 638d1d7 carry the same `deno.lock` message (code-check round 1 found this; an earlier line here said it could no longer be checked). So the 1.8.25 gt runs printed without their CSS too.

## With juice running, Quarto drops a large HTML table (2026-11-18 00:00-00:20 UTC)

Owner chose (2026-11-17): run the grid with `DENO_NO_PACKAGE_JSON=1` so juice runs, plus gt's base cases as-is. The first book render under it printed an empty figure: 9 pages, no crossing id, `#figure([\n], ...)` in the kept `.typ`, and Quarto's warning `Unable to parse table from raw html block: skipping.` (`share/filters/main.lua:9929`, the `#tableDoc.blocks ~= 1` branch), exit 0. The same book with juice failing printed all 120 ids on 38 pages.

Traced by hand, in scratch:

- juice on the book's 9-column `kable_html` table (67,125 bytes, all ASCII) returns 65,966 bytes. The output matches the input up to byte 64,376, then resumes at input byte 65,536: the 1,159 bytes before the 64 KiB mark are gone, inside a long comment cell. Quarto's preprocessing then yields 3,514 blocks from `pandoc.read(..., "html+raw_html")` instead of one Table, so the table is skipped.
- Not `quarto run`: a script printing 50, 70 and 200 KB through `quarto run` delivered every byte, to a file and to a pipe.
- Minimal case: a one-column table of short rows passes at 43, 49 and 87 KB. With one long cell placed to straddle byte 65,536, juice drops 2,511 bytes for a 5,000-character cell; cells of 500 and 2,000 characters, and a 5,000-character cell ending before the boundary, pass intact.

So on 1.10.19, with juice running as designed, a raw HTML table whose long cell crosses 64 KiB of HTML is dropped from the Typst output with only a warning. With juice failing, as under RStudio's bundled Quarto on our machines, the table survives without its CSS. The full-comment HTML tables in the grid are well past 64 KiB.

## The 1.10.19 grid and book (2026-11-18 00:00-00:12 UTC)

Grid 00:00:36-00:08:17 UTC (`results_quarto.csv`), book after it, then six juice-on spot stems, `check_outputs.R` and `compare_quarto.R 638d1d7` (against the 1.8.25 re-baseline). Every row reads Quarto 1.10.19, Typst 0.15.1 (9dfd3a08), Pandoc 3.10. All 110 printed Typst PDFs are newer than the start; no failed row left a PDF; no PDF on disk predates the run. `checks.csv` again gained #10's 12 rows and lost none; restored.

**What moved from 1.8.25** (by script; everything not listed is unchanged except `words_overlap`, by one word in 20 runs; the count of pages carrying an id fell 26 -> 25 in the four full-comment 9-column split runs of gt and `kable_html` because one more page holds only a split row's continuation, not because the PDFs changed (33 pages before and after; code-check round 2)):

- The five 7 pt rows-kept-whole runs that timed out (`q_gt_f7_brk_keep`, `_cwoff`, `q_kable_html_f7_brk_keep`, `_cwoff`, `q_kable_md_f7_brk_keep_cwoff`) print: 30 pages, 0 rows missing, stacked or split, a header on all 29 table pages; 17 words past the margin for gt, 25 for the other two. Each also runs long rows past the page foot (below).
- 9 columns with rows allowed to split (gt, `kable_html`, both width settings): table pages 26 -> 25, split rows 19 -> 23; with comments cut to 300, 11 -> 13. The pipe table at `tbl-colwidths: false`: 19 -> 20 and 11 -> 14; `q_kable_md_cut300_brk` 0 -> 1.
- kableExtra is still refused for Typst ("Functions that produce HTML output found in document targeting typst output").
- Every gt and `kable_html` Typst row logs "juice failed".

**The hang is gone.** `probe_typst_hang.R` on 1.10.19: the render 4.1 s, the kept `.typ` compiled with `table.cell(breakable: false)` in 0.5 s, without it 0.6 s (00:11:57-00:12:02 UTC).

**The book** (`q_book`, `kable_html`, 9 columns at 9 pt, breakable figure, rows kept whole, A4): 35 pages, 0 rows missing, stacked or split, a header on all 26 table pages, numbered caption ("Table 1.1"), both cross-references resolved, 0 words overprinted. 7 words past the right margin, all unbreakable: "Weyrhauser" 33.8 pt, "forspawn-" 25.8, "16603287)" 25.8, "16603267)" 23.8, "salmonids." 14.8, "salmonids" 10.8, "(40-120mm" 21.8. The same words in the letter grid run 4-12 pt past for gt and 13-32 pt for `kable_html`. Page 10, at 70 dpi: header repeated, rows whole, running header above the table. Correction (code-check round 2): the book also runs long rows past the page foot; see "Kept whole, long rows are cut off" below.

**List of tables.** `q_book`: the raw outline prints a "List of Tables" page (7) with the entry and page number, in orange-book's heading style. `q_book_lotq` (no raw outline, `lot: true`, which reached `book.with()` as `list-of-table-title`): page 5 carries the title "List of Tables" and nothing under it (image at 50 dpi), as orange-book's list targets `figure.where(kind: table)`.

**juice-on spots** (`_juice` stems): `q_kable_html_c9_brk_keep_juice` printed 1 page with all 120 rows missing (the table dropped); `q_gt_c9_brk_keep_juice` 31 pages with 1 row missing; the four unbreakable base stems stacked rows as without juice (114), so their page count cannot show a drop.

## Kept whole, long rows are cut off at the page foot (code-check round 2, 2026-11-18)

Round 2's reviewer read page 33 of `q_book.pdf`: row 199278's 1,495-character comment runs past the page number to the paper's edge, and the rest of it is on no page. Confirmed by image (60 dpi) and by text. None of the checks could see it: `ids_missing` counts ids, and the cut row keeps its id; `overflow_words` checks the sides only; `split_rows` looks on the next page.

- `check_outputs.R` gains `words_below` (words below the bottom margin, page numbers aside; 2.5 cm for the book). It reads 79-104 in the full-comment kept-whole runs with a narrow comment column, 95 in the 13-column kept-whole runs cut to 300, 49 in the book, and 0 in all 36 runs where rows may split. It also counts a row that only spills into the margin.
- A per-row "rows_cut" column (each comment's unique last word looked for in the text) was tried and dropped: it read above 0 in 31 of the 36 split runs, up to 10, so it counted hyphenation noise, not loss.
- `probe_tall_rows.R`'s first form (the ten comments over 400 characters, each comment's unique last word) undercounted: the word could sit before the cut, and its twin control asked the same question as the test (code-check round 3). Rewritten: on each page with text below the margin, the row at the foot (lowest id); its ending (20 letters and digits, lengthened until no other comment contains it) looked for in the PDF's words by line with page numbers left out; the same in the split twin as control. Result, agreeing with round 3's independent reading of each row's last printed words: 6 rows lose their end at 9 columns (125179, 57690, 57681, 198692, 199278, 204365), 7 at 7 pt (plus 57696), 13 at 13 columns (the ten long ones and 125175, 125403, 125253 of 329-350 characters), 9 at 13 columns cut to 300, 6 in the book. Rows whose split twin breaks across a repeated header cannot be confirmed by the control and are reported apart (204365 at 9 columns for gt and `kable_html`, 125403 and 197485 at 13 columns). Two dead ends on the way: page numbers interleaved by `pdf_text()` broke the match (rebuilt from word boxes), and a common ending ("suitable for spawning") was found in other rows (lengthened until unique).
- 1.8.25 (PDFs at 638d1d7): `q_gt_c9_brk_keep` and `q_kable_html_c9_brk_keep` 79 words below, `q_gt_brk_keep` 104, `q_gt_c9_brk` and `q_kable_html_cut300_c9_brk_keep` 0. #3's "lost no row" for the kept-whole runs was wrong too.
- Round 2 also found `overflow_table_words` counted only pages with an id, so a split row's continuation page fell out; it now counts the table's span (first id page to the page after the last), and equals `overflow_words` in the 9-column split runs.

## Code-check round 4: the enumeration (2026-11-18)

Round 4 enumerated 77 quantified claims in the Typst section, the answer, the limits and the script comments, each against its producer; every number held, the results table cell by cell, and the rows-cut counts were confirmed by a second question (how far each comment prints on its own page). Its five findings were labels and provenance, fixed in the commit after `review-round4.md`:

- `probe_tall_rows.R` called a twin miss "the probe's miss", which mislabelled 7 real cuts (a split twin's ending can straddle a page break under the repeated header, which cannot happen in the kept-whole run). It now reports `end_missing` (6, 7, 13, 9, 6, the write-up's counts) and the twin's finds as information only.
- The comparison sentence named checks it did not use: `compare_quarto.R 638d1d7` compares against the checks as re-run at 638d1d7, before the table-span overflow and words below the page; the span overflow reads differently in 20 runs for that reason.
- The juice cut had no committed producer. `probe_juice_cut.R` now runs juice alone on five inputs with its output written to a file and read through a pipe (2026-11-18): to a file, the book's table comes back 1,159 bytes short (gap ending at byte 65,536) and a 5,000-character cell across byte 65,536 2,511 short, while a 2,000-character cell there, the cell ending before it and 87 KB of short rows come through whole; through a `processx` pipe, every input loses about 40,000 bytes. So the loss depends on how juice's output is read, and the cell-length story in the upstream draft is not the mechanism.
- The book's 7 past-margin words: 4 also cross the margin in the letter grid, 3 only on A4.
- The headline's "with every row" rested on the id standing for the row; it now says six rows lost their end.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `expected content, found array` compiling the Typst book | orange-book needs an author; `author: "chef"` in `book/_quarto.yml` |
| `Failed writing lockfile ... deno.lock` (juice) | Deno reads RStudio's `package.json`; `DENO_NO_PACKAGE_JSON=1` lets it run (decision pending) |
| `checks.csv` not byte-identical after `check_outputs.R` | #10's six PDFs were never counted in it; restored with `git checkout`, and the check is now that no existing row changes |
