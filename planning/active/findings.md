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

## Errors Encountered

| Error | Resolution |
|-------|------------|
