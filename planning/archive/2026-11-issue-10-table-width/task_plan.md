# Task: Warn in chf_kable() when a table is too wide for the paged PDF (#10)

How can `chf_kable()` tell, before printing, that a table is likely too wide for the paged PDF's
text block, and what should it do then?

In #1 the 13-column test table at 9 pt hung `chrome_print()` until it timed out, in kableExtra
and flextable; with fewer columns or smaller type it printed. That a table wider than the page
triggers the hang is inferred, not measured, and Typst (#3) showed the same table does not fit
there either. No measure of "likely too wide" was tested.

**Done when** `chf_kable()` warns on the configurations that hung and stays quiet on those that
printed, and `research/table-engine.md` records the measure.

Branch cut from `origin/scaffold`, the integration branch (CLAUDE.md); the PR goes into
`scaffold`, and #10 is closed by hand after the merge.

## Context from planning

A quick estimate during planning, with R's Helvetica metrics (`grDevices::pdf(NULL)` +
`strwidth()`), summed each column's longest word, headers included: 735 px for the configuration
that hung (13 columns, 12 px), 570 px (9 columns, 12 px) and 490 px (13 columns, 9 px) for two
that printed, against a text width of 589 px (letter, 30 mm margins). Words alone separate them;
cell padding is unknown and could reverse the 570 case, so Chrome measures the real width first.

## Decided at the gate (owner, 2026-11-15)

- **Response:** in the paged PDF, a table estimated too wide gets a `warning()` naming the table
  and both widths, and **that table alone** gets `overflow-wrap: anywhere`, so the PDF builds and
  the broken words show. (#1: kableExtra at 12 px, 13 columns, any word may break, rows kept
  whole, printed in 4.0 s.) Web and Shiny: no check.
- **Text width:** `options(chef.width_paged = <px>)`, set once like `chef.font_paged`; unset it is
  589 px (8.5 in − 2 × 30 mm at 96 px/in).
- No new `chf_kable()` argument; `fpr_kable()`'s argument list stays as is.

## Phase 1: Measure the narrowest width in Chrome

- [x] `research/table-engine/probe_table_width.R`: render #1's plain-layout kableExtra configurations
      (13 columns at 12 px, which hung; 9 columns at 12 px, 13 columns at 9 px, 9 px with rows kept
      whole, `fpr_kable(scroll = FALSE)`, which printed; comments full and cut to 300) to
      `pagedown::html_paged` with #1's page CSS, with no print. Open each in Chrome (chromote) and
      read the table's min-content width and each column's, plus the cell padding and borders
- [x] Write `results_table_width.csv`; check that the measured width is above 589 px for every
      configuration that hung and at or below it for every one that printed. If it is not, stop and
      report: the inference in #1 is then wrong and the measure must be rethought before any code

## Phase 2: An estimate R can make before printing

- [x] For each column: the widest unbreakable word over its cells and header, as kable wrote them
      (read from the kable HTML with xml2, so `digits`, `col.names` and `escape` are honoured),
      measured with Helvetica metrics at the table's type size via `grDevices::pdf(NULL)` +
      `strwidth()` (base R, the same on every machine), plus the per-cell padding and border from
      Phase 1; a `col_width_min` column counts at least `width_min`
- [x] Add the estimate beside Chrome's in `results_table_width.csv`; it must put every hung
      configuration above 589 px and every printed one at or below, and the error against Chrome
      is recorded. Settle in the CSV how hyphens are treated (Chrome may break after `-`)
- [x] *(review B1, O1, AC1)* Compare the break rule per column against Chrome: the regex (white
      space, a hyphen before a letter, pandoc's abbreviations) and ICU's line breaker
      (`stringi::stri_split_boundaries(type = "line")`); keep the closer, and record the largest
      per-configuration error against Chrome
- [x] *(review G4)* Add a `col_width_min` configuration to the probe, so the floor is measured
- [x] *(review A1)* Bracket the hang: print with `run_engines.R` at widths just over 589 px
      (`kableExtra ncol=10`, `ncol=11`, `font=10`), and record whether each hangs

- [x] *(measured, not in the approved plan)* The bracket prints disproved the whole table's
      width as the measure; `probe_wide_row.R` tested one row too wide under a header that fits.
      The check uses the header with the widest row (`findings.md`, "The wide row")

## Phase 3: Tests first (`tests/testthat/test-chf_kable.R`)

- [x] In paged output, the bundled 120-row table with 13 columns at 12 px warns, naming the
      caption and both widths, and its table carries `chf-kable-wrap`
- [x] 9 columns at 12 px, and 13 columns at 9 px, are quiet and carry no `chf-kable-wrap`
- [x] Web and Shiny never warn or add the class
- [x] `chef.width_paged` moves the threshold; a value that is not one positive number errors
- [x] The caller's graphics device is the current one afterwards (`dev.cur()` unchanged)
- [x] The stylesheet carries the `.chf-kable-wrap` rule
- [x] Print test (`skip_without_print()`): the 13-column 12 px table, which hung in #1, now prints
      through `render_chf_kable()` to a PDF with pages, and with a warning
- [x] *(review B4)* A table that is not HTML (`format = "latex"`, a pipe table in a LaTeX knit)
      is never measured and never warns; a pipe table in an HTML knit is measured
- [x] *(review G5)* `font` as `"12px"` and `"9pt"` is measured; `NULL` reads as 13.33 px; `"0.8em"`
      and `"small"` skip the check
- [x] *(review G8, G9)* `<br>` under `escape = FALSE` is a break; a character outside Latin-1 does
      not narrow the table; a table with no caption still gets a warning; `chef.width_paged` is
      validated in paged output only
- [x] *(review G7)* With no device open none is left open; with a device other than the last
      current, it stays current
- [x] *(review O2, AC2)* The existing default print test (13 columns, 9 px, 574 px estimated)
      shows no warning text and no `chf-kable-wrap`; the cut-to-300 tables are tested too; the print
      test asserts on the PDF and sets `chef.font_paged = 12` with withr (review G6)

## Phase 4: Implement

- [x] Internal helper in `R/chf_kable.R` returning the estimated narrowest width in px; `chf_kable()`
      calls it in paged output only, compares with `getOption("chef.width_paged", 589)`, and on
      excess raises `warning()` and adds the `chf-kable-wrap` class beside `chf-kable`
      (*as built:* it compares the header with the widest row, and marks every `<table>` tag,
      since kable writes a caption of several pieces as nested tables)
- [x] `inst/css/chf_kable.css`: `.chf-kable-wrap th, .chf-kable-wrap td { overflow-wrap: anywhere; }`
- [x] `xml2` from Suggests to Imports (already a kableExtra import, so nothing new is installed);
      `stringi` too if Phase 2 keeps ICU (review O3)
- [x] Roxygen: replace the "too wide" Limits bullet with the check, the fallback and
      `chef.width_paged`; `devtools::document()`; lintr clean
- [x] *(review G2, G6, G10, G11)* The roxygen states what the check assumes (Helvetica, the
      browser's cell padding, no `lang` hyphenation) and that the warning goes where knitr sends
      warnings, so `warning = FALSE` hides it while the broken words still show

## Phase 5: Record

- [x] `research/table-engine.md`: a *Revised 2026-11-…(#10)* entry under chf_kable's Width bullet
      and under answer item 3 (the inference measured or corrected), header Verified/Issues/
      Produced-by updated with the probe and CSV
- [x] `NEWS.md` line for the warning, the fallback and the option

## Validation

- [x] Tests pass (`devtools::test()`, with the print tests run locally where Chrome is)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: Chrome's measured width against the hang/print outcome from #1
(Phase 1); the R estimate against Chrome per configuration (Phase 2); the warning on exactly the
configurations that hung, verified by tests on the bundled table (Phase 3); and the formerly
hanging table printing with the fallback (print test).

Out of scope: the fixed-layout + rows-whole hang (#1 Limits; a fixed layout cannot be too wide)
and the tall-row hang (#13).
