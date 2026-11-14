# Findings — chf_caption(): the numbered caption for a widget table, replacing my_tab_caption() (#9)

## Issue context

## What

`chf_caption()` writes the caption bookdown needs to number a widget table in the web book. It replaces `my_tab_caption()` from staticimports, whose copies become calls to it.

```r
chf_caption(caption_text, tip_flag = TRUE, tip_text = ..., label = knitr::opts_current$get("label"))
```

## Behaviour

`my_tab_caption()`'s arguments. It writes a raw HTML caption carrying `(#tab:label)`, which bookdown numbers and cross-references. The label is an argument defaulting to the current chunk's, so it can name a chunk other than the one it runs in (as `research/table-engine/table-engine.Rmd` does for DT).

## Done when

- [ ] `R/chf_caption.R` with a runnable example, and tests that render a web book and read "Table N:" and a resolved cross-reference
- [ ] The forwarder in staticimports, filed with `chf_dt()`'s through #17 once chef is public

Background: `research/table-engine.md`, "The function names this leads to" (names agreed 2026-11-13).

## Exploration (2026-11-14)

- `my_tab_caption()` (staticimports copy in each report's `scripts/staticimports.R`) `cat()`s
  `<table>\n<caption>(#tab:<chunk label>)<caption_text><tip></caption>\n</table>`, with
  `caption_text = my_caption` (a global). Reports call it in a `-cap` chunk with
  `results="asis"`: 39 `my_tab_caption()`, 24 `tip_flag = FALSE`, 2 `tip_flag = F` across local
  report checkouts; none passes `caption_text`.
- bookdown 0.47 `parse_fig_labels()`: finds `\(#((fig|tab|...):[-/[:alnum:]]+)\)` on any line and
  increments the counter; for `tab` it substitutes "Table N:" only if the line (or the one before)
  matches `^\s*<caption`. Otherwise the label text stays literal, while the ref table still holds
  the number.
- knitr 1.52 has an internal `is_quarto()` (`isTRUE(.knitEnv$is_quarto)`), not exported.
- htmlwidgets has `prependContent()`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
