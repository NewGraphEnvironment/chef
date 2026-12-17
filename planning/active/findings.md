# Findings — Backlog move 4: forwarders from fpr and staticimports, once chef is public (#56)

## Issue context

Move 4 of `planning/backlog.md`, batch 4: #15 (`fpr_kable()` forwarder) and #17 (`my_dt_table()` and `my_tab_caption()` forwarders). Both wait on chef being public, which it is (v0.3.1, and public since move 9). The forwarders land in fpr and staticimports through an issue filed in each; this repo's own paths do not change.

## Explored at the park (2026-12-17)

- fpr's `fpr_kable()` takes `font = font_set`, a global set in a report's setup chunk: the error fpr's global-defaults issue describes (`object 'font_set' not found` in a scripted build). Everything else in its signature matches `chf_kable()` by name and order (`dat, caption_text, font, footnote_text, scroll, scroll_box_height, col_width_min, width_min, ...`), but `chf_kable()`'s `scroll` default is `NULL`, not `TRUE`.
- fpr calls `fpr_kable()` internally: `fpr_table_cv_summary_memo.R` (once, as `fpr::fpr_kable`) and `tables.R` (three calls); a forwarder that warns would warn from fpr's own table functions unless those move to `chef::chf_kable()` too.
- fpr imports knitr, kableExtra and rlang, not lifecycle; fpr's open issue on deprecating forwarders suggests `lifecycle::deprecate_warn()` for its `bag` forwarders. staticimports has no deprecation mechanism and copies code into reports, so it cannot depend on lifecycle or rlang.
- staticimports' `my_dt_table()` and `my_tab_caption()` are in `inst/staticexports/ng_reporting.R`; one open issue there concerns `my_dt_table` links as full-path urls.
- chef: `chf_lt()` refuses `escape` (R/chf_lt.R, comment at the `...` guard); `chf_caption()` takes `label = knitr::opts_current$get("label")`. this repo's PR #93 (open) changes the default tip; the #17 snippet is indifferent to it.
- `members_check.sh` on batch 4: `FREE #15`, `FREE #17`.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Plan review (2026-12-17)

See `review-plan.md`. Probed by me before folding: `chf_caption()`'s tag prints `<table style="width: 100%;">` then an indented `  <caption>(#tab:x)...</caption>` (htmltools pretty-prints), against the old copy's column-0 `<caption>`; and the memo function's `booktabs = TRUE` against `chf_kable()`'s own (R/chf_kable.R, `knitr::kable(..., booktabs = TRUE, ...)`), a duplicate argument. Not probed yet: whether bookdown reads the indented caption (Phase 1).
