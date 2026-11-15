# Findings — DT's filter slider breaks on a fractional column when OutDec is a comma (#19)

## Issue context

## What

`chf_dt()` always sets `filter = "top"`. For a numeric column with fractional values, DT 0.34.0 writes the slider's bounds as htmltools attributes, and htmltools formats them with `as.character()`, which follows the session's `OutDec`:

```r
options(OutDec = ",")
h <- DT::datatable(data.frame(a = c(1.25, 10.5)), filter = "top")$x$filterHTML
regmatches(h, gregexpr('data-(min|max)="[^"]*"', h))[[1]]
#> [1] "data-min=\"1,25\"" "data-max=\"10,5\""
```

DT's `htmlwidgets/datatables.js` reads them with `+$x.data('min')` (line 562 in 0.34.0), and `+"1,25"` is `NaN`. Reading the source suggests the bundled noUiSlider then throws ("'range' value isn't numeric") while it builds the filter row. That has not been seen in a browser yet.

Whole numbers and a default session (`OutDec = "."`) are unaffected. The defect is in DT, not chef. #18 has the same cause in `chf_kable()`, through kableExtra.

## Done when

- [ ] Confirmed in a browser: a `chf_dt()` table with a fractional column, rendered under `OutDec = ","`, with the console error or its absence recorded
- [ ] The DT report drafted, per the upstream rules (fork issue labelled `upstream-draft`, then a short upstream issue offering a pull request), and sent only with the owner's approval
- [ ] chef's choice recorded here: wait for DT's fix, or pin `OutDec` around `DT::datatable()` in `chf_dt()` until it lands


## Errors Encountered

| Error | Resolution |
|-------|------------|
