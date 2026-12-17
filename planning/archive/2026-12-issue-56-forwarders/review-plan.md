# Plan review: backlog move 4 (#56)

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan against the issues and the code in chef, fpr and staticimports and ran read-only probes. Verdicts after probing each claim:

- **Blocker, held (decision 6):** `chf_caption()`'s tag prints with an indented `<caption>`; bookdown's caption match starts at column 0, so a forwarded `my_tab_caption()` would go unnumbered with no message. The tag's layout was reproduced; whether bookdown reads it is for Phase 1's real render. Folded as Phase 1 and the verified snippet in the issue.
- **Gap, folded:** `escape = TRUE` also stops in `chf_lt()` (drop it); `page_length = -1`, other `col_align` classes, DT pipes (`formatStyle`) and the CSV of an `lt_html` column are unprobed; the loss of the Excel button and column dragging belongs in the issue (Phase 1, 3).
- **Gap, folded:** a forwarder with chef absent must say how to install it; staticimports has no `Suggests: chef` and no tests for these (decision 3).
- **Gap, folded:** a bare `#N` in a filed issue links to that repo's own issue; each chef reference is written in full (decision 9).
- **Gap, folded:** the warning prints in a knit and warns once per chapter under `new_session: yes` (decision 1, 2).
- **Gap, confirmed by source and folded (decision 5):** the memo function passes `booktabs = TRUE`, a duplicate of the argument `kable()` already gets, so that call errors today; the fish table functions pass `scroll = F, ...` the same way; chef's table is HTML only; the gloss of fpr's PDF issue ("scroll box") was wrong in subject, now "may close" until probed.
- **Assumption, folded:** the once-per-session mechanism is per repo (fpr has rlang), with a distinct option prefix `nge.` not `chef.` (decision 2); `Imports` plus `Remotes` resolves under pak only, so a dry run is in Phase 1 (decision 3); the issues do not assert chef's tip default, which a PR that merged after the park changed (decision 9).
- **Assumption, folded:** `font` by `exists("font_set", envir = globalenv())`, and `scroll` passed only when given (decision 4).
- **Scope, folded:** fpr's global-defaults issue is wider than `fpr_kable()`; the fpr PR says "Refs" (decision 4). chef's `research/table-functions.md` says the move "closes" it: checked at the resume, and corrected in a chef PR only if it is wrong.
- **Ordering, folded:** read fpr's deprecating-forwarder issue before drafting either issue (decision 1); probe from a fresh install, recording chef's version (Phase 1).
- **Acceptance, folded:** #15 and #17's last "Done when" box asks more than filing; reworded in each body (decision 8). The validation step gains a real bookdown render and a scan for private names.

## Corrections after Phase 1 (2026-12-17)

- The "Gap, confirmed by source" item on `booktabs = TRUE`: wrong. `knitr::kable()` has no `booktabs` formal, so a repeat in `...` does not error, in fpr or in chef (re-run in Phase 1, `findings.md`). Only `scroll`, a real formal, errors when a caller repeats it. The memo function's `booktabs = TRUE` is redundant, not broken.
- The Blocker on the indented `<caption>`: not a defect. A real bookdown render numbered it and resolved `\@ref()` in `html_document2`, gitbook and paged output.

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
planning/backlog.md
NEWS.md
R/chf_kable.R
R/chf_lt.R
R/chf_caption.R
R/chf_font.R
research/table-functions.md
