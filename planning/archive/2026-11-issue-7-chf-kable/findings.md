# Findings — chf_kable(): the print table on kableExtra, replacing fpr_kable() (#7)

## Issue context

## What

`chf_kable()` is the print table: kableExtra, for the paged PDF and the web book. It replaces `fpr::fpr_kable()`, and fpr keeps a forwarder that warns once and calls it.

```r
chf_kable(dat, caption_text = "", font = chf_font(), footnote_text = NULL, scroll = NULL,
          scroll_box_height = "500px", col_width_min = NULL, width_min = "1.0in", ...)
```

## Behaviour

- **Arguments:** `fpr_kable()`'s, by name and order. So `scroll = gitbook_on`, `scroll = F`, `scroll_box_height`, `col_width_min` and `width_min` in existing calls mean what they do now.
- **Caption and label:** from `caption_text` and the chunk label, numbered by bookdown as now.
- **No scroll box in print.** `scroll = NULL`, the new default, means a scroll box in the web book and never in paged output (`chf_output()`, #6). In the PDF a scroll box clips the table to its first 10 rows and drops the rest without a warning (`fpr_kable()` as shipped: 110 of 120 rows missing).
- **Rows kept whole:** the page CSS carries `tr { break-inside: avoid; }`. In kableExtra this gave 0 split and 0 missing rows; without it, split rows lost cells.
- **Type size:** `chf_font()` returns `getOption("chef.font_paged")` or `getOption("chef.font_web")` for the output rendering, set once in the report's setup chunk, in place of the global `font_set`. kableExtra reads it as pixels.

## Open decision (the owner's)

An explicit `scroll = TRUE` in paged output silently drops rows. chef can either ignore it with a message (recommended: a paged PDF missing rows is the failure this package exists to prevent) or obey it.

## Done when

- [ ] `R/chf_kable.R` and `chf_font()` with runnable examples, and tests
- [ ] A test renders the 120-row test table (`research/table-engine/table.csv`) to the paged PDF and counts every id in it. paged.js still dropped a row under the rows-whole rule in flextable, so the count is the guard, not the CSS.
- [ ] `knitr`, `kableExtra` and `htmltools` in `Imports`
- [ ] The forwarder in fpr (its own issue there), which closes NewGraphEnvironment/fpr#96 (scroll box) and NewGraphEnvironment/fpr#129 (global defaults). NewGraphEnvironment/fpr#71 (List of Tables) moves here as a known limit of every engine.

Width is out of scope: the warning for a table too wide for the page is #10.

Background: `research/table-engine.md`, "The answer" and "The function names this leads to" (names agreed 2026-11-13). Quarto with Typst was tested as the alternative print path and is not ready (#3, retest #4).


## Plan-mode exploration (2026-11-13)

- `main` holds only the initial commit; the package lives on `scaffold`, where PRs #2, #5 and #11 merged. #6 is still open because closing keywords act only on the default branch.
- `fpr::fpr_kable()` (fpr 1.2.0 checkout, 6d22244): `kable(caption, booktabs = T, label = NA, ...)` |> `kable_styling(c("condensed","responsive"), full_width = T, font_size = font)`, then `footnote(symbol =)`, `column_spec(width_min =)`, and `scroll_box()` when `identical(scroll, TRUE)`.
- knitr 1.52 `kable_caption()`: with `label = NA` no `(#tab:)` prefix is written, yet #1's checks.csv reads the fpr_kable caption numbered and both cross-references resolved, in the PDF and the web page. The render test is the arbiter.
- `knitr::kable(table.attr = 'class="chf-kable"')` then `kable_styling()` keeps the class: `<table class="chf-kable table table-condensed table-responsive" ...>` (kableExtra 1.4.0).
- Installed: knitr 1.52, kableExtra 1.4.0, htmltools 0.5.9, pagedown 0.24, bookdown 0.47, pdftools 3.9.1, rmarkdown 2.32; Chrome found by `pagedown::find_chrome()`.
- fpr is PUBLIC, chef PRIVATE: the forwarder issue in fpr waits for chef to go public.

## Implementation findings (2026-11-13)

- **`label = NA` never numbered a table.** In a `render_book` knit, `format = "html"` with `label = NA` reads `Table ??`. With no `format`, `kable()` writes a pipe table. `kable_styling()` rebuilds it with the chunk label, which numbers it, but it drops `table.attr`. `format = "html"` with the chunk label numbers once and keeps the class. Probes are in the session scratchpad; the unit test "in a bookdown knit the caption carries the chunk label" pins it.
- **The id count cannot see split rows.** With the stylesheet dropped, the 120-row render printed every id and split 9 rows.
- **A very tall row hangs the print under the rule** (#13; `research/table-engine/probe_tall_row.R`, `results_tall_row.csv`).
- **kableExtra's `kePrint.js` calls jQuery, and pagedown pages load none.** Chrome warns `$ is not defined`. The PDF is unaffected, and `fpr_kable()` raises it too. The test helper muffles only that warning. Not filed upstream.
- **`pkgdown::check_pkgdown()` stops on `url: ~`.** This was there before the branch, deliberate while Pages is off.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The tall-row probe hung even with no long comment | It kept the raw column names (`BARRIER_RESULT_DESCRIPTION`), unbreakable words that made the table too wide; renamed as reports print them |
| Without `format`, the class never reached the page | `format = "html"` with the chunk label (Plan review B1) |
| The shell refused a heredoc plus Python in one command (bash 3.2) | Wrote files with the file tools |
