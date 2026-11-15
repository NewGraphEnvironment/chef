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

- [ ] `research/table-engine/probe_table_width.R`: render #1's plain-layout kableExtra configurations
      (13 columns at 12 px, which hung; 9 columns at 12 px, 13 columns at 9 px, 9 px with rows kept
      whole, `fpr_kable(scroll = FALSE)`, which printed; comments full and cut to 300) to
      `pagedown::html_paged` with #1's page CSS, with no print. Open each in Chrome (chromote) and
      read the table's min-content width and each column's, plus the cell padding and borders
- [ ] Write `results_table_width.csv`; check that the measured width is above 589 px for every
      configuration that hung and at or below it for every one that printed. If it is not, stop and
      report: the inference in #1 is then wrong and the measure must be rethought before any code

## Phase 2: An estimate R can make before printing

- [ ] For each column: the widest unbreakable word over its cells and header, as kable wrote them
      (read from the kable HTML with xml2, so `digits`, `col.names` and `escape` are honoured),
      measured with Helvetica metrics at the table's type size via `grDevices::pdf(NULL)` +
      `strwidth()` (base R, the same on every machine), plus the per-cell padding and border from
      Phase 1; a `col_width_min` column counts at least `width_min`
- [ ] Add the estimate beside Chrome's in `results_table_width.csv`; it must put every hung
      configuration above 589 px and every printed one at or below, and the error against Chrome
      is recorded. Settle in the CSV how hyphens are treated (Chrome may break after `-`)

## Phase 3: Tests first (`tests/testthat/test-chf_kable.R`)

- [ ] In paged output, the bundled 120-row table with 13 columns at 12 px warns, naming the
      caption and both widths, and its table carries `chf-kable-wrap`
- [ ] 9 columns at 12 px, and 13 columns at 9 px, are quiet and carry no `chf-kable-wrap`
- [ ] Web and Shiny never warn or add the class
- [ ] `chef.width_paged` moves the threshold; a value that is not one positive number errors
- [ ] The caller's graphics device is the current one afterwards (`dev.cur()` unchanged)
- [ ] The stylesheet carries the `.chf-kable-wrap` rule
- [ ] Print test (`skip_without_print()`): the 13-column 12 px table, which hung in #1, now prints
      through `render_chf_kable()` to a PDF with pages, and with a warning

## Phase 4: Implement

- [ ] Internal helper in `R/chf_kable.R` returning the estimated narrowest width in px; `chf_kable()`
      calls it in paged output only, compares with `getOption("chef.width_paged", 589)`, and on
      excess raises `warning()` and adds the `chf-kable-wrap` class beside `chf-kable`
- [ ] `inst/css/chf_kable.css`: `.chf-kable-wrap th, .chf-kable-wrap td { overflow-wrap: anywhere; }`
- [ ] `xml2` from Suggests to Imports (already a kableExtra import, so nothing new is installed)
- [ ] Roxygen: replace the "too wide" Limits bullet with the check, the fallback and
      `chef.width_paged`; `devtools::document()`; lintr clean

## Phase 5: Record

- [ ] `research/table-engine.md`: a *Revised 2026-11-…(#10)* entry under chf_kable's Width bullet
      and under answer item 3 (the inference measured or corrected), header Verified/Issues/
      Produced-by updated with the probe and CSV
- [ ] `NEWS.md` line for the warning, the fallback and the option

## Validation

- [ ] Tests pass (`devtools::test()`, with the print tests run locally where Chrome is)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: Chrome's measured width against the hang/print outcome from #1
(Phase 1); the R estimate against Chrome per configuration (Phase 2); the warning on exactly the
configurations that hung, verified by tests on the bundled table (Phase 3); and the formerly
hanging table printing with the fallback (print test).

Out of scope: the fixed-layout + rows-whole hang (#1 Limits; a fixed layout cannot be too wide)
and the tall-row hang (#13).
