# Plan review — #6 chf_output()

Plan subagent, spawned 2026-11-13 14:37 UTC, read-only; findings returned in its reply and
written here by the parent session. Each verdict below was checked by the parent.

| # | Class | Finding | Verdict |
|---|---|---|---|
| 1 | Blocker | `system.file()` returns `""` without pagedown and `startsWith(x, "")` is TRUE | Not a defect in the code: `chf_output_paged()` had an `nzchar()` guard and matched `paste0(lua, "/")`. Moot after 2. |
| 2 | Assumption | pagedown 0.21 sets the `is.paged.js` knit option for every paged.js format and its NEWS documents `isTRUE(knitr::opts_knit$get("is.paged.js"))`; `html_resume` adds no Lua filters, so the prefix check misses it | **Confirmed** (pagedown NEWS 0.21; `pagedown:::html_format` sets `fmt$knitr$opts_knit[["is.paged.js"]] = TRUE`). Detection switched to the option. |
| 3 | Assumption | bookdown `new_session: yes` re-reads a serialized format in a child whose `.libPaths()` may differ, so a path prefix can miss | Moot after 2: the option travels in the serialized format. No `new_session: yes` test, since the child would run the installed chef, not the branch. |
| 4 | Gap | `requireNamespace("shiny")` loads shiny and its imports on the first call in every knit | Adopted: `isNamespaceLoaded("shiny") && shiny::isRunning()`. |
| 5 | Gap | Skip per test; `skip_on_cran()` on render tests | Skips were already per test; `skip_on_cran()` added to the render tests. |
| 6 | Gap | Restore only the one knit option, not `opts_knit$restore()` | Already so (`withr::defer` on the single option). |
| 7 | Scope | A web book rendered inside a running Shiny app reads `"shiny"`; a LaTeX `pdf_book` reads `"web"`; `shiny_prerendered` knits read `"web"` | Left as the issue specifies; reports render through pagedown, not LaTeX. |
| 8 | Ordering | NEWS's "no functions yet" line must be replaced | Planned in Phase 3. |
