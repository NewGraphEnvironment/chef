# Task: Pick the table engine: render one long table through gt, flextable and kableExtra in the paged PDF, then name the functions (#1)

## Problem

The paged PDF is where report tables break: tables that run over several pages, wide tables and long free-text cells (a cell of about 600 characters has hung `pagedown::chrome_print`). The web book and Shiny are easier, because `DT` handles interactive tables. chef should be built on whichever engine handles the PDF cleanly, found by rendering, not by reading the docs.

## Context

chef is an empty scaffold (no `R/` code, no imports). Before any function is written, the
issue asks for one long table rendered through `gt`, `flextable` and `kableExtra` in a
pagedown PDF (and the web book), so chef is built on whichever engine comes out clean and
its `chf_` names follow from that. The finding goes to `research/table-engine.md`.

What exploration turned up:

- `fpr_kable` (fpr `R/fpr_kable.R`) is `knitr::kable() |> kableExtra::kable_styling()` plus
  optional `footnote`, `column_spec`, and a `scroll_box` on by default. Its default
  `font = font_set` is a global (fpr#129). fpr#71: a `kable` run through kableExtra drops
  out of pagedown's List of Tables. fpr#96: `scroll_box` plus odd characters left an
  unclosed div that cut a report short.
- `my_dt_table` / `my_tab_caption` (staticimports, seen in the template report's
  `scripts/staticimports.R`): DT with filter, Buttons (excel/csv), FixedColumns, and a
  caption written as raw `<table><caption>(#tab:label)…` so bookdown numbers a DT widget.
  DT is the web/Shiny path whatever the PDF engine turns out to be.
- The reports render the PDF with `pagedown::html_paged` through `bookdown::render_book`,
  letter page (8.5 × 11 in), 30 mm margins, 10 pt body, `font_set <- 9` for tables,
  `caption { break-inside: avoid; break-after: avoid }`, `lof: true`.
- soul's `code-check-r.md`: a ~600-character kable cell hung `chrome_print` indefinitely,
  showing up as a Chrome timeout; a trivial `chrome_print()` separates Chrome from the document.
- Public data: the PSCIS assessment layer (`WHSE_FISH.PSCIS_ASSESSMENT_SVW`, bcdata) has
  1,916 assessments since 2019, and 55 of them have an `ASSESSMENT_COMMENT` of 600 or more
  characters (longest is 1,495), so the long cell is real field text, not lorem ipsum.
- Installed: gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, pagedown 0.24, bookdown 0.47,
  DT 0.34.0, pdftools, poppler (`pdftoppm`, `pdftotext`), Chrome.

## Decided at the gate

- **Base branch is `scaffold`, not `main`** (user, 2026-11-12): the scaffold branch carries
  the first work, per r-packages.md "Branching for SRED". The issue branch is cut from
  `origin/scaffold` (CLAUDE.md sync pushed there first, at `1868973`), and **its PR targets
  `scaffold`**. `scaffold → main` comes later as the one PR that carries the R&D cross-reference.
- Test data comes from PSCIS through bcdata, fetched once by a committed script into a
  committed CSV, so a render needs no network.
- The harness is research, not package code: it lives under `research/table-engine/`
  (already in `.Rbuildignore`), and nothing is added to `DESCRIPTION`.
- The rendered PDFs are committed, as the issue asks. Gitbook output is not (its `libs/`
  are large); the web results are recorded in the results table.
- Names are a *proposal* in the research file, for the user to settle at PR review.
  Per-function issues are filed only once the names are agreed (owed, below).

## Phase 0: Planning scaffold
- [x] `planning/` with `active/`, `archive/` and README (part of the baseline commit)

## Phase 1: The test table
- [x] `research/table-engine/make_table.R`: fetch PSCIS assessments since 2019 with
      bcdata, keep about 12 columns (crossing id, stream, road, date, crossing type,
      diameter, length, outlet drop, slope, final score, barrier result, habitat value,
      comment) and about 120 rows, including the longest comments; write `table.csv` with
      the retrieval date and the Open Government Licence – British Columbia attribution
- [x] `stopifnot()` that at least one comment is 600 or more characters, and that the row
      count is enough to run over 3 or more letter pages
- [x] Control: `chrome_print()` a trivial HTML file and record that it works, so a later
      timeout points at the document and not at Chrome

## Phase 2: Render harness
- [x] `research/table-engine/table-engine.Rmd`, with the engine as a parameter: `gt`,
      `flextable`, `kableExtra`, plus `fpr_kable` as it stands today as the control (what
      reports ship now). Each has a caption, a `\@ref(tab:…)` cross-reference in prose, and
      `lot: true`
- [x] `research/table-engine/table-engine.css`: copy the report rules that affect tables
      (letter page, 30 mm margins, 10 pt body, 9 pt table font, caption no-break), written
      fresh rather than copied from a report repo
- [x] `research/table-engine/run_engines.R`: one R process loops over engine ×
      {pagedown PDF, gitbook}; each render runs through `tryCatch` with
      `chrome_print(timeout = 120)` and is timed with `Sys.time()`; it writes
      `results.csv` (engine, output, seconds, status ok / timeout / error, message)
- [x] For any engine that hangs or overflows, add one variant with the comment cut to
      300 characters, to show whether the long cell is the cause (the code-check-r.md finding)
- [x] PDFs to `research/table-engine/out/<engine>.pdf`; gitbook output gitignored

Built as: each run in its own `callr::r()` process; the 300-character variant run for
every engine from the start (plan review #10); the web book rendered with
`bookdown::html_document2`, the format `bookdown::gitbook` builds on, so one page per engine
rather than a book. Diagnostics added after the first run, each with its own PDF: type size
(`font=`), column count (`ncol=`), rows kept whole (`avoid=`), fixed layout (`fixed=`), and the
`gt_visible`, `flextable_flat`, `fpr_kable_noscroll` and `DT` engines.

## Phase 3: Record
- [x] Mechanical checks per PDF (`pdftools::pdf_text()`): pages containing the header
      text versus pages containing the table (header repeat), `Table N` resolved with no
      `??` or literal `@ref` (cross-reference), the caption present in the List of Tables
      page (fpr#71)
- [x] Visual checks: `pdftoppm` each table page to PNG and read it for rows split across
      pages, table wider than the margins, and the long cell wrapping or overflowing
- [x] Web book: caption numbering and cross-reference resolve in gitbook, for each engine
- [x] `research/table-engine.md`: the answer first; a results table (engine × header
      repeat, page breaks, wrap/overflow, caption + cross-ref, List of Tables, render
      time, hang); method; limits. Provenance line under the H1 (Verified / Issues /
      Produced by)
- [x] `research/README.md` index (one row)

## Phase 4: Choose and name
- [x] Choose the engine in `research/table-engine.md`, listing every check and which way
      it points; say where DT stays the web/Shiny path regardless
- [x] Propose `chf_` families and names, mapped to `fpr_kable`, `my_dt_table` and
      `my_tab_caption`, with the forwarder each old home keeps (warn once, call the new
      function) and the fpr issues the move settles (fpr#71, #96, #129: options in place of
      `font_set`)
- [x] Update CLAUDE.md above the marker ("First, the engine" → the choice) and
      `dev/dev.R` step 7 (the imports that follow)

## Owed at the end (reported, done after merge)
- [ ] Once the user agrees the names, file one chef issue per function (issue-per-function)
- [ ] `scaffold → main` PR, when the scaffold branch's first work is complete

## Validation
- [x] Tests pass (no package code changes; `devtools::check()` still clean, with `research/` ignored)
      — no package code changed and the tarball ships no `research/` or `planning/` (0 files).
      `R CMD check` is not clean on the scaffold itself: the build drops its empty
      `tests/testthat`, so `testthat.R` errors, and there are no examples or NEWS entries.
      This branch changes none of the shipped files; the first function's issue brings tests.
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
      — four rounds against `origin/scaffold`, ended by round 4's enumeration (`review-round*.md`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How it is proved: `run_engines.R` finishes with one `results.csv` row per engine × output,
and no row is missing even when an engine hangs; the control print succeeds; each committed PDF
is opened page by page as PNGs before its row in the results table is written; the mechanical
checks are in the script, so the table can be regenerated; `R CMD build` ships no `research/`.

