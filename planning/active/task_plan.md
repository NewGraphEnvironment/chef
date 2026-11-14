# Task: chf_caption(): the numbered caption for a widget table, replacing my_tab_caption() (#9)

`chf_caption()` writes the caption bookdown needs to number a widget table in the web book. It replaces `my_tab_caption()` from staticimports, whose copies become calls to it.

## Context (from the approved plan)

bookdown numbers a table only when `(#tab:label)` sits on an HTML line starting `<caption`
(bookdown 0.47, `parse_fig_labels()`). A DT widget keeps its caption inside its JSON, so
reports write a separate raw `<table><caption>` from `my_tab_caption()` in a `results = "asis"`
chunk, with the text taken from a global `my_caption`. #9 brings that into chef.

Backwards compatibility does not constrain the design. The reports keep their own copies of
`my_tab_caption()`, so nothing breaks, and the #17 forwarder can be written to translate the
old call to whatever chef offers. So the design is chosen for new code. That means one chunk
per table where it can be done, as `chf_kable(dat, caption_text = )` already works.

Found while exploring (bookdown 0.47 source; not yet rendered):
- DT's own `caption =` is not numbered. bookdown counts the label, so a cross-reference gets a
  number, but the caption shows `(#tab:x)` as literal text.
- bookdown matches labels against `[-/[:alnum:]]+`, so a chunk label containing `_` or `.` is
  never numbered and nothing warns.
- Quarto ignores `(#tab:)`; it numbers any chunk's output with `#| label: tbl-x` and `#| tbl-cap:`.

## Decided at the gate

- In a Quarto render `chf_caption()` stops, pointing to `#| label: tbl-x` / `#| tbl-cap:` (owner, 2026-11-14).
- Backwards compatibility with `my_tab_caption()` is not a design constraint; the #17 forwarder adapts (owner, 2026-11-14).
- Proposed, approved with this plan:
  - `chf_caption(caption_text, tip_flag = TRUE, tip_text = <my_tab_caption()'s note>, label = knitr::opts_current$get("label"))`
    returns the caption as HTML (an htmltools tag), which a knit prints without `results = "asis"`.
    It writes the same caption text as `my_tab_caption()`. `caption_text` has no default (the
    global `my_caption` stays in the forwarder).
  - A missing, empty or bookdown-unreadable label (anything outside `[-/[:alnum:]]`) is an error.
  - If Phase 1 shows bookdown numbers it, `chf_dt()` gains `caption_text = NULL` as its last named
    argument (before `...`), which puts the `chf_caption()` table in front of the widget with
    `htmlwidgets::prependContent()`, labelled with the `chf_dt()` chunk's own label. With
    `caption_text = NULL` the widget is `identical()` to today's. Outside a knit, where no label
    exists (console, Shiny), the text goes to DT's own unnumbered caption.

## Phase 1: Measure the mechanisms (scratch renders, recorded in findings.md)
- [x] gitbook render: `chf_caption()`-style tag in its own chunk without `results = "asis"`. Does it read "Table 1:", and do the cross-references before and after it resolve?
- [x] Same with `cat()` under `results = "asis"` (`my_tab_caption()`'s way), as the control
- [x] Caption added to the widget with `htmlwidgets::prependContent()`, in the DT chunk: numbered and both refs resolved?
- [x] DT's own `caption = "(#tab:x) ..."`: confirm the source reading (literal label, ref still numbered)
- [x] A label with `_`: confirm it is not numbered
- [x] How to detect a Quarto knit (knitr's internal `is_quarto()` vs an exported signal); one `quarto render` probe (RStudio's Quarto 1.8.25)
- [x] Record verdicts; if prependContent fails, Phase 3 is dropped and noted in the issue (it numbered: Phase 3 goes ahead; findings.md)

## Phase 2: chf_caption()
- [x] Tests first, `tests/testthat/test-chf_caption.R`: the caption HTML for a given text/label; tip on/off and custom tip; label defaults to the chunk's; a label naming another chunk; refusal of NULL, `""`, `NA`, `a_b`, `a.b`; stop under Quarto
- [x] Render test (`skip_without_render()`, reusing `tests/testthat/helper-render.R`): web book reads "Table 1:" and both cross-references resolve (no `??`, no `(#tab:`), with `chf_caption(label = )` naming the `chf_dt()` chunk
- [x] `R/chf_caption.R` with roxygen and a runnable example (`label =` given, since the console has no chunk)
- [x] `devtools::document()`, lintr clean

## Phase 3: chf_dt(caption_text =) (only if Phase 1 shows it numbered)

Revised after the plan review (review-plan.md): `caption_text` sits after `...` (before it, R
partially matches `caption =` to it), the label check is ASCII `[A-Za-z0-9-]` (bookdown's
reference pattern has no `/` and its `[:alnum:]` follows the locale), chf_dt's caption carries no
tip, and the fallback caption is passed to DT as HTML.
- [x] Tests: `caption_text = NULL` leaves `$x` and `$dependencies` identical; render test reads "Table 1:" and resolved refs from one chunk; outside a knit the text lands in DT's caption
- [x] Add the argument to `R/chf_dt.R`, with roxygen updated (the "not numbered by bookdown" line changes)

## Phase 4: Docs and issues
- [x] NEWS.md entry
- [x] `research/table-engine.md`: revise the `chf_caption()` lines with the Phase 1 verdicts (DT's caption, label pattern, Quarto)
- [ ] Edit #9's body to the settled signature and the `chf_dt()` caption; edit #17's body: the `my_tab_caption()` forwarder is `cat(as.character(chef::chf_caption(caption_text = my_caption, ...)))`, so existing results="asis" chunks behave as now

## Validation
- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: Phase 1 verdicts come from rendered gitbook HTML read with
`output_text()`. Every refusal test is checked to fail with the guard removed. The render
tests read "Table 1:" and look for the absence of `??` and `(#tab:` in the page text.
`devtools::check()` runs before the PR.

Branch `9-chf-caption-the-numbered-caption-for-a-w` from `origin/scaffold`, with the PR into `scaffold` (repo CLAUDE.md).
