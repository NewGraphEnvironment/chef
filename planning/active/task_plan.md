# Task: Backlog move 6: how paged.js lays a table out across a page (#70)

**If we do it:** chef's paged.js handler is checked against the two page-layout faults still open: a row that prints taller beside its page-mates than alone, and a table after a page-opening heading that prints its caption and first rows twice. Each is fixed in chef or, if the fault is pagedown's, reported upstream from our fork. **If we never do:** a row a few lines short of a page can still hang `chrome_print()` with no warning, and a table straight after a chapter's heading can print twice, after a blank page.

## Context

Two faults remain in how paged.js places a `chf_kable()` table on a page, both seen only in a print:

- **#66** A row a few lines short of a page, followed by a row with a long unbroken word in a narrow
  column, hangs `pagedown::chrome_print()` with no warning. The row is measured alone with its
  header (R's estimate, and the browser's measure since #48), with a three-line margin. Beside the
  later row its column narrows and it comes out taller than a page. Kept whole, it cannot be placed.
- **#38** A table right after a heading that opens a page (a `##` heading at the start of a chapter,
  or the chapter heading itself) prints its caption and first rows twice, after a blank page, with
  chef's handler or without it. Not yet known: chef's (rows kept whole) or pagedown's.

One PR into `scaffold`, branch `70-backlog-move-6-how-paged-js-lays-a-table` from `origin/scaffold`
(464956b). #70 has no comments.

## What exploring found (shapes the plan)

- **paged.js 0.1.43 checks a page for overflow only after a budget of characters**, the running
  average of the last four pages (1,500 at first), and after every node from then on
  (`renderTo()`, the `length >= this.maxChars` branch, where `length` is reset only when a break is
  found). So the rows laid out beside a row are not bounded by the page's height, and the budget is
  unknown before layout. A measure made in `beforeParsed` has to guess that window: too wide a guess
  marks rows that print whole (the whole-table measure declined at move 3 marked row 119 of the
  plain table), too narrow a guess misses the hang. Both candidates in #66's body are guesses of
  this kind. The second (each column's widest unbroken run among later rows) also misses a later
  row whose long breakable text takes width from the tall row's column.
- **paged.js hands every overflow it finds to `onOverflow(overflow, rendered, bounds, layout)`**,
  with the layout itself as the fourth argument, before it makes the break. chef's handler already
  acts there for #34. A row that cannot be placed shows there as an overflow that starts at the
  first body row on its page.
- pagedown repeats a continued table's header in its `layout` hook, before the overflow check, so
  the header is on the page when the check runs.
- pagedown's `hooks.js` carries its own attempt at a duplicated-heading fault tied to
  `break-after: avoid` on headings (its first handler, citing `rstudio/pagedown#131`). #38's shape,
  content printed twice next to a heading kept with what follows, sits beside it.
- pagedown 0.24 is installed and 0.25 is on CRAN. `inst/resources/js` and `inst/resources/css` are
  the same in both (no diff between the `v0.24` tag and `main` on our fork), so no upgrade is needed
  for these measurements. Reports state both versions.
- No first-party package chef uses is stale.

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-24, as written, with no change asked. Decisions 1, 2 and 4 are mechanism, made by the planning session; decision 3 reads the issue's "fix it on our pagedown fork" as "queue it for the fork", which the gate let stand.

1. **#66, the bound (mechanism, decided in the plan):** no prediction. The handler acts where
   paged.js finds that the row cannot be placed: in `onOverflow`, when the overflow starts at the
   first body row on its page of a `chf_kable()` table, that row gets `chf-kable-split` (on the page
   and on the source row), the overflow is found again from the layout, and one warning reaches R
   naming the table and the row. It marks only rows paged.js could not place, so the plain 120-row
   table cannot gain a mark, and a row that starts its page is the one place a row can break without
   losing its start. Phase 1 measures whether the layout reaches `onOverflow` in that state. If it
   does not (Chrome hangs before the hook), the fallback is the first candidate in #66, narrowed:
   only for rows the whole-table measure flags, lay the row out with its header and the rows after
   it, one more row at a time, and mark it where its height passes the page. The second candidate
   is not built unless both fail.
2. **The three-line margin stays** in R and in the browser's measure. The handler still never
   removes a mark R set.
3. **#38, whose fault (measured, Phase 1):** a plain `knitr::kable()` table in the same book decides.
   - chef's (it needs rows kept whole or chef's stylesheet): fixed in chef in this PR.
   - pagedown's or paged.js's: this PR files an `upstream-draft` stub on our pagedown fork with a
     reprex that uses no chef, the versions, the lines and that it does not block; the fix on the
     fork is a fork session's work; nothing is posted upstream (the fork's one open draft, #34's, is
     still unposted, and upstream gets one item at a time). chef's handler carries a remedy only if
     it is a small, tested step in `onOverflow`, as #34's was; otherwise `?chf_kable` states the
     limit and #38 stays open naming the stub. **This reads #70's "fix it on our pagedown fork" as
     "queue it for the fork", per the convention that the finding session captures and a fork
     session fixes. Say at the gate if the fork's fix should be written in this run instead.**
4. **Split rule:** if either remedy turns out to be more than this PR's work, the PR carries the
   probe and the other fault, and the rest is filed as its own issue naming move 6, left out of
   `planning/backlog.md`.

## Changed after the gate (2026-11-24, by measurement and the Plan review)

Phase 1's probe and the Plan review (`review-70.md`) changed three things the gate approved. Each is
mechanism; none is a new fork.

- **Decision 1, #66: the row keeps its page whole, and nothing is marked.** The print does not hang
  in Chrome: paged.js loops. The tall row fits its page alone; beside row 6 it grows, leaves the
  page with its `tbody`, and paged.js starts the next page at the source tbody's first row, so rows
  1 to 5 lay out again, for ever. The handler now starts the overflow after the first row where
  paged.js's own break would restart the table or end the PDF (after `moved()` has declined: a
  resumed table, or one that opens its page) and that row fits with the rows after it hidden. An
  earlier form ran before `moved()` and read the reason from the row's box; code-check rounds 2
  and 3 found that wrong twice. No split, no class, no
  warning. #66's done-when ("row 5 marked") is revised in its body to "whole on its page".
- **"The budget is unknown before layout" was wrong.** It is 1,500 characters on every page (review
  F2, confirmed in source and by the probe). The fallback is not built.
- **Decision 3, #38: the fault is paged.js's, with two shapes.** paged.js 0.1.43 sets aside every
  element with an inline style that names no `display`, so a heading's `break-after: avoid` skips a
  kableExtra-styled table and lands on the paragraph after it. chef takes that rule off the
  paragraph once paged.js has written it (`unskipped()`, in `afterParsed`). The first remedy gave
  the table tag a `display` instead; code-check round 1 found it moved the heading's rule onto the
  table and took two states out of `moved()`'s hands, so it was replaced. Where headings open the page and row 1 fits no page
  below them, the table now moves alone, leaving the headings, so its caption prints (four lines
  in `moved()`). The stub goes on our pagedown fork as planned. The plan said the fork's draft for
  #34 was unposted: it was posted upstream on 2026-11-19 and has no reply, so the new stub waits
  behind it.

## Phase 1: the instrument, and what it shows

One probe that prints a book through chef's handler and reads the layout back, for both faults.

- [x] `research/table-engine/probe_page_layout.js`, appended to the book's copy of pagedown's
      `hooks.js` (the plan said `chf_kable.js`, which a book with a plain kable table does not load): for every overflow paged.js finds, record the page, the node the
      overflow starts at (its table, its row number, whether it is the first body row on the page),
      and the height of each row on the page at that moment; after layout, each row's page and
      height. Written to `window.chefProbe` as it goes, so a layout that never finishes still
      reports.
- [x] `research/table-engine/probe_page_layout.R`: the tests' book (`tests/testthat/helper-render.R`
      pattern), served from a process of its own and read through chromote with a 120 s cap
      (`measure_one()` in `probe_browser_fit.R`), then a `chrome_print()` of the same book for the
      PDF's captions, ids and blank pages (`probe_caption_low.R`'s read-back). Writes
      `results_page_layout.csv`; a subset needs `out=`; `keep=` copies the PDFs.
- [x] Late-word cases (#66): `probe_late_word.R`'s four (row 5 at 7.9 and 3.9 lines under, with and
      without row 6's 50-letter word), and three controls that must gain no mark: the plain 120-row
      table, the headings-open-the-page fixture, the 13-column table under Bootstrap at 9 px.
      Recorded: the overflow the layout stops at, how often it repeats, row 5's height at each
      check, and whether `onOverflow` is reached.
- [x] Heading cases (#38): a `##` heading with no prose before the table (row 1 about 1,050
      characters), and the chapter heading straight before the table (row 1 about 690 px), each
      with: chef as shipped; chef's handler blanked; a plain `knitr::kable(format = "html")` table;
      that table with `tr { break-inside: avoid; }`; and chef as shipped with the headings'
      `break-after: avoid` turned off. Recorded: captions printed, ids printed twice, blank pages,
      and the break each page ended on.
- [x] Record what the runs show in `planning/active/findings.md`, and in `research/table-engine.md`
      revised in place: where the #66 layout stops, and whose fault #38 is and which rule repeats
      the content.

## Phase 2: #66, a row its page-mates crowd out keeps its page

(Approved as "a row paged.js cannot place is split where it stands", with one warning naming the
row; built as below, see "Changed after the gate". The tests fail their fixture on any warning.)

- [x] Tests first, in `tests/testthat/test-chf_kable.R`: #66's two fixtures (row 5 at 7.9 and 3.9
      lines under the threshold alone, row 6's stream name a 50-letter word) print within the
      timeout; every id is present; row 5's end marker prints; the knit is silent
      (`knit_silent()`); `chef_js()` holds one warning naming the table and row 5. Each test fails
      with "fixture did not reach the case" when R's estimate marks row 5 or the table is marked
      too wide.
- [x] `inst/chf_kable/chf_kable.js`: the remedy decision 1 names, as Phase 1's measurement allows,
      with its failure said in R as the handler's other failures are. The `moved()` step for #34
      keeps running first, as planned; the new step ran first through code-check rounds 1 and 2,
      and round 3 put it back behind `moved()`.
- [x] Restore the defect (the new step blanked) and watch both tests go red.
- [x] The three controls keep their marks as they are: the plain 120-row table and the
      headings-open-the-page fixture print with no warning from the browser (the render helper
      fails a test on one unless `js = TRUE`), and the 13-column Bootstrap table prints whole.
- [x] `inst/chf_kable/chf_kable.css`: only if the remedy needs a rule (a row split at the top of a
      continued page).

## Phase 3: #38, a table after a page-opening heading prints once

- [x] Test first: the two heading fixtures print "Table 1.1:" once, no id twice, and the table's
      pages in a row (the plan said "no page holding only the running head", which the verso before
      a chapter always is). In `test-chf_kable.R` if chef carries the remedy; if the fault
      is pagedown's and chef carries none, the probe's results file is the record and no failing
      test is committed.
- [x] The remedy decision 3 names for the measured outcome: chef's stylesheet or handler; or the
      `upstream-draft` stub on our pagedown fork (reprex with no chef, pagedown 0.24 and 0.25,
      paged.js 0.1.43, the lines, not blocking, a sentence that Claude Code helped), with chef's
      small `onOverflow` step if one settles it.
- [x] Restore the defect and watch the test go red (where a test was committed).

## Phase 4: say what changed

- [x] `R/chf_kable.R`: the limit bullet that cites #66 and the sentence on the three-line margin,
      and #38's limit if one remains; `devtools::document()`.
- [x] `vignettes/chef.Rmd`: the limits line on a row that prints taller beside its page-mates.
- [x] `CLAUDE.md`: the print paragraph gains what the handler now does at overflow.
- [x] `inst/chf_kable/chf_kable.js` and `chf_kable.css`: the header comments list the new step.
- [x] `research/table-engine.md`: "The margin's blind spot" and the last bullet of Limits revised
      in place, the heading-fault sentence under #34's limit revised, the header's issues and
      "Produced by" updated. No new section per issue (move 7, #71, consolidates the file after
      this).

## Owed at the end (reported, done after merge)

- [ ] Once the PR merges, mark #66 and #70 done by hand, and #38 if this PR settled it (closing
      keywords do nothing on `scaffold`).
- [ ] Move 6 is ticked in `planning/backlog.md` by `/gh-pr-merge` step 9c.
- [ ] If a stub was filed on the pagedown fork: its fix is a fork session's, and its report goes
      upstream only with the owner's word.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- #66's done-when: both fixtures print with row 5 whole on a page of its own and every id present,
  once (the plan said "marked"; see "Changed after the gate"); the plain 120-row
  table at chef's defaults gets no mark. Each new guard is checked by restoring its defect.
- #38: the heading fixtures print the caption once with no id twice and no blank page (in chef), or
  the stub's reprex shows the fault with no chef in the page (in pagedown).
- `Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5` on the committed
  tree, with nothing edited while it runs; `lintr::lint_package()` compared per file against
  `origin/scaffold`; R CMD check on the PR (it runs on PRs only).
- The probes print through Chrome, so they and the print tests run one at a time, never beside each
  other or a reviewer's run.
- A Plan review is spawned in the background beside Phase 1 once the baseline is committed; its
  findings are probed before they are folded in.
