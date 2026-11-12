# Findings — Pick the table engine (#1)

## Issue context

**If we do it:** chef is built on the engine that renders our tables cleanly in the paged PDF, and its function names are set once, from what that engine can do. **If we never do:** chef gets built on a guess, and the first long table in a report shows whether the guess was right.

## Problem

The paged PDF is where report tables break: tables that run over several pages, wide tables and long free-text cells (a cell of about 600 characters has hung `pagedown::chrome_print`). The web book and Shiny are easier, because `DT` handles interactive tables. chef should be built on whichever engine handles the PDF cleanly, found by rendering, not by reading the docs.

## Proposed Solution

1. Build one test table from public data: runs over several pages, wide enough to wrap, a free-text cell of about 600 characters, and a caption that a bookdown cross-reference points to.
2. Render it in a pagedown PDF through `gt`, `flextable` and `kableExtra`, and to the web book too, since an engine that serves both may save a second code path.
3. Record for each engine: header repeated on each page, page breaks, text wrap or overflow, caption and cross-reference, render time, and any hang. Keep the scripts and the rendered PDFs.
4. Choose the engine, then propose function families and names under `chf_`, mapped to `fpr_kable`, `my_dt_table` and `my_tab_caption`.

The finding goes in `research/table-engine.md`.

## Exploration (plan mode, 2026-11-12)

- PSCIS assessments since 2019 (`WHSE_FISH.PSCIS_ASSESSMENT_SVW`, filtered on
  `ASSESSMENT_DATE > "2019-01-01"`): 1,916 rows. `ASSESSMENT_COMMENT` length: median 123,
  p90 403, p99 823, max 1,495; 55 at 600 or more characters. The layer has no
  watershed-group column (`WATERSHED_GROUP_CODE` filter errors).
- 2021, UTM zone 9 alone: 201 rows, longest comment 396, so the sample must be drawn wide
  enough to reach 600.
- Reports' pagedown: `pagedown::html_paged` via `bookdown::render_book`, letter page,
  30 mm margins, 10 pt body, table font 9, caption no-break, `lof: true`.
- fpr#71 (kableExtra drops tables out of the pagedown List of Tables), fpr#96 (`scroll_box`
  unclosed div truncating a report), fpr#129 (global `font_set` default).

## Errors Encountered

| Error | Resolution |
|-------|------------|
| bcdata `Object WATERSHED_GROUP_CODE not found` on PSCIS assessments | Layer has no such column; filter on `ASSESSMENT_DATE` |
