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

## Errors Encountered

| Error | Resolution |
|-------|------------|
