# Task: chf_dt(): the interactive table on DT, replacing my_dt_table() (#8)

`chf_dt()` is the interactive table for the web book and Shiny, on DT. It replaces `my_dt_table()` from staticimports; the copy that `staticimports::import()` puts in each report becomes a call to it, with the once-per-session warning in the copy.

```r
chf_dt(dat, cols_freeze_left = 3, page_length = 10, col_align = "dt-center", font_size = "11px", ...)
```

## Context

Reports build their web book and Shiny tables with `my_dt_table()`, which
`staticimports::import()` copies into each report's `scripts/staticimports.R`. chef takes it
over as `chf_dt()` so the interactive table lives in one package, next to `chf_kable()`. The
canonical copy (`staticimports/inst/staticexports/ng_reporting.R`) matches the copies in the
reports line for line. In the reports, `...` carries `escape = FALSE`, and the other calls set
only `cols_freeze_left` (0 or 1) and `page_length`.

What `my_dt_table()` does, and `chf_dt()` keeps:
`DT::datatable(dat, ..., class = "cell-border stripe", filter = "top", extensions = c("Buttons",
"FixedColumns", "ColReorder"), rownames = FALSE, options = list(scrollX, columnDefs className =
col_align on "_all", pageLength, dom = "lrtipB", buttons = excel/csv, fixedColumns leftColumns,
lengthMenu 5/10/25/50/All, colReorder, initComplete JS setting the container's font-size))`.
`style_input` is dropped because the body never reads it.

## Decided at the gate

- **`font_size = chf_font()`**: the owner decided this on 2026-11-13, in place of the agreed
  `"11px"`. A number reads as pixels, so 11 becomes `"11px"`, and a CSS string such as `"11px"`
  passes through. The output is unchanged unless a report sets `chef.font_web`.
- **The staticimports forwarder waits for chef to go public**, as #15 does for fpr:
  staticimports is public, and a public issue cannot point to a private repo or need a
  package its users cannot install. It goes in a new chef tracking issue, and #8's third
  "Done when" box points to it. That issue also covers the `my_tab_caption()` forwarder
  (#9), because both copies live in the same staticimports file.
- Arguments that `chf_dt()` sets itself (`options`, `filter`, `class`, `extensions`,
  `rownames`) cannot also be passed in `...`. That is `my_dt_table()`'s behaviour, and R's own
  "matched by multiple actual arguments" error names the argument. Documented, not wrapped.
- In the paged PDF a DT table prints only its first page of rows. That is documented, with
  `chf_kable()` named as the table for print. There is no output check, because the reports
  already put their DT chunks behind `eval = chf_output() != "paged"`.

## Phase 1: Tests first

- [x] `tests/testthat/test-chf_dt.R`:
  - the arguments are `my_dt_table()`'s, by name and in order, less `style_input`
  - defaults: a `datatables` htmlwidget with `filter = "top"`, no row names, the three
    extensions, `pageLength` 10, `fixedColumns$leftColumns` 3, buttons excel and csv, `dom`
    `"lrtipB"`, `columnDefs` className `"dt-center"`, the lengthMenu, colReorder, scrollX
  - `cols_freeze_left`, `page_length` and `col_align` reach the options (`cols_freeze_left = 0`
    included)
  - the font size: `chf_font()`'s by default (11px, and 12px under `chef.font_web = 12`); a
    number reads as px and a string passes through; a value that is not one number or one
    string is refused
  - `...` reaches `DT::datatable()`: `escape = FALSE` passes HTML through, and `caption`
    reaches the widget
  - a knit (`rmarkdown::render` to `html_document`, or `bookdown::gitbook` through a small
    helper beside `render_chf_kable()`) writes the widget and loads DT's Buttons and
    FixedColumns libraries
- [x] Confirm the new tests fail (no `chf_dt()` yet)

## Phase 2: The function

- [x] `R/chf_dt.R`: the body is `my_dt_table()`'s, with `DT::JS()` in place of
  `htmlwidgets::JS()` and `sprintf()`/`paste0()` in place of `glue::glue()`, so the only new
  import is DT. The font size is checked and normalised before it goes into the JS string.
  roxygen covers what it replaces, its outputs (web book and Shiny, with `DT::renderDT()`), the
  limits above, and a runnable example on `inst/testdata/pscis_assessments.csv`.
- [x] `DESCRIPTION`: `DT` in `Imports`
- [x] `devtools::document()`, then confirm `NAMESPACE` exports `chf_dt`
- [x] Tests pass. A one-off check confirms that `chf_dt(x)$x` is identical to the canonical
  `my_dt_table(x)$x`, sourced from staticimports into a scratch session; the result goes in
  `findings.md`

## Phase 3: Docs and issues

- [x] `NEWS.md`: one line for `chf_dt()`
- [x] `research/table-engine.md`: a short *Revised (#8)* note under `chf_dt()` recording the
  `chf_font()` default
- [x] File the chef tracking issue for the staticimports forwarders of `chf_dt()` and
  `chf_caption()`, to be done once chef is public, modelled on #15; it notes that a forwarded
  call passing `style_input` or a 6th positional argument now errors (plan review, finding 2)
- [x] Edit #8's body so the forwarder box points to that issue, and its signature reads
  `font_size = chf_font()` (plan review, finding 8)

## Validation

- [x] Tests pass (`devtools::test()`), lintr clean, `devtools::check()` gives no new
  NOTE/WARNING
- [ ] `/code-check branch` clean
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion, then `/gh-pr-push` into `scaffold`

How each change is proved:
- Behaviour parity: the `$x` identity check against the canonical `my_dt_table()`, plus one
  test per option.
- The font decision: tests with and without `chef.font_web`.
- It works in a real output: the knit test checks the widget and its libraries in the
  rendered HTML. I also render a gitbook page and look at it in Chrome to see the filter row,
  the buttons and the frozen columns.

