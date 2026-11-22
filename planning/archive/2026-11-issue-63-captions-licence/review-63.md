# Plan review of #63 (Plan agent, spawned 19:39 UTC 2026-11-22, delivered by message)

Verdicts after a probe of each:

- Q1/Q2 (bookdown numbering, height estimate, scroll_box, multi-piece captions): no breakage; bookdown 0.47 matches `^\s*<caption`; the estimate reads caption text only; the order after `chf_kable_paged_type()` matters (its regex at R/chf_kable.R:408 matches kableExtra's exact style). Confirmed; a comment at that regex now says so.
- Q3 DT: the inline style survives into `w$x$caption`; DataTables reads the computed caption-side at init and, with scrollX, moves a top caption into the scroll head, which has overflow hidden. Possible clipping on a wide table at phone width: checked in the rendered article (Validation).
- Q4 Assumption, weak oracle: text presence relies on Chrome not emitting clipped glyphs. The test did fail on the unfixed code (19:42 run), but it now compares PDF coordinates (pdftools::pdf_data) instead: accepted.
- Gap, NEWS bullet: accepted.
- Gap, roxygen "a report's own rule on caption sets the caption": now says its size.
- Scope, bslib redundant (rmarkdown Imports bslib >= 0.2.5.1, checked): dropped from Suggests and the skip.
- Gap, html_vignette's outset border on chf_caption()'s now full-width empty table: checked in the rendered vignette (Validation).
- Gap, Phase 2 unticked / test at ~1502: stale, the reviewer read mid-commit; both already done.
- Ordering, helper unconditional after the paged block, gated on HTML: already so.
- Scope, #63 Touches lists chf_kable.css, which stays untouched: recorded in #63's decided list.
