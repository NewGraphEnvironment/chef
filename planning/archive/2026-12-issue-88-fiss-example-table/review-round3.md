# Code check, round 3 (#88)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). 25 other headings not read.
- code-check-r.md: Tests that silently do not run; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; `expect_message(expr, regexp)` checks only the FIRST condition; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; A `data-raw/` script must load the source tree, not the installed package; `kable()` with no `format` writes a pipe table; `read.delim()` quotes by default; CSV whitespace; One very long table cell hangs paged.js; A duplicate knitr chunk label fails the build. 126 not read.
- code-check-spatial.md: The BC WFS caps an un-paged `GetFeature` at 10,000 features; bcdata returns a column whose values are all missing as character; bcdata's error text does not carry a WFS failure's cause; A GDAL failure partway through `sf::st_read()` returns the rows read so far. 97 not read.
- code-check-shell.md: none (the diff has no shell). 77 not read.

## Mechanism

The shared assumption across all three rounds: that what `rows_split()` compares is the
data row as the build holds it. What it actually compares is the words that print **above the
first id on the next page**, which for a split row is only the fragment that crossed the page
(the bottom lines of its cells), checked against the next row's tokens and the header's. Each
round's guard checked a stand-in for "a split of this row would be seen":

- round 1: the in-memory frame instead of the CSV as read back (fixed);
- round 1b: exact repeats instead of rows the tokenizer cannot tell apart (fixed);
- round 2 (f018c26): the whole row's own words instead of the own words in the part of the row
  that moves. `rows_split_blind()` and `rows_split()` now share `split_tokens()`/`rows_tokens()`
  and the header set, so they agree on `only_prev`; but `rows_split()` then intersects
  `only_prev` with `above` (the fragment), a step `rows_split_blind()` does not model. The two
  agree only where the fragment carries one of the row's own words. A coverage guard that asks a
  narrower question than the check it covers.

A newline in a cell is a space in HTML (chf_kable.R notes this), so a comment is one flowing
paragraph and the fragment is its last wrapped line(s), plus any wrapped tail of the other cells.

| place | verdict |
|---|---|
| data-raw/testdata_fiss.R pick loop (lines ~66-86) and read-back `stopifnot` (~95-99) | holds for whole rows (0 blind, measured on the committed CSV); does not hold for fragments: 3 rows over 45 characters (19004, 19012, 19022) end in ~25 characters whose every token the next row also carries |
| tests/testthat/helper-render.R comment above `rows_split_blind()` | over-claims: "gives the rows with none, where a split cannot be seen" implies every other row's split is seen |
| helper `rows_split()` / `rows_split_blind()` tokenizer and header set | holds: one predicate now (`split_tokens`, `rows_tokens`, `split_tokens(names(tab))`), names produced the same way in the build (`shown_names`) and in `read_fiss()` |
| data-raw/vignette_paged.R `n_split != 0L` stop | inherits the fragment gap; the no-blind premise is asserted only in the build script, not beside this check (holds today: same file, 0 blind) |
| vignettes/chef.Rmd 78-79, "stops ... if any row splits across pages" | over-claims by the same gap |
| tests/testthat/test-testdata.R | holds for what it asserts (120 rows, 11 named columns, unique ids, no NA, 3 comments >= 600, width(11) < 589 < width(11.5), quiet at 9 px, warns at 12) |
| PSCIS tests using `rows_split()` (test-chf_kable.R 1145, 1651) | pre-existing and outside the diff: the PSCIS fixture has one whole-row-blind row (row 97, ids 197488 -> 197489, identical text, 6-character comment); a row that short cannot plausibly split. Not a finding |
| docs' numbers: NEWS (120, 11 columns), README alt ("eleven"), inst/testdata/README (1997 to 2001, three >= 600), chf_font "about 11 px", article (120 x 11, 11 pages, provenance `cols`) | hold: measured survey range 1997-08-16 to 2001-10-02; long comments 601, 713, 1391; width pinned by test-testdata.R |
| no comment/cell word equals a site id (would fool `ids_missing()` / `with_ids`) | holds (measured: none) |
| CSV bytes | holds: ASCII only, no CR, terminated |

## Findings

- **[severity: fragile]** data-raw/testdata_fiss.R:79-86 and :98, tests/testthat/helper-render.R:227-247, vignettes/chef.Rmd:78-79 — `rows_split_blind()` tests whether a row has *any* own word (versus the next row and the header), but `rows_split()` sees only the words of the row's fragment that lands above the first id on the next page. A split that moves only a row's last wrapped line is invisible whenever that line holds no own word. Measured on the committed CSV: 19004 -> 19006, 19012 -> 19016 and 19022 -> 19024 each end in "WATER: conductivity <10ms", whose tokens (water, conductivity, 10ms) the next row also carries; their own words sit earlier in the comment or in single-line cells (name, bed material, pattern) that stay above any break. So the build's "no blind row" guarantee, the helper comment, and the article's sentence that the script stops "if any row splits across pages" all hold only for splits that move a row-own word. Narrow, but it is the round-2 proxy one step further, and it fails toward pass. One option (not run here; check first that nothing but the repeated header prints in that band) removes the dependence on row content: in `rows_split()`, count a split when any token above `y1` (below the top margin) is not a header token, i.e. `setdiff(above, header_tokens)` non-empty, which also catches a split row's numbers and dates; then `rows_split_blind()` and the repick are not needed. If the row-word design stays, narrow the helper comment and the article sentence to what is checked.
  - **Rule:** code-check.md "A proxy is not the property"

index, diff and changed files read from file
