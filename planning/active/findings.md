# Findings — chf_dt(): the interactive table on DT, replacing my_dt_table() (#8)

## Issue context

## What

`chf_dt()` is the interactive table for the web book and Shiny, on DT. It replaces `my_dt_table()` from staticimports; the copy that `staticimports::import()` puts in each report becomes a call to it, with the once-per-session warning in the copy.

```r
chf_dt(dat, cols_freeze_left = 3, page_length = 10, col_align = "dt-center", font_size = "11px", ...)
```

## Behaviour

`my_dt_table()`'s arguments, less `style_input` (its body never reads it). It keeps the filter row, the Excel and CSV buttons, and frozen left columns.

## Done when

- [ ] `R/chf_dt.R` with a runnable example, and tests
- [ ] `DT` in `Imports`
- [ ] The forwarder in staticimports (its own issue there)

Background: `research/table-engine.md`, "The function names this leads to" (names agreed 2026-11-13). In the web book DT's caption was numbered and cross-referenced in every run of #1.

## Parity with my_dt_table() (2026-11-13)

`my_dt_table()` parsed from staticimports' `inst/staticexports/ng_reporting.R` (identical to
the report copies) into a session with chef loaded, glue 1.8.1, DT 0.34.0, `chef.font_web`
unset, on the 120-row `pscis_assessments.csv`. `$x` and `$dependencies` are `identical()` for:
defaults; `cols_freeze_left = 0, page_length = 20`; `cols_freeze_left = 1, escape = FALSE`;
`caption = "Cap"`. `DT::JS` is `htmlwidgets::JS`, and `JS()` pastes its input, so glue's class
is dropped and the `sprintf`/`paste0` string matches.

## Where DT 0.34.0 keeps each setting in the widget

`filter`, `extensions` (a list), `caption` (`<caption>..</caption>`) on `w$x`; `class` inside
the `w$x$container` HTML; `buttons` as a list in `w$x$options`; escape as
`attr(w$x$options, "escapeIdx")` (`"true"`/`"false"`), because the data is escaped only in
`preRenderHook`; libraries as `w$dependencies` names (`dt-ext-buttons`, `dt-ext-fixedcolumns`,
`dt-ext-colreorder`).

## Caption numbering

DT's own `caption` is not numbered by bookdown. The reports number a DT table with
`my_tab_caption()`, which `chf_caption()` (#9) replaces, so numbering is tested there.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `o$buttons` not identical to `c("excel", "csv")` | DT stores buttons as a list; compare `unlist()` |
