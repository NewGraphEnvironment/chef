# Plan review for #79 (Plan agent, spawned 2026-12-01 17:27Z, returned during Phase 3)

Blockers raised: 2
Owner forks: 0

The review read the plan against the code and lt 0.5.32. Phase 1 and Phase 2 had landed (397197f, ce871d7) when it returned. Each finding below carries its verdict and what was done.

## Blocker

1. **A MutationObserver on `tbody` watches a detached element.** lt replaces the whole `tbody` on every redraw (`show()`, lt-interactive.js:399), at startup included. Inline `left` on body cells is lost. **Confirmed (read the code). Phase 3 changed:** the script sets `--chf-left-1..k` on the wrapper from the label row's measured widths (ResizeObserver), and the sticky rules are written per table in R with `lt::lt_css()` reading `left: var(--chf-left-j)`. A swapped body needs nothing. Each table is hooked through lt's `LT.onMount` seam, plus a scan of tables already drawn.
2. **The pager cannot start at `page_length` in a sorted menu.** **Already handled in Phase 2:** `pager = c(page_length, the rest, Inf)`; the menu reads `10 5 25 50 ∞`. A menu kept sorted would mean driving lt's `<select>` from chef's script. That is mechanism, decided: the given order stays.

## Gap

1. `lt:::` NOTE: **already avoided** (`utils::getS3method("lt", "default", envir = asNamespace("lt"))`).
2. Unnamed `...`: **already refused** and tested.
3. `auto_format` override through `...`: **already** `modifyList()` and tested.
4. `auto_label` not decided: **Accepted.** `chf_dt()` and `chf_kable()` show names as given. `chf_lt()` defaults `auto_label = FALSE` (overridable through `...`); tested on the spec.
5. HTML caption needs `I()`: **already** `lt_header(title = I(caption_text))` and tested.
6. Caption stored as an attribute, not a list element: **already** an attribute; no title in a bookdown knit; the once-in-page test is carried over.
7. `knit_print` registration: **already** `@exportS3Method knitr::knit_print`, delegating with `NextMethod()` (no `:::`).
8. `knit_meta_add()` is not cache-safe: **Accepted.** The dependency goes in `attr(out, "knit_meta")` beside lt's own, so knitr caches it under the chunk.
9. A static stylesheet cannot depend on k: **Accepted** (with Blocker 1). Sticky rules go through `lt::lt_css()`, which `render_lt()` ships to Shiny; the dependency carries only the script.
10. Frozen columns in Shiny untested in a browser: **Accepted** as a probe: `probe_lt_shiny.R` gains a `chf_lt_output()` app with the scroll measurement.
11. Console viewer freezes nothing: **already** a stated limit in the roxygen.
12. DT had no global search box: **Accepted.** `search = FALSE`, as `chf_dt()` had none. `lt_align()` columns and the `col_align` check: already done.
13. test-chf_dt.R cases not carried over: formals, no caption, one string, font refusals, OutDec/digits, freeze 0: **already carried**. Two tables link the dependency once: **added** to the browser test's knit.
14. `xfun` import unused: **already** `@importFrom xfun tojson`.
15. `chf_lt_output()` example and shiny in Suggests: **Accepted.** Example under `if (interactive())`; its test skips without shiny.

## Ordering

1. `chf_lt_output` in `_pkgdown.yml` before it exists: **already** left for Phase 3.
2. Vignette and README call `chf_dt()` after Phase 2 deletes it: **Accepted.** The call swaps land with Phase 3's commit; the prose stays in Phase 4.
3. The "Decided" bullet credits Phase 2's `knit_print` with assets built in Phase 3: **Correct.** Phase 3 adds the dependency.
4. Phase 1 and Phase 5's first box done but unticked: Phase 1 was ticked in 397197f; **Phase 5's first box is ticked** with this file.

## Assumption

1. The bookdown caption line goes through pandoc as raw HTML. **Accepted:** wrapped in `htmltools::htmlPreserve()`, as a `chf_caption()` chunk is; the web-book test adds a caption with a quote that pandoc would curl.
2. `render_lt()` keeps the wrap attribute: **agrees** with lt.js:819-821.
3. The Shiny caption path with `I()`: **agrees.**
4. `caption_text` before `...` lets `caption =` partially match it. **Declined:** a DT-era `caption =` then becomes the numbered caption, which is what the caller meant, and nothing is lost silently. Recorded in findings.
5. `Remotes: yihui/lt` is unpinned. **Declined:** pin policy is no suffix by default and never a bare SHA; the floor `lt (>= 0.5.32)` holds.
6. chromote tests will run on CI: **Accepted.** `skip_without_chromote()` helper; tests poll for conditions with a deadline instead of fixed sleeps.
7. Autoprinting examples start lt's viewer app: **already** every example assigns (`x <- chf_lt(...)`).

## Scope

1. `pkgdown: as_is: true` may now be possible, since lt is not an htmlwidget: **Accepted** as an issue filed in Phase 4, not done here.

## Acceptance

1. The OutDec test compares serialised JSON (`xfun::tojson()`), so it can fail: **already so.**
2. "0 px" passes if the box never scrolls: **Accepted.** The test asserts that the box scrolls and the first free cell moved, that page 2 holds other rows, and that the drag changed the width.
3. Browser tests on a real knit: **Accepted.** `rmarkdown::render()` of a page calling `chf_lt()`.
4. Skips count as passes: **Accepted.** Validation reports the skip count, and the chromote and render tests are seen run locally.
5. `knit_print()` outside a knit depends on order: **already** restores `opts_knit` (found in Phase 2).

## Files the plan names

R/chf_lt.R
R/chf_lt_output.R
tests/testthat/test-chf_lt.R
tests/testthat/test-chf_lt_output.R
tests/testthat/helper-render.R
inst/chf_lt/chf_lt.js
research/table-engine/probe_lt_shiny.R
vignettes/chef.Rmd
README.Rmd
