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
