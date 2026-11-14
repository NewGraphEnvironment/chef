# Plan review — #9 (Plan agent, spawned 2026-11-14T16:41Z, returned after Phase 1)

Written by the main session from the agent's reply (Plan agents cannot write). Verdicts after
a probe of each claim acted on.

| # | kind | finding | verdict / action |
|---|---|---|---|
| B1 | Blocker | `caption_text` before `...` partially matches `caption =`, so `chf_dt(d, caption = "x")` silently becomes `caption_text` | **Confirmed** (`f(1, caption = "x")` binds `caption_text`; after `...` it does not). Moved after `...`; test that a knit's `caption =` stays DT's |
| G1 | Gap | refs resolve with `(?<!\\)@ref\(([-:[:alnum:]]+)\)`: no `/`, and `[:alnum:]` is locale-dependent, so `a/b` or `été` get a number that no reference reaches | **Confirmed** in bookdown 0.47 source. Label check is now `^[A-Za-z0-9-]+$`; refusal tests add `a/b`, `été` |
| G2 | Gap | caption_text / tip_text unvalidated | Already done in Phase 2 (`chf_check_string()`) |
| G3 | Gap | DT's own caption escapes HTML, the prepended one does not; tip in chf_dt unspecified | Fallback passes `tags$caption(HTML(caption_text))`; chf_dt's caption carries no tip (documented: use chf_caption() for the tip) |
| G4 | Gap | chf_dt edge cases: bad label, Quarto, both captions, knit detection | Bad label and Quarto stop through chf_caption(); both captions refused with chef's message; knit detected by `knitr.in.progress` and a label |
| G5 | Gap | unnamed chunks get an unstable `unnamed-chunk-N` label | Not acted on: the caption is still numbered; it only cannot be referenced reliably, as for any unnamed chunk |
| G6 | Gap | htmlwidgets not in Imports | Done in Phase 3 |
| G7 | Gap | formals test and roxygen "by name and in order" | Updated |
| G8 | Gap | duplicate labels give two "Table 1.1" | Documented in chf_caption() |
| A1 | Acceptance | "Table 1:" never matches in a chaptered book | Already asserted as "Table 1.1:" |
| A2 | Acceptance | `output_text()` strips scripts, so it cannot see a caption duplicated in the widget JSON | Render test also checks the raw HTML holds the caption once |
| A3 | Acceptance | test NULL on the whole object | Done (`identical()` on the widget, `$prepend` NULL) |
| O1 | Ordering | a shared web-book render helper | Added `render_web_book()` to helper-render.R, used by both new render tests |
| O2 | Ordering | plan context says "not yet rendered" | Context left as written at the gate; findings.md carries the verdicts |
| As1 | Assumption | #17's "behave as now" overstates: the label check turns a silent `_` into an error | #17 body states it; no local report label would trip it |
| As2 | Assumption | markdown inside a raw-HTML caption is not parsed | Documented: caption_text is HTML |
| S1 | Scope | paged PDF behaviour unstated | Documented: gate the chunk with `chf_output() != "paged"`; the false "shows its label as text" line for paged removed |
