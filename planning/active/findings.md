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
2. **`juice` cannot run from RStudio's bundled Quarto, so HTML tables reach Typst without their CSS.** For Typst output, Quarto inlines each raw HTML table's `<style>` CSS with `quarto run share/scripts/juice.ts` (`src/resources/filters/normalize/astpipeline.lua:47-82, 110`, v1.10.19). Deno finds RStudio's own `package.json` in `/Applications/RStudio.app/Contents/Resources/app/`, above the script, and tries to write `deno.lock` beside it: `Failed writing lockfile ... Operation not permitted (os error 1)`. The app is `root:admin` (kdot installs it with `sudo cp -R`). Quarto logs `(E) Running juice failed`, keeps the un-inlined HTML (`:70-72`) and the render exits 0. Reproduced on `juice.ts` alone, outside the sandbox: it fails by default, and with `DENO_NO_PACKAGE_JSON=1` it inlines (`<td style="color: red;">`). It affects gt (its styles are in a `<style>` block); `kable_html` carries no CSS. 1.8.25 ran the same `juice` step (`astpipeline.lua` at v1.8.25), so whether the 1.8.25 gt runs had their CSS depends on how that install was owned, which can no longer be checked.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `expected content, found array` compiling the Typst book | orange-book needs an author; `author: "chef"` in `book/_quarto.yml` |
| `Failed writing lockfile ... deno.lock` (juice) | Deno reads RStudio's `package.json`; `DENO_NO_PACKAGE_JSON=1` lets it run (decision pending) |
| `checks.csv` not byte-identical after `check_outputs.R` | #10's six PDFs were never counted in it; restored with `git checkout`, and the check is now that no existing row changes |
