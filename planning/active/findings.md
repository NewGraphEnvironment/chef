# Findings — Backlog move 4: forwarders from fpr and staticimports, once chef is public (#56)

## Issue context

Move 4 of `planning/backlog.md`, batch 4: #15 (`fpr_kable()` forwarder) and #17 (`my_dt_table()` and `my_tab_caption()` forwarders). Both wait on chef being public, which it is (v0.3.1 when the plan was drafted, 0.4.0 since 2026-12-17; public since move 9). The forwarders land in fpr and staticimports through an issue filed in each; this repo's own paths do not change.

## Explored at the park (2026-12-17)

- fpr's `fpr_kable()` takes `font = font_set`, a global set in a report's setup chunk: the error fpr's global-defaults issue describes (`object 'font_set' not found` in a scripted build). Everything else in its signature matches `chf_kable()` by name and order (`dat, caption_text, font, footnote_text, scroll, scroll_box_height, col_width_min, width_min, ...`), but `chf_kable()`'s `scroll` default is `NULL`, not `TRUE`.
- fpr calls `fpr_kable()` internally: `fpr_table_cv_summary_memo.R` (once, as `fpr::fpr_kable`) and `tables.R` (three calls); a forwarder that warns would warn from fpr's own table functions unless those move to `chef::chf_kable()` too.
- fpr imports knitr, kableExtra and rlang, not lifecycle; fpr's open issue on deprecating forwarders suggests `lifecycle::deprecate_warn()` for its `bag` forwarders. staticimports has no deprecation mechanism and copies code into reports, so it cannot depend on lifecycle or rlang.
- staticimports' `my_dt_table()` and `my_tab_caption()` are in `inst/staticexports/ng_reporting.R`; one open issue there concerns `my_dt_table` links as full-path urls.
- chef: `chf_lt()` refuses `escape` (R/chf_lt.R, comment at the `...` guard); `chf_caption()` takes `label = knitr::opts_current$get("label")`. this repo's PR #93 changed the default tip (it merged and released as chef 0.4.0 on 2026-12-17, after the park); the #17 snippet is indifferent to it.
- The batch members check on batch 4: `FREE #15`, `FREE #17`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `lt::lt_html(tbl, ~ tidyselect::where(...))` stored `html_cols = "x"` (the variable the formula names), so cells drew as escaped text | lt reads a formula with `all.vars()`, not tidyselect: pass a character vector of column names (`names(dat)[is_text]`) |
| `my_dt_table(page_length = -1)` through `chf_lt()` stops ("must be one whole number of 1 or more") | forwarder passes `max(nrow(dat), 1L)`; the pager menu already offers all rows |

## Plan review (2026-12-17)

See `review-plan.md`. Probed by me before folding: `chf_caption()`'s tag prints `<table style="width: 100%;">` then an indented `  <caption>(#tab:x)...</caption>` (htmltools pretty-prints), against the old copy's column-0 `<caption>`; and the memo function's `booktabs = TRUE` against `chf_kable()`'s own (R/chf_kable.R, `knitr::kable(..., booktabs = TRUE, ...)`), a duplicate argument. Not probed yet: whether bookdown reads the indented caption (Phase 1).

## Phase 1 probes (2026-12-17, against chef 0.3.1 at 9b00b56; re-run on chef 0.4.0 (09c1789) after main moved, below, lt 0.5.32, bookdown 0.48, pagedown 0.25, knitr 1.52, kableExtra 1.4.1, rlang 1.3.0, R scratch library installed by `pak::pak("NewGraphEnvironment/chef")`)

Probe scripts and renders are in the session scratchpad, not committed. Each line says what was run and what it returned.

### fpr_kable() to chf_kable()

- Reads: fpr's open issues the backlog names: fpr#141 (deprecating forwarders for the four helpers now in `bag`; suggests `lifecycle::deprecate_warn()`, names no text) and fpr#129 (global defaults to `getOption()`; its `fpr_kable()` example is `font = font_set`). fpr#96 is a knit that truncates after `Div ... unclosed` (a warning), and the data that reproduces it is not available here: no probe is possible, so the fpr issue says "may close". #15's gloss of it ("the scroll box that drops rows in the paged PDF") is wrong and is corrected in #15's body. fpr#30 (`fpr_table_fish_density(scroll = ...)`: "formal argument scroll matched by multiple actual arguments") is exactly the duplicate that the `scroll` formal on the fish table functions removes, so the fpr PR closes it. fpr#71 (List of Tables) is chef#12, open.
- decision 1's text stands: fpr#141 names no warning text (it suggests lifecycle, which fpr does not import: fpr imports rlang).
- `chf_kable()` takes every `fpr_kable()` call shape: positional `(dat, caption, font, footnote)`, named with `col_width_min` and `width_min`, `digits` and `format.args` through `...`, `scroll` unset (a scroll box on the web, none in the paged PDF), `scroll = FALSE`, `scroll = TRUE`.
- **decision 5 corrected:** `booktabs = TRUE` passed through `...` does NOT error, in fpr's `fpr_kable()` or in chef's `chf_kable()`: `knitr::kable()` has no `booktabs` formal, so a repeat in `...` is accepted. `fpr_table_cv_summary_memo()` therefore does not error today; its `booktabs = TRUE` is redundant, and the fpr PR drops it as tidying, not as a fix. Only `scroll` (a real formal) errors when repeated: `scroll = F, ...` in `fpr_table_fish_site()` and `fpr_table_fish_density()` with a caller's `scroll` raises "formal argument "scroll" matched by multiple actual arguments" (reproduced; fpr#30).
- The memo function's output is HTML: its report knits to `pagedown::html_letter`, a paged.js format; `chf_output()` reads a paged.js knit as `"paged"` (checked with `pagedown::html_paged`: `chf_output()` returned `"paged"`).
- A paged knit (`bookdown::render_book(..., "pagedown::html_paged")`): no scroll box with `scroll` unset; `scroll = TRUE` prints "chf_kable(): no scroll box for ... in the paged PDF ... scroll = TRUE is ignored there." in the document; `font = 9` reached the table (`font-size: 9px`); no `font` given and no `font_set` gave 11px (`chf_font()`, web).
- The forwarder written as in decision 4 (`font` passed when given or when `exists("font_set", envir = globalenv())`, `scroll` only when given) ran in a two-chapter gitbook and paged build. With `rlang::warn(.frequency = "once", .frequency_id = "fpr_kable", call = NULL)` the warning printed once per chapter under `new_session: yes`: 1 in each of the two chapter pages (gitbook), 2 in the one paged page. The text printed `## Warning: ...` in the knit.
- A chunk label with `_` and `chf_kable()`: it renders and the caption is unnumbered, as `fpr_kable()`'s was (checked: `tab_under` printed no "Table N:", `tab-ok` printed "Table 1:").
- `fpr_table_bcfp_html()`'s pipe, `chf_kable() |> kable_styling(c("condensed"), full_width = TRUE, font_size = 18) |> add_footnote(..., notation = "symbol") |> readr::write_file()`, runs: 18px and the footnotes are in the written file.
- `pak::pkg_deps()` on a scratch copy of fpr's DESCRIPTION with `Imports: chef` and `Remotes: NewGraphEnvironment/chef` resolved chef 0.3.1 (github; chef 0.4.0 on the re-run) and, through chef's own `Remotes:`, `yihui/lt` 0.5.32 (github). `install.packages()` and renv were not probed.

### my_dt_table() to chf_lt()

- The old copy is `ng_reporting.R` on staticimports' default branch `ng` (the repo is our fork of `wch/staticimports`; `main` is the upstream mirror). Its DESCRIPTION is Winston Chang's: `Imports: here, utils`, `Suggests: rmarkdown, knitr, testthat (>= 3.0.0)`, tests under `tests/testthat/`.
- `escape = FALSE`, `escape = TRUE`, a vector `escape` and any other DT argument (`filter`, `rownames`, `options`, `style_input`) each stop in `chf_lt()` with chef's message naming it. A vector `escape` is a legal DT argument, so the forwarder stops it with its own message.
- `col_align = "dt-center"`, `"dt-left"`, `"dt-right"` stop in `chf_lt()` (it takes the bare word): the forwarder strips `dt-`. Any other class (`"dt-center dt-nowrap"`, `"dt-justify"`) stops with chef's message.
- `page_length = -1` and `Inf` stop in `chf_lt()` ("must be one whole number of 1 or more"). The forwarder passes `max(nrow(dat), 1L)`; the pager menu then reads `n 5 10 25 50 all`. A 0-row table with `page_length = nrow` stops, so the `max()`.
- Positional DT order does not reach `chf_lt()`: `chf_lt(d, 3, 10, "center", "11px")` stops, since `caption_text` is the second argument. The forwarder passes by name.
- `caption =` (a DT argument) partial-matches `caption_text` and works (title "Cap"); so the forwarder passes no `caption_text` of its own.
- `lt::lt_html(tbl, cols)` takes a character vector of names; a formula is read with `all.vars()`, not tidyselect. Rendered in headless Chrome (chromote), a link column and a factor column given as names drew as links and italics (2 anchors and 2 `<i>` in the table); a table with no text column, `cols = character(0)`, renders.
- The CSV download of an `lt_html` column holds the cell's HTML as written, tags included (`<a href='http://x.test/u1'>link one</a>`), captured from the download blob in Chrome. `my_dt_table()`'s CSV held the link text only (staticimports#16: "just the `anchor_text` string is what gets exported"), so with lt the URL is in the export. The new staticimports issue says so and notes the tags.
- The forwarder (the snippet in the staticimports issue) ran with `cols_freeze_left = 2, page_length = 25, escape = FALSE` (html_cols `a f`, pager `25 5 10 50 all`, 2 frozen), `escape = TRUE` (dropped), `col_align = "dt-left"` (left), `page_length = -1`, a DT caption, a stray `filter` (stops), `font_size` unset (11px) and given. With `options(nge.forwarded.my_dt_table = TRUE)` the warning printed once and not on the second call.
- Report repos on this machine (grep over `~/Projects/repo`, excluding `renv`, `docs`, `planning`, `research`, chef's own checkouts and a second worktree of one report, which repeats its calls): 92 `my_dt_table(` calls in 50 files, in reports, package READMEs and blog posts alike (about 14 are not in a report; the one piped into `DT::` is in a README). 39 pass `escape = FALSE` and 1 `escape = TRUE`; 67 pass `cols_freeze_left`, 39 `page_length` (none `-1`), 2 `font_size`; none passes `col_align`, `style_input`, `caption`, `filter`, `options`, `rownames`, `extensions` or `buttons`. One call is piped into `DT::formatRound()`, which an lt table breaks; the issue lists `lt::lt_format()` as its replacement.
- Gone with `chf_lt()` (NEWS 0.2.0): the Excel button and dragging columns into another order. The pager menu changes from `5 10 25 50 All` to the first page length, then `5 10 25 50 all`.

### my_tab_caption() to chf_caption()

- **decision 6 settled:** `chf_caption()`'s tag prints an indented `<caption>`, and bookdown numbers it anyway. A real `bookdown::html_document2`, `bookdown::gitbook` and `pagedown::html_paged` render of the old copy, the forwarder (`cat(as.character(do.call(chef::chf_caption, args)))`) and an unindented variant: all three captions numbered ("Table 1:", "Table 1.2:") and `\@ref(tab:...)` resolved in all three formats. The snippet stays as #17 states it; no `htmlPreserve()` and no unindent are needed.
- A chunk label with `_` stops in `chf_caption()` with its message, in `html_document2`.
- chef 0.3.1's `chf_caption()` defaulted to `tip_flag = TRUE` and the DT-worded tip text; chef 0.4.0 (PR #93, merged 2026-12-17 15:03 UTC) defaults to no tip, supplies no tip text, and stops on `tip_flag = TRUE` with no `tip_text`. A forwarder that passes the tip arguments only when the caller gave them follows either default: a report that relied on the old default tip loses it on 0.4.0, which the staticimports issue says.

## Round 1 of /code-check and the chef 0.4.0 re-run (2026-12-17)

- main moved while round 1 ran: PR #93 merged and chef 0.4.0 was released (2026-12-17, 15:03 and 15:06 UTC), after the park. Merged into the branch; chef reinstalled into the scratch library (0.4.0 at 09c1789, lt 0.5.32). Re-run: `chf_kable()` call shapes, the `my_dt_table()` forwarder (every translation), `pak::pkg_deps()` (now chef 0.4.0 and lt 0.5.32), the `my_tab_caption()` forwarder in a real `html_document2` render, the headless-Chrome check of `lt_html` cells and the CSV blob, the two-chapter gitbook render (one warning in each chapter) and the paged build (`chf_output()` `"paged"`, the `scroll = TRUE` message): the same results, except that a call with no tip arguments now prints no tip, and `my_tab_caption("x", tip_flag = TRUE)` stops with chef's error. The filed issues were edited to say so.
- The round found the report scan counted chef's four worktrees (a roxygen mention of `my_dt_table()` read as a call) and a second worktree of one report. Re-run without them: 92 `my_dt_table(` calls in 50 files (39 `escape = FALSE`, 1 `escape = TRUE`, 67 `cols_freeze_left`, 39 `page_length`, 2 `font_size`, none `col_align`, `style_input`, `caption`, `filter`, `options`, `rownames`, `extensions` or `buttons`, 1 piped into `DT::`) and 73 `my_tab_caption(` calls in 35 files (all labels ASCII letters, digits and `-`, none in a `.qmd`). The earlier 104, 44, 72, 41, 79 and 46 are replaced in the filed issues.
- The fpr issue gained what the round found it left out: fpr's own table functions took `font` from `font_set` through `fpr_kable()`'s default, and `chf_kable()` never reads it; the PR keeps the size through the same rule the forwarder uses. fpr#129 lists `font_set` and `photo_width`, not `my_site`.
- `research/table-functions.md` said the move "closes fpr#96 and fpr#129"; corrected here to what the filed issue says.
