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

## Phase 1: which captions bookdown numbers (2026-11-14)

**Produced by:** `research/table-engine/probe_caption.R` (bookdown 0.47, DT 0.34.0,
htmlwidgets 1.6.4, knitr 1.52, pandoc 3.9.0.2). Each case is a one-chapter gitbook with a
cross-reference before and after the table.

| case | caption numbered | refs before / after | what the page shows |
|---|---|---|---|
| htmltools tag in its own chunk, no `results = "asis"` | yes, "Table 1.1:" | 1.1 / 1.1 | `<caption><span id="tab:cap-a">Table 1.1: </span>Caption A.` |
| `cat()` raw HTML under `results = "asis"` (`my_tab_caption()`'s way, control) | yes | 1.1 / 1.1 | same, with newlines inside `<caption>` |
| tag put in front of the widget by `htmlwidgets::prependContent()`, label from the DT chunk itself | yes | 1.1 / 1.1 | `<caption><span id="tab:dt-c">Table 1.1: </span>Caption C.` |
| DT's own `caption = "(#tab:dt-d)..."` | **no**: `(#tab:dt-d)` stays literal in the widget JSON | 1.1 / 1.1 | refs numbered, caption not: confirms the source reading |
| label with `_` (`cap_e`) | **no** | literal `@ref(tab:cap_e)` | nothing resolves, nothing warns |

So all three static-HTML routes work. Phase 3 (`chf_dt(caption_text =)` through
`prependContent()`) goes ahead.

**Shiny:** `htmlwidgets::shinyRenderWidget()` drops prepended content with the warning
"Ignoring prepended content; prependContent can't be used in a Shiny render call" (read from
htmlwidgets 1.6.4 source). So outside a knit `chf_dt()` must use DT's own caption, as planned;
with no chunk label in Shiny that path is taken anyway.

**Quarto detection:** under `quarto render` (RStudio's Quarto 1.8.25) `knitr::opts_knit$get("quarto.version")`
is set (numeric, `1`) and `knitr:::is_quarto()` is TRUE; under `rmarkdown::render()` the option
is NULL. knitr's own `knit()` sets `.knitEnv$is_quarto = !is.null(opts_knit$get("quarto.version")) || ...`,
so the exported `opts_knit` read is the signal to use. `QUARTO_*` env vars are also set under
Quarto but could leak into a nested render, so they are not used.

## Errors Encountered

| Error | Resolution |
|-------|------------|
