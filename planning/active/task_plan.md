# Task: Backlog move 3: fit tables in the paged PDF from the browser's layout (#55)

**If we do it:** chef marks a table too wide and a row too tall in the paged PDF from the layout the browser prints, under whatever font, line height, padding and page the report sets, and warns where it acts. **If we never do:** the fit stays an estimate that misses under another font, a report rule on the cells, or kableExtra's Bootstrap padding, and a row it misses can hang `chrome_print()` or end the PDF at that table.

Members: #48 (the handler), #40 (a first row the estimate misses ends the PDF), #51 (Bootstrap padding). #45 is closed (superseded by #46 and #48). One PR into `scaffold`.

## Context

chef decides in R, at knit time, which `chf_kable()` tables are too wide (`chf-kable-wrap`) and which
rows too tall (`chf-kable-split`) from an estimate (`chf_kable_fit()`, `R/chf_kable.R:317`): Helvetica's
widths, chef's 1.3 line height, 1 px cell padding and a text block of 589 × 829 px unless
`chef.width_paged` / `chef.height_paged` say otherwise. #47's probe showed a paged.js `beforeParsed`
handler can measure the same things in the browser before pagination (0 px from #13's measures),
that a class set there takes effect, and that a warning thrown from a `setTimeout` reaches R through
`chrome_print()` without stopping the print. Where the estimate misses (another font, a report
rule on the cells, Bootstrap's 5 px padding from #51, a wrong `chef.*_paged`), an unmarked row too
tall hangs `chrome_print()` or ends the PDF at that table (#40), and an unmarked header too wide hangs
it. The handler closes that gap from the layout the browser really prints.

What exploration changed against the issue bodies:

- **The probe's `line-height: 1.6` case no longer reaches the table.** Since #46 (PR #52) chef
  sets the cells' line height itself at (0,2,3) (`inst/chf_kable/chf_kable.css`), so `lh16` and
  the 1.6 part of `all3` are gone. #48's done-when test ("the probe's `all3` table 7 and table 5")
  must be re-found: Phase 1 re-measures it.
- **The gap between a row measured alone and as printed is small near the limit.** From
  `research/table-engine/results_browser_fit.csv`: rows printed up to 4–8 lines taller than measured
  alone, but on short rows sharing a page with many others. The one row within 10 lines of the page
  height (lh16, table 7, row 5: 753 of 829 px) printed with no gap. A margin is enough; Phase 1
  confirms it on the new fixtures.
- **`chef.height_paged = 1e5` / `chef.width_paged = 1e5` make the R estimate miss
  deterministically**, with no dependence on installed fonts. The handler reads `@page`, not the
  options. The existing test "a first row that fits no page is moved once, and the print ends"
  (`tests/testthat/test-chf_kable.R:1464`) uses exactly this and asserts #40's bug. It becomes
  #40's done-when test.
- **`withr::local_options(kableExtra.html.bsTable = TRUE)` reaches #51's case**, as the test at
  `:1604` already does.
- Here: pagedown 0.24 (CRAN) with paged.js 0.1.43, kableExtra 1.4.0, bookdown 0.47. The probe
  recorded pagedown 0.25 with the same paged.js. No stale first-party package bears on the work.

## Decided at the gate

Answered by the owner on 2026-11-22, at the plan gate:

1. **What stays in R (#48 decision 1): (a) keep `chf_kable_fit()` as a floor.** The knit still
   marks and warns in the document. The handler adds only what the browser finds beyond R's marks,
   never removes one, and warns from `chrome_print()` only for what it adds.
2. **The margin (#48 decision 2): 3 lines**, at the line height the browser computes for the
   cells, the same rule R uses. Phase 1 checks it against the rows near the limit and widens it
   only if the data says so. Measuring each row with its page-mates is declined: it needs
   simulated pagination.
3. **#51: chef's stylesheet sets the padding it estimates too.** That is 1 px on the paged cells
   and none on the caption, above Bootstrap's rules, as #46 did for the line height. The handler
   measures as well. Bootstrap's grey, left-aligned caption stays and is stated as a limit.
5. **S1, the margin's blind spot (asked mid-run, 2026-11-22, answered by the owner): keep the 3-line
   margin and file it.** The adversarial fixture hangs (findings). The whole-table measure that
   catches it also marks row 119 of the plain 120-row test table at chef's default settings.
   Stated as a limit in `?chf_kable`; follow-up #66.
4. **#45 stays closed.** Under (a) the R estimate keeps the line height chef sets. A report rule on
   the cells stays a stated limit for the knit-time warning, and the handler covers it at print time.

## Phase 1: Re-find the cases the estimate misses, after #46

- [x] Re-run `research/table-engine/probe_browser_fit.R` under `default`, `georgia`, `a4` and `all3`
      (which is now Georgia on A4). Add a `bs` typography (`kableExtra.html.bsTable = TRUE`) and a
      `cellrule` one: a report rule on the cells above chef's specificity
      (`body .chf-kable-paged.chf-kable-paged > tbody > tr > td { line-height: 1.6 }`). Rewrite
      `results_browser_fit.csv`.
- [x] From it, pick the typography fixture for Phase 2: a table the estimate leaves unwrapped and a
      row it leaves unmarked that the browser finds too wide or too tall, the successors of `all3`
      table 5 and table 7. Record whether Georgia is present (the fixture skips where it is not).
- [x] Size the split margin. For rows within 10 lines of the page height, compare `printed_row`
      with `browser_row` on pages with no split row; confirm a 3-line margin covers them, or set the
      margin from the largest gap.
- [x] Record the numbers in `findings.md`.

## Phase 2: Tests first (failing on `scaffold`)

In `tests/testthat/test-chf_kable.R`, using `render_chf_kable()` and `print_pdf()` from
`helper-render.R`. Each test checks that its fixture reached the case: the knit emits no R warning,
so the R estimate missed. A test that does not reach its case fails; it does not skip.

- [x] **Row too tall, R estimate missed** (`chef.height_paged = 1e5`, `tall_tab(6, "tallrowend")`):
      the print finishes, every other id and `tallrowend` print, and `chrome_print()` raises one
      warning naming the table by its numbered caption and the row.
- [x] **#40, first row fits no page** (replaces `:1464`): every id prints, the numbered caption
      prints once, and a warning names the table.
- [x] **Header too wide, R estimate missed** (`chef.width_paged = 1e5`, the 13-column table at
      12 px that hung, `:1207`): the print finishes with every id, words break, the column floor
      holds (the header-width check from `:1224`), and a warning names the table.
- [x] **A typography the estimate misses** (Phase 1's fixture, skipped without Georgia): the print
      finishes, and the row splits or the words break, with a warning.
- [x] **#51** (`kableExtra.html.bsTable = TRUE`): print a row near the page height. The R
      estimate marks it at knit time, the PDF shows the row's start on a fresh page, and the cell
      and caption padding read as chef's. Check printed positions, as `:1604` does. The test fails
      on `scaffold`.
- [x] **No false or double marks (A3):** the render helper fails any paged print test on a `chef:`
      warning it did not ask for, so the default-typography prints and the #34 tests keep testing
      what they test, and a table the estimate already marked gets no second warning.
- [x] **#51's width hang (A2):** the 120-row 13-column table at 9 px under `bsTable` prints every id
      with no `chef:` warning and no wrap. It hangs on `scaffold`; the padding rule alone fixes it,
      so the handler cannot mask it (O2).
- [x] **A web font (B1):** a table in a font loaded through `@font-face` from a local TTF (Courier
      New, wider than the fallback) is measured in that font. Skipped where the file is absent.
- [x] Extend the dependency test (`:1329`) so it covers the `beforeParsed` hook. The web book still
      never marks anything (`:501`, `:1031` stay green).

## Phase 3: The handler (`inst/chf_kable/chf_kable.js`)

Add a `beforeParsed(content)` hook to the class that already holds `onOverflow`. It does nothing
outside paged.js. Plan review (`review-55.md`) folded in: B1, G1–G8, S1.

- [x] **Fonts first (B1):** the hook is `async`. It loads every `document.fonts` face not yet loaded,
      as paged.js's `loadFonts()` does, but before measuring: paged.js loads them only after
      `beforeParsed`, so a web font (pagedown's own Old Standard TT) would otherwise be measured in
      its fallback. Everything is caught inside, because a rejected promise stops paged.js and the
      print hangs.
- [x] **Text block:** the `@page` content box from paged.js's page variables, measured on hosts
      classed as a first, left and right page, and as each named page the stylesheets define
      (`pagedjs_named_page pagedjs_<name>_page`; pagedown puts every chapter on `chapter`). Subtract
      `--pagedjs-padding-*` and `--pagedjs-border-*` too (G4). Take the smallest width and height (the
      probe's `pageBox()`, `research/table-engine/probe_browser_fit.js`).
- [x] **Where to measure:** clone each `table.chf-kable` into an offscreen box, inside shallow
      copies of its ancestors (every attribute but `id`: class, style, lang, dir; G2), so a report
      rule such as `.section table` still applies. The width to fit is the width available inside
      those copies at the text block's width. Rules paged.js has taken out by then (`+`,
      `-of-type`, page-scoped) are a stated limit (G3).
- [x] **Captions in several pieces (G5):** skip a `table.chf-kable` with no body rows. The caption
      pieces the browser lifts into sibling tables before the table with the rows count against
      row 1's page and name the table.
- [x] **Width:** the header with each body row in a 1 px box. Where the widest exceeds the available
      width, add `chf-kable-wrap` if R did not. Then
      give each cell a floor, as `chf_kable_fit()` does: every header cell, plus each body cell that
      has no `min-width` of its own. The floor is 2.5 em, narrowed by bisection until the header and
      widest row fit, as `chf_kable_floor()` narrows it. A table R already wrapped is checked too,
      and where R's px floors (sized for `chef.width_paged`) still do not fit, they are narrowed the
      same way (G1). Only `thead` and `tbody` cells, never `tfoot` or a table inside a cell (G7).
- [x] **Height (after any wrap):** each row with the header, and row 1 with the caption, at the text
      block's width. Mark `chf-kable-split` where the row, the header (and caption), plus the
      border spacing exceed the text block less the margin (Phase 1; 3 × the cell's computed line
      height, or 1.2 em where it reads `normal`, G6). Only rows R left unmarked. Rows count in the first
      `tbody`, as `chf_mark_rows()` counts them (G7). The floors and class go on the copies before
      this pass.
- [x] **S1, the margin's blind spot:** build an adversarial fixture. A row about 4–5 lines under the
      threshold alone is followed by a row with a long unbreakable token in a narrow column. Print
      it. If it hangs, put the choice to the owner with the numbers (measure near-limit rows inside
      the whole table at the text width, or keep the margin and state it). Either way, record it.
- [ ] **Atomic per table:** measure first, change the source only after that table's measuring
      succeeds, and catch everything. On failure, R's classes stay as they are. Prove the failure
      path once by hand (a throw inside the measure): the print finishes with R's marks. Record it
      in findings (A5).
- [x] **Warn** once per table changed, from a `setTimeout` set in the hook (never a throw inside
      it). The message names the caption and says what was done (words may break; rows N start a
      new page). Prefix it `chef:` so it is identifiable among pagedown's runtime-exception lines.
- [x] **Time:** log the `beforeParsed` time for the 120-row table in `findings.md`. The probe took
      43 ms for 8 × 20 rows. Bisection adds layouts, so keep it bounded (about 12 iterations).

## Phase 4: The stylesheet (#51) and the R side

- [x] In `chf_kable.css`, set the padding the estimate assumes on the
      paged cells (1 px) beside the line-height rule at (0,2,3), and `padding-top/bottom: 0` on
      `.chf-kable-paged > caption`, above Bootstrap's `caption` rule. Bootstrap's caption colour and
      alignment stay (a look, not a fit), and are stated.
- [x] `R/chf_kable.R`: `chf_kable_fit()` stays as it is (gate decision 1). Update the comments that describe
      who marks what, and the dependency's comment (`chf_kable_dependency()`).
- [x] `?chf_kable` (roxygen, then `devtools::document()`): the paged PDF is also checked in the
      browser at print time, and its warnings come from `chrome_print()` in the build's output, not
      the document. The "first row the estimate misses" sentence goes (#40). Update the Limits
      bullet on the estimate's assumptions and the #51 bullet. Add the measuring limits (a named
      page; ancestor rules carrying an id).

## Phase 5: Records

- [x] `research/table-engine.md` (Phase 1's CSV is the record; the probe is not re-run once the
      handler is in, since it would mix R's marks with the handler's, O1): revise "Fitting from the
      browser's layout (#47)" with what shipped, Phase 1's re-run and the margin, and update the header line and the Limits section.
      Keep it short (#64 flags the file's length).
- [x] `CLAUDE.md`, the print paragraph: the handler marks what the estimate misses.
- [x] Grep `vignettes/chef.Rmd` and `README.Rmd` for sentences about warnings in the document or
      the estimate's limits, and revise any found.

## Owed at the end (reported, done after merge)

- [ ] Close #48, #40, #51 and #55 by hand after the merge (closing keywords do nothing on `scaffold`).
- [ ] Tick move 3 in `planning/backlog.md` (`/gh-pr-merge` step 9c).
- [x] File follow-ups naming move 3 for whatever of S1 is not done here.

## Validation

- [ ] Tests pass (`devtools::test()`; print tests on this Mac with Chrome)
- [ ] `lintr::lint_package()` adds no lint; `pkgdown::check_pkgdown()` clean
- [ ] `/code-check branch` clean (three-round floor)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the Phase 2 tests fail on `scaffold` (shown before Phase 3) and pass after. Restore
each defect (remove the handler's hook, drop the padding rule) and watch its test go red. Run the
full suite once before the PR, committed first.

