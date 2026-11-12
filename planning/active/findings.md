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

## Harness runs

First runs 19:17–19:48Z on a table whose comments included an 88-character URL; code-check
round 1 found the URL (and a project name in its path). The table was rebuilt without URL
comments (longest word in a comment now 17; in the table, 19) and everything re-run
19:59–20:24Z, plus the `wrap` runs at 20:36Z after round 2; the numbers below are from those. `research/table-engine.md` carries the full results table.

- Control `chrome_print()` of a trivial page: ok, 2.8–3.3 s, in each of the eight invocations.
- **gt**: 7 pages at any size or column count, with at most two pages of rows (99–109 of 120
  ids missing) and columns cut at the right margin. gt's wrapper div sets `overflow-x/y`
  (`hidden` or `auto`), which paged.js does not split; `gt_visible` (overflow forced
  visible) adds one page at 6.75 pt or 9 columns, then ends.
- **kableExtra** 9 pt × 13 columns: timeout, whole or cut comments, with no long token in
  the data. 9 pt × 9 columns, 6.75 pt × 13, and any word allowed to break (alone or with a fixed layout)
  all print. Inference: the table's
  narrowest layout wider than the text block triggers the hang (not measured directly).
- **flextable**: timeout with the shadow DOM; with `ft.shadow = FALSE` timeout at 9 pt and
  6.75 pt × 13, prints at 9 pt × 9 columns but its caption is unnumbered and the
  cross-reference prints `??` in paged output (web is fine).
- **fpr_kable as shipped**: scroll box clips the PDF table to 10 rows (110 missing).
- **Split rows lose data**: in 5 of 8 kableExtra/fpr_kable runs with split rows, at least one
  crossing id is absent from the PDF text; the continuation of a split row prints without its
  first cells. `tr { break-inside: avoid; }` gives 0 split and 0 missing (6.75 pt × 13).
  Combined with fixed layout it timed out (cause not isolated).
- **Any word may break** (`overflow-wrap: anywhere`): kableExtra 9 pt × 13 columns prints
  (20 pages; 18 with rows whole) instead of hanging, but ids, names and roads break
  mid-word. flextable ignores a page's `table-layout: fixed` (its class rule sets `auto`), so
  its "fixed" runs were this rule plus rows whole: 13 columns printed, ids wrapped, `??`.
- **Rows kept whole is not a guarantee**: both flextable runs with `break-inside: avoid`
  lost row 197446 (page 13 ends at 197445; no page carries it), though the row is in the
  input HTML. In kableExtra the rule kept all 120 rows (code-check round 3).
- **List of Tables** empty for every engine (`loft.lua` reads pandoc Table nodes only).
- **Caption + cross-reference**: resolve in every web page (44 of 44) and every printed PDF
  except flextable without the shadow DOM (`??`) and gt_visible at 9 pt with 13 columns
  (the numbered caption text is not found in the PDF).
- **kableExtra `font_size`** is px: `font_size = 9` renders 6.75 pt.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| bcdata `Object WATERSHED_GROUP_CODE not found` on PSCIS assessments | Layer has no such column; filter on `ASSESSMENT_DATE` |
| Web run deleted the PDF the paged run of the same stem had just written | `unlink(pdf)` only on the paged run |
| `check_outputs.R` matched "Table 1"; bookdown numbers within the section ("Table 1.1") | Match `Table [0-9]+(\.[0-9]+)?` |
| Checker anchored `_cut[0-9]+$`, so `_cut300_f9` etc. were checked against whole comments | Unanchored pattern capturing the number (code-check round 1) |
| Checker's 20 pt id-column slack dropped pages whose ids printed shifted after a split | 40 pt slack (code-check round 1) |
| Control rows replaced each other across invocations | Control rows kept, one per invocation |
| Split-row count missed rows that continue in a cell other than the comment, and the last row | Count pages carrying words found only in the previous row (code-check round 2) |
| Region "above the first id" includes the first row's own text: kableExtra centres cells vertically | Match the previous row's own tokens, excluding the first row's |
| Wrapped ids ("197," / "380") read as 119 rows missing | `id_fragments` column flags them; research table says "ids wrap" |
| Joining wrapped id pieces made false ids from nearby numbers and hid a lost row | Removed; a run with more than 50 digit pieces in the id column is marked `ids_wrapped` and its id-based columns are NA (code-check round 3) |
| id column moved right after a split row (151 pt against 93 pt) | 80 pt slack (code-check round 3) |
