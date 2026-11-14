## Outcome

Added `chf_caption()`, the caption bookdown numbers for an interactive table, replacing
`my_tab_caption()` from staticimports. It returns an HTML tag, so its chunk needs no
`results = "asis"`, and takes the label as an argument (default: the chunk's). At the gate the
owner asked what other ways there are to caption a widget and what Quarto does. They then set
backwards compatibility aside as a constraint, because the reports keep their own copies and the
#17 forwarder adapts. So `chf_dt()` also gained `caption_text`, which writes the numbered
caption from the table's own chunk, as `chf_kable(caption_text =)` already did. In Quarto both
stop, pointing to `#| tbl-cap:` (owner's choice).

The plan review found one blocker: placed before `...`, `caption_text` would partially match
DT's `caption =`, so it sits after `...`. It also found that bookdown resolves references by a
pattern with no `/`, so labels are held to ASCII letters, digits and `-`. Three
`/code-check` rounds found one mechanism: the contract (the label rule, where the caption is
numbered) is written by hand in the code, both roxygen blocks, NEWS, the research file, the
tests and the issue. Each copy was first taken from a neighbouring fact: bookdown's numbering
pattern instead of its reference pattern, "a knit is running" instead of "bookdown is knitting",
`chf_caption()`'s arguments instead of `chf_dt()`'s. Round 3 found one inside round 1's fix, so
the loop ended on an enumeration of every statement of both facts (table in
`review-round3.md`).

The verdicts are in `research/table-engine.md`, in the `chf_caption()` block revised
2026-11-14.

## Measurement

- **Which captions bookdown numbers** (`research/table-engine/probe_caption.R`; bookdown 0.47,
  DT 0.34.0, htmlwidgets 1.6.4, knitr 1.52, pandoc 3.9.0.2; one gitbook per case). Numbered
  "Table 1.1:", with references before and after resolved: a tag in its own chunk, raw HTML
  under `results = "asis"`, and a tag put in front of the widget by `prependContent()`. Not
  numbered: DT's own `caption =` (the label stays literal in the widget's JSON while the
  references still get 1.1), and a label with `_` (nothing resolves). The first run's checks
  looked for "Table 1:" and read all false; the book has a chapter, so gitbook numbers 1.1.
- **Where bookdown numbers:** knitr's `create_label()` writes a label only when
  `bookdown.internal.label` is set, which only bookdown's `common_format_config()` sets (gitbook,
  `html_document2`, and through it `pagedown::html_paged`). Round 2 rendered a paged book with
  both captions numbered (1.1, 1.2). Round 1 measured a plain `html_document` printing
  `(#tab:sites)` literally before the gate.
- **Quarto:** under `quarto render` (Quarto 1.8.25) `opts_knit$get("quarto.version")` is set,
  and under `rmarkdown::render()` it is NULL.
- **Parity:** `chf_dt()` against origin/scaffold's on the 120-row testdata, 4 calls: `$x` and
  `$dependencies` are `identical()`. The objects differ only in `preRenderHook`, a closure that
  also differs between two calls of the old function.
- **Tests:** the whole suite at the end: 202 pass, 1 skip (`chf_kable()`'s tall row, #13);
  42 of them in test-chf_caption.R and 75 in test-chf_dt.R. Each guard (label pattern, NULL label, Quarto,
  tip_flag, `caption_text` after `...`, the HTML fallback, the bookdown gate, Quarto routing,
  the chunk-label message) was mutated away in a scratch copy and turned a test red.
  `devtools::check()`: 0 errors, 0 warnings, 1 NOTE (the "No news entries found" NOTE scaffold
  already has). 0 lints.

## Evidence

`research/table-engine/probe_caption.R`; reviews in this directory (`review-*.md`).

Closed by: PR into `scaffold` (number in the merge notice on #9)
