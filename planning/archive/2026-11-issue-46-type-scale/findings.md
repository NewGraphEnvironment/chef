# Findings — A readable type scale for chf_kable() tables in the paged PDF (#46)

## Issue context

**If we do this:** a `chf_kable()` table in the paged PDF reads at a size chosen for reading, under a caption sized below the report's headings, from defaults chef ships. **If we never do:** chef's defaults keep the sizes it took over from the reports it replaces: table text under 7 pt, under a caption as large as a chapter heading.

## What the paged PDF prints today

Measured from a rendered pagedown report built from the template these reports share (pdftotext word boxes, which scale as 1.6 times the point size across all three sizes below), and confirmed in its code:

| element | size | set by |
|---|---|---|
| body text | Helvetica 10 pt, line height 1.3 | the report's stylesheet; the line height is pagedown's default |
| headings | 12 pt (level 1), 11 pt (level 2) | the report's stylesheet |
| table text | 6.75 pt | a font size of 9, which kableExtra writes as 9 px; `chf_font()`'s paged default copies it |
| table caption | 12 pt | kableExtra 1.4.0 writes `<caption style="font-size: initial !important;">`, which resets it to the browser's 16 px |

An inline `!important` beats any rule in the report's stylesheet, so a report cannot size a `chf_kable()` caption, and shrinking a table's type (`chef.font_paged`) leaves its caption at 16 px. `chf_caption()` writes its own HTML and does not take that override, so the two kinds of table caption differ in size today.

## Plan

1. **Compare candidates side by side.** Render the test table (`inst/testdata/pscis_assessments.csv`) in a book with 10 pt body text, under two or three candidate scales. Each scale sets table text, caption size and weight, and line height. Put the pages side by side as PNGs from a committed script under `research/table-engine/`.
2. **The owner picks one at the plan gate.**
3. **chef ships it:**
   - the chosen `chef.font_paged` default in `chf_font()`;
   - the caption's size and weight set by chef's stylesheet, with kableExtra's inline `font-size: initial !important` removed in `chf_kable()` (chef already rewrites the kable's HTML);
   - the chosen line height through `chef.line_height` (#45);
   - the height estimate's caption size (`R/chf_kable.R:686`, fixed at 16 px) following the new caption size.
4. `?chf_font` states the scale and why, and NEWS says the defaults changed.

## Not yet known

- Whether the web book's theme sets a caption size that kableExtra's override is hiding there too, and whether the web output should take the same caption rule.
- Whether to describe the caption override to kableExtra (a fork issue first), if a `font_size` that leaves the caption alone would help their other users.

## Done when

- [ ] The comparison PNGs are committed with the script that made them, and the chosen scale is recorded in `research/table-engine.md`.
- [ ] In a rendered test book, the PDF's word boxes show the table text and caption at the chosen sizes, checked in a test.
- [ ] A report's stylesheet rule on `caption` changes a `chf_kable()` caption's size, checked in a test.

## Order

After #45, which supplies the line-height option, and so after #41.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Phase 1: the candidate scales, printed (2026-11-21)

`research/table-engine/probe_type_scale.R`; numbers in `results_type_scale.csv` and
`results_type_scale_web.csv`, pictures in `out/type_scale/`.

- **Word boxes**: `pdftotext -bbox` box height is the point size exactly (9.997, 12.000, 6.750 for
  10 pt, 16 px, 9 px in Chrome's PDF). The issue's "1.6 × pt" was from another reader;
  `pdftools::pdf_data()` rounds heights to whole numbers (9, 11, 6), too coarse. Each scale
  printed at exactly the sizes set: today 6.75 pt table / 12 pt caption; A 7.5 / 9; B 8.25 / 9;
  C 9 / 10; body 10 in all.
- **The 13-column test table fits only up to about 9.75 px.** chef's width estimate (min-content
  of header with widest row): 545 px at 9, 572 at 9.5, 586 at 9.75, 600 at 10, 654 at 11, 709 at
  12, of the 589 px text block. The 9-column cut needs 395-514 px, fitting at every candidate.
  So A, B and C all mark the 13-column table `chf-kable-wrap`: words break mid-word
  ("Structur/e", "crossi/ng id") on every page.
- **Wrap plus long rows prints columns one letter wide.** Under B (page 14) the last rows of the
  13-column table, with long comments, printed with every column but the comment one or two
  characters wide. `overflow-wrap: anywhere` makes each column's min-content one character, and
  paged.js lays out each page's rows on their own, so a page of a few long-comment rows gives the
  comment all the width. It is #10's wrap rule, not the scale, though a larger scale is what
  brings it on. To be filed as its own issue.
- **Web**: bookdown::gitbook sets no caption size. With kableExtra's inline size removed, the
  caption inherits the table's 11 px (body 16 px); with it, 16 px. So on the web, removing the
  override without a chef rule shrinks the caption below the table's own text size.
- Page count of the 13-column table: today 14 pages, A 9, B 12, C 14. A is shorter because
  wrapping narrows the columns, not because the type is smaller.

## Phase 2: guards proved by mutation (2026-11-21 01:03 UTC)

Each mutation in a detached worktree of dd427b3, `test-chf_kable.R` run whole; tests that went red:

| mutation | red |
|---|---|
| M1 caption rule's size and weight removed from the CSS | CSS/type consistency; PDF caption 9 pt bold |
| M2 kableExtra's override kept (regex never matches) | paged class/no override; PDF caption 9 pt bold; report caption rule wins |
| M3 cells' line height removed from the CSS | CSS/type consistency; body line height does not reach cells |
| M4 `chf_kable_type()` caption px 12 -> 16 | lifted caption pieces; CSS/type consistency |

Full suite after Phase 3: 146 blocks, 0 failed, 0 errors, 1 skip (Linux-only temp-dir test).
`lintr::lint_package()` 0 lints. `pkgdown::check_pkgdown()` stops on `_pkgdown.yml` having no
`url`, pre-existing (no Pages site while private); this branch adds no export.
