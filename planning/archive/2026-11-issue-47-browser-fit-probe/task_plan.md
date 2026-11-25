# Task: Probe: can chf_kable() fit tables from the browser's layout in the paged PDF, and warn in the knit? (#47)

**If we do this:** we learn whether chef can fit a table in the paged PDF from the layout the browser really prints, instead of an estimate in R, and we get a harness that renders a test book under any typography and compares the two. **If we never do:** chef's fit stays an estimate that assumes Helvetica, a 1.3 line height and a letter page. A report that restyles any of these can warn for a table that fits, miss one that does not, or hang the print on a row taller than a page (#40). The type scale (#46) and the line-height option (#45) are then judged by eye alone.

This issue is the **probe only**. It touches no package code.

## Context

chef decides in R, at knit time, which `chf_kable()` tables are too wide (`chf-kable-wrap`) and
which rows are too tall (`chf-kable-split`): `chf_kable_fit()` → `chf_kable_width()` /
`chf_kable_height()` (`R/chf_kable.R:282`, `:435`, `:520`). Those estimates assume Helvetica
metrics (`chf_text_px()`, `:786`), a 1.3 line height (`:322`, `:527`, `:686`), the browser's
default cell padding/spacing, and a letter text block of 589 × 829 px (`chef.width_paged` /
`chef.height_paged`). chef already ships a paged.js handler (`inst/chf_kable/chf_kable.js`,
`onOverflow`, #34). This probe asks whether a `beforeParsed` handler could measure instead of
estimate, and whether such a handler can warn in R. **Research only: no package code changes.**
The implementation is filed as its own issue from the answers.

Branch: `47-probe-can-chf-kable-fit-tables-from-the`, cut from **origin/scaffold** (the
integration branch; step 1b found it, and the launching session's note confirms it). The PR goes
into `scaffold`. #47 is closed by hand after the merge (CLAUDE.md: closing keywords do nothing
on scaffold).

## What the exploration found

- `research/table-engine/probe_row_height.R` already measures rows in Chrome. It does so
  **with page scripts off** (chromote, `setScriptExecutionDisabled`), so paged.js never runs.
  Its JS (clone the header plus one row into a box the text block's width) is the starting
  point for the handler's measurement. Its cases (rows 1–20 of the test table, 9/12 px,
  13/9 columns, row 5's comment repeated) are reused, so the new numbers line up with
  `results_row_height.csv`.
- `research/table-engine/probe_caption_low.R` shows how to build the tests' book unbundled
  (`self_contained = FALSE`), with chef loaded through `pkgload`, and then swap the copy of
  `chf_kable.js` under `<book>_files/` after the render. The probe handler goes in the same
  place: that is where an implementation would run from, after paged.js loads.
- `tests/testthat/helper-render.R` has the print setup (`MAC_CHROMIUM_TMPDIR`,
  `pagedown.remote.maxattempts`, muffling kePrint's `$ is not defined`). The probe copies it.
- `pagedown:::print_page()` on this Mac (pagedown **0.23**) turns `Runtime.exceptionThrown` into
  `warning(..., immediate. = TRUE)` and handles no console event. That is the same path the issue
  read in 0.24. chrome_print waits on `pagedownReady` after `Page.loadEventFired`, so the timing
  of a deferred throw relative to that wait decides whether it arrives before the print.
- Versions on this Mac: pagedown 0.23 and bookdown 0.46 (system library). The research file's
  other runs used pagedown 0.24 and bookdown 0.47. CRAN now has pagedown 0.25 and bookdown 0.48.
  chromote 0.5.1, kableExtra 1.4.0, knitr 1.52.
- The stale-package check lists no first-party package the probe uses (ngr, wet etc. are
  untouched here).

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-20, as proposed:

1. **Base: origin/scaffold, PR into scaffold.** From CLAUDE.md and the launching session's note.
2. **Versions:** before measuring, install CRAN's current pagedown (0.25) and bookdown (0.48)
   into the user library, re-read `pagedown:::print_page()` there for Q2, and record every
   version measured on (pagedown, paged.js, bookdown, kableExtra, Chrome, macOS). The
   alternative is to measure on 0.23/0.46 as installed. The recommendation is to upgrade, so the
   answers hold for what a report installs today.
3. **The other font is Georgia.** It ships with macOS and its widths differ clearly from
   Helvetica's. Configurations: default (Helvetica, pagedown's line height, letter 30 mm);
   Georgia only; `line-height: 1.6` only; A4 only; all three together. On A4, chef's estimate
   runs with `chef.width_paged`/`chef.height_paged` set to A4's text block, as `?chf_kable`
   tells a report to do.
4. **Reading back:** measurements come from chromote with page scripts **on**, so paged.js runs
   the real `beforeParsed` hook. The handler leaves its numbers in `window.chefProbe`, and R
   reads them once paged.js has finished. The warning cases (Q2) print through
   `pagedown::chrome_print()` itself, since its R side is what is under test.

Context from the launching session, sent as a message mid-run (it agrees with CLAUDE.md's
"Branches" and with the integration branch step 1b read from GitHub, so no step rests on it alone):

> Note from the launching session: chef's work lives on its integration branch `scaffold` (214 commits ahead of `main`, which holds only the initial commit), and its PRs (#31 to #42) all merge into `scaffold`. This worktree was cut at origin/main by mistake, so cut the issue branch from origin/scaffold and open the PR against scaffold.

## Phase 1: The harness

- [x] `research/table-engine/probe_browser_fit.js`, a paged.js handler with `beforeParsed(content)`:
      - reads the `@page` content box from paged.js's CSS variables on `:root` (page width and
        height less the margins), and records the raw values too;
      - for each `table.chf-kable` in the fragment, puts a clone in an offscreen box in
        `document.body` and measures, under the document's stylesheets:
        - the table's min-content width, with `chf-kable-wrap` taken off the clone, to compare
          with `chf_kable_width()["table"]`;
        - the header plus each single row at min-content, to compare with the `page` width;
        - each row's height and the header's height, laid out alone with the header in a box
          the text block's width, with the classes chef wrote, to compare with
          `chf_kable_height()$rows/$head`;
        - the computed font-family, font-size, line-height and padding of a cell, to show the
          document's stylesheets reached the clone;
      - stores the results in `window.chefProbe` with paged.js's version and the user agent;
      - a `mode` switch for the Q2 cases: `console.warn`; a synchronous `throw` in
        `beforeParsed`; a `throw` deferred with `setTimeout` from `beforeParsed`; one deferred
        from `afterRendered`; an unhandled promise rejection. Each message names the table by
        its caption.
      - a `mark` switch that adds `chf-kable-split` to one row in the fragment, to test that a
        class set in `beforeParsed` survives into the chunked layout.
- [x] `research/table-engine/probe_browser_fit.R`, with args `font= line_height= page=letter|a4
      mode= mark= cases= out= keep=`:
      - knits one book holding all the case tables, each as its own chunk with its own caption,
        under the given typography, through chef from the source tree;
      - appends the handler to the book's copy of `chf_kable.js`;
      - in measure mode, reads `window.chefProbe` through chromote and writes one row per table
        and per body row: the browser's widths and heights beside chef's estimate
        (`chf_kable_width()`, `chf_kable_height()`, run under the same options), the text block
        from `@page` beside chef's option, and the run's versions and `run_utc`;
      - in the warn modes, prints with `chrome_print()` (the print setup from the tests'
        helper) and records the R warnings caught, whether each one names the table, the print
        status and time, the page count, ids missing, `Table 1.x:` captions found, and for
        `mark` the page of the marked row and of the row before it.
- [x] Usage header in the repo's probe style: what it answers, its cases, how to run it, what
      it writes, and "run only while nothing else prints through Chrome".

## Phase 2: Measure

- [x] Install pagedown and bookdown as decided at the gate. Re-read `print_page()`'s
      exception and console handling in the installed version.
- [x] Measure all five typography configurations →
      `research/table-engine/results_browser_fit.csv`.
- [x] Run the warn modes and `mark` on the default configuration →
      `research/table-engine/results_browser_fit_warn.csv`. Keep the PDFs that answer a question
      under `research/table-engine/out/browser_fit/`.
- [x] Read the keepers by eye: did a print that "completed" print everything?

## Phase 3: Write up

- [x] New section in `research/table-engine.md`, "Fitting from the browser's layout (#47)",
      giving a measured answer to each of the issue's three questions, with the numbers (worst
      and typical gap between browser and estimate, per configuration, for width and row height)
      and where the estimate fails: a warning for a table that fits, a miss, or a split that is
      needed and not marked.
- [x] Header updates: Verified date, Issues (#47), Produced by (scripts, run times in UTC,
      results files), and the versions. New lines in Limits (one machine, one Chrome, one
      alternate font).
- [x] `research/README.md` row for table-engine.md mentions #47.

## Phase 4: File the implementation issue

- [x] File the implementation issue from Phase 3's answers. It states what a handler can
      measure and set before chunking, the warning path that works (or that none does without a
      pagedown change, described for our fork first), and whether #45 is still needed. If no
      warning reaches R, it carries the plan-gate choice between accuracy in the PDF and a
      warning in the knit. It is written as if the repo were already public (no client names,
      hosts or private-repo references).
- [x] Comment on #47 linking the issue and the research section. #45 and #46 get a comment only
      if the answers change what they should do.

## Owed at the end (reported, done after merge)

- [ ] Close #47 by hand after the PR merges into scaffold.

## Validation

- [x] Tests pass. No package code changes, so this is a confirmation run: `devtools::test()`
      unchanged, and R CMD check on the PR (research/ is in `.Rbuildignore`).
- [x] `/code-check` clean (each commit, or once with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:
- Harness: a measure-mode run on the default configuration reproduces
  `results_row_height.csv`'s Chrome row heights for the shared cases (same rows, same
  typography) to within a px. That shows the in-handler layout matches the scripts-off
  layout #13 measured.
- `@page` read: the default configuration reports 589 × 829 px (letter, 30 mm), and A4 reports
  its own text block (≈ 567 × 896 px).
- Q2: every claim about a warning cites the R warning text caught in
  `results_browser_fit_warn.csv`, plus the PDF's page count, ids and captions.
- The `git diff` against scaffold touches only `research/` and `planning/`.
