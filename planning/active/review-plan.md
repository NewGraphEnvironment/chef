# Plan review for #75 (Plan agent, spawned 2026-12-01T01:24:42Z, returned about 01:36Z)

Blockers raised: 2
Owner forks: 0

The reviewer read the plan, the harness, lt 0.5.32's source, bookdown's `parse_fig_labels()` and pagedown 0.25's paged.js. It ran `pdftotext` on the untracked `out/lt.pdf` but no R. Each finding was probed before it was folded in or declined. The verdicts:

## Blockers

- **B1. lt's default number format splits every crossing id** (`auto_format = TRUE`, a no-break-space thousands mark). check_outputs.R matches whole words, so lt PDFs can't be read. **Confirmed:** `out/lt.pdf` page 6 prints `197 380`. **Folded:** `lt::lt(tab, auto_format = FALSE)` in table-engine.Rmd. The lt rows and PDFs from the first run are re-run.
- **B2. A bare `run_engines.R` would now re-render #1's engines under new versions and overwrite #1's evidence.** **Confirmed** by reading `write_row()` and the `unlink(pdf)`. **Folded, in part:** with no names, the runner runs only #1's engines, as before the branch, and the lt engines run only when named. A bare run still re-renders #1's engines under the installed packages (code-check round 4).

## Gaps

- **G1. Caption.** bookdown numbers the cross-reference but replaces the caption only after a line starting `<caption`, so lt's caption prints the raw label. checks.csv mixes up the cases: `xref_ok` is FALSE in the PDF because of the visible "(#tab:", and in the web check of the dynamic form `caption_num` is FALSE because there is no caption text at all. **Confirmed** in `out/lt.pdf` ("Table 1.1 lists", "(#tab:engine-table) PSCIS ..."). **Folded:** two more caption routes, (a) baked with `tidy = TRUE` and (b) dynamic with a separate caption chunk the way `chf_caption()` writes it. The web caption is read from the drawn DOM (caption text, and whether an element with id `tab:engine-table` exists), not from checks.csv. Also a check that the caption prints on the same page as the first row.
- **G2. "In the DOM before paged.js parses" isn't measured by the PDF checks.** **Folded:** a small probe that counts `.lt-table tbody tr` from inside pagedown's `PagedConfig.before` hook (pagedown's config.js chains an earlier `before`), on the `_paged.html` files the runner saves. findings.md now calls the smoke-test conclusion an inference until that probe runs.
- **G3. paged.js moves every `<style>` into `<head>`, so `lt_css()`'s `@scope` rules may match nothing in print, and lt.css's nested CSS may not survive paged.js's polisher.** Not reproduced yet. **Folded:** the same probe reads computed styles (font-size, td padding, thead position) before and after pagination. The harness sets type size with a document `<style>`, not `lt_css()`, and the plan now says so.
- **G4. The smoke test passed with three rules; the harness sets one.** **Already measured:** in the smoke test, `overflow: visible` alone also printed 200/200 rows with the header on 11 of 12 pages (smoke3). **Folded:** recorded in findings; the plan names the three engines and what each tests.
- **G5. The baked form uses Node when it's on PATH** (`lt_static(method = "auto")`), and Node is at `/opt/homebrew/bin/node`. **Confirmed:** `lt_static` has a `method` argument, and Node is present. **Folded:** `method = "browser"` is pinned, since chef's print path already needs Chrome and Node isn't a chef dependency.
- **G6. A version column on result rows breaks `write_row()`.** **Accepted:** versions go in the research file's Produced-by line, as #1 does. The plan's "on every result row" is dropped for results.csv; the new probes' own CSVs carry an `lt` column.
- **G7. The tall-row and wide-row probes are kableExtra-only, and "a header wider than the text block" is the harness's default run, not probe_wide_row.R.** **Accepted:** the default 13-column run at 12 px is the wide-header case. The tall-row case gets an lt copy (`probe_lt_tall_row.R`, `.lt-table tr`, `auto_format = FALSE`). The wide-row probe (one row too wide, with the header fitting) is dropped as a kableExtra estimate test.
- **G8. A comma OutDec could corrupt the JSON silently** (`[1,25, 10,5]` is valid JSON). xfun made `tojson()` immune to OutDec in 0.63, and lt's floor is 0.62. **Folded:** the web probe reads slider bounds (already) and cell text. The verdict states the xfun floor chef would need. Shiny is run under a comma too. The smoke exploration's `1.2..10.5` bound is re-read under `.` to tell a rounding step from corruption.
- **G9. CSV download.** **Folded:** `download = TRUE` was already set. The probe now filters, downloads (`Browser.setDownloadBehavior`), counts the rows and checks the ids in the file.
- **G10. Frozen columns: chf_dt freezes 3 by default; column resize and hide move columns.** **Folded:** add k = 3. Record the effect of a resize drag on the offsets as a limit. The row-group case uses `lt_group()`'s default.
- **G11. Shiny "filtering works" needs a definition.** **Folded:** set a filter by script, count visible rows before and after; record port, readiness wait and teardown.
- **G12. Page-length menu with "All" and HTML cells.** **Folded:** checked in the web probe (`pager` with `Inf`; `lt_html()`).

## Ordering, assumptions, scope, acceptance

- **O1, O2.** Fix B1 and run the cheap probes (G2, G3, G1) before the settings matrix. **Folded.**
- **O3.** Phase 1 ticked: it was ticked in the working tree when the review ran, and is committed in 625133f.
- **A1. The settings list was contradictory.** **Folded:** the runs are named explicitly: default; `font=9 avoid=1`; `ncol=9`; `font=9 ncol=9`.
- **A2. List of Tables.** **Folded:** `in_lot` is FALSE for every raw-HTML engine (#12), so it isn't reported as an lt failure.
- **A3. `@scope` support.** Noted for the type-size finding.
- **S1, AC1. "Decides the scope" had no gate or bar.** **Folded:** "lt can carry print" means matching kableExtra's best row (0 rows missing, header on every table page, 0 rows split, 0 words past the margin, caption numbered with a resolved reference, no timeout), with a caption route allowed if chef could ship it. If lt fails the bar at every setting, the tall-row probe is skipped. Phases 3 and 4 run either way.
- **AC2.** **Folded:** the verdict says a positive result still means two lt specs per table, plain for print and interactive for web, chosen by `chf_output()`.

## Files the plan names

research/table-engine/table-engine.Rmd
research/table-engine/run_engines.R
research/table-engine/check_outputs.R
research/table-engine/probe_lt_paged.R
research/table-engine/probe_lt_tall_row.R
research/table-engine/probe_lt_web.R
research/table-engine/probe_lt_frozen.R
research/table-engine.md
research/table-functions.md
research/README.md
CLAUDE.md
