# chef backlog: move order

**Verified:** 2026-11-21 against 14 open issues · **Produced by:** a read of every open issue body (`gh issue list --state open`) and its comments · `col_width_min` re-run on `scaffold` for #41 (both errors still reproduce) · `pkgdown::check_pkgdown()` still stops on a missing `url` (#43) · open issues and pull requests searched in the pagedown fork, fpr, staticimports and the quarto-cli fork

**Verified:** 2026-11-21 against 16 open issues · **Produced by:** a read of the three open issues the file did not name (#58, #60, #62) and their comments · `research_check.sh`: `research/table-engine.md` flagged at 11,042 words, filed as #64 · open issues and pull requests searched in fpr and staticimports for caption work (none on this subject)

**Verified:** 2026-11-24 against 9 open issues · **Produced by:** a read of the three open issues the file did not place (#64, #66, #68) and their comments, and #38's again · `research_check.sh`: `research/table-engine.md` flagged at 11,830 words · open issues and pull requests searched in the pagedown fork (one open draft, #34's)

**Verified:** 2026-12-02 against 10 open issues · **Produced by:** a read of the three issues the file did not place (#80, #81, #82, all filed by move 8) and #68's status list against `origin/main` · `research_check.sh`: `research/table-engine.md` flagged at 3,023 words, filed as #84, which batch 13 carries · the owner, at the go: go public soon, since a private repo spends Actions minutes

**Verified:** 2026-12-01 against 8 open issues · **Produced by:** a read of the two open issues the file did not place (#76, #78) and their bodies · `research_check.sh`: no file flagged · #76's premise is #75's measurements (`research/table-engine.md`, "lt as the engine")

**Verified:** 2026-12-15 against 14 open issues · **Produced by:** a read of the two open issues the file did not place (#89, and #68, left open in ticked batch 10) and their comments, and the four singles again · #68's asks checked against `origin/main`, GitHub and the conventions repo's `origin/main` (chef public, its registry row rendered public, on none of the private-name lists, move 4 open) · #89's premise read on `origin/main` (`rows_split()` unchanged) · lt on CRAN still 0.5, so #80 still waits · `research_check.sh`: `research/table-engine.md` flagged at 3,023 words, already #84, in move 10 · the sweep's own issue, #92

**Verified:** 2026-12-17 against 9 open issues · **Produced by:** a read of the two open issues the file did not place (#96, #99) and their comments, and the singles' activity since the last pass (none) · #96's premise read on `origin/main`: `CLAUDE.md` still sends the reader to a "Quarto with Typst" section of `research/table-engine.md`, which now only links `research/table-quarto-typst.md`, and #12's and #36's bodies cite the same section · #99's premise read on `origin/main`: `DESCRIPTION` has no `Config/DOI`, while `inst/CITATION` and the shared citation workflow already read it · lt on CRAN still 0.5, so #80 still waits · `research_check.sh`: no file flagged · open issues and pull requests searched in the conventions repo and the shared workflows repo for `Config/DOI`: the coordinator's allowlist work gives chef a release row with a DOI, decided by the owner on 2026-12-17 · the sweep's own issue, #98

**Verified:** 2026-12-19 against 6 open issues · **Produced by:** a read of the open issue the file did not place (#103) and its comments, and the singles' activity since the last pass (none but move 12's edits to two bodies) · #103's premise read on `origin/main`: `probe_caption_low.R` sets `again` from any "again" in the pages' text, and its own prose holds "against"; `again` is TRUE in all 49 rows of `results_caption_low.csv` · #78's premise read on `origin/main`: `check_outputs.R` still rewrites `checks.csv` and `checks_quarto.csv` whole from the files on disk, and six committed kableExtra PDFs still have no row · lt 1.0 published on CRAN on 2026-12-19, so #80 waits no longer, and it leaves the singles with #78 · `research_check.sh`: no file flagged · open issues and pull requests searched in the fpr and staticimports repos and across the organisation for lt: both repos' open forwarder issues say chef installs lt from GitHub, a sentence the lt move makes stale · Posit Package Manager, which the shared check workflow installs from beside CRAN, served lt 0.5 on 2026-12-19 and lists lt 1.0 on 2026-12-20 · the sweep's own issue, #105

**Verified:** 2026-12-23 against 4 open issues · **Produced by:** a read of the open issue the file did not place (#111) and its comments, and the singles' activity since the last pass (none) · #111's premise read on `origin/main` with lt 1.0: what `knit_print()` returns for a `chf_lt()` table carries lt's stylesheet inline, holding five unencoded `data:image/svg+xml,<svg` icon URLs, so a change to that output reaches them · lt's GitHub head unchanged since its 1.0 release, and no lt issue or pull request, open or closed, on its icons in a self-contained page · `research_check.sh`: no file flagged · open issues and pull requests searched in the fpr and staticimports repos and across the organisation for `chf_lt`: the staticimports forwarder issue sends `my_dt_table()` to `chf_lt()`, so reports rendered self-contained meet the grey icons through it too; nothing in flight edits `R/chf_lt.R` · the sweep's own issue, #112

**Verified:** 2026-12-25 against 5 open issues · **Produced by:** a read of the two open issues the file did not place (#115, #116) and their comments (none), and the singles' activity since the last pass (none) · #116's premise read on `origin/main` with pkgdown 2.2.0: pkgdown's Bootstrap 5 stylesheet still sets `main table { display: block; overflow: auto; }`, and nothing in `inst/chf_lt/chf_lt.css` or chef's `lt_css()` rules sets a table's `display` or `overflow`; chef's script adds `chf-frozen`, which chef's stylesheet selects on, to every `chf_lt()` table in a knit, frozen columns or none · #115's premise read on `origin/main`: `chf_lt()` documents piping `lt::lt_html()` onto the table, and chef touches neither the filter nor the CSV · lt 1.0 still the CRAN release; lt's development version (1.0.3, its NEWS headed 1.1) merged an lt pull request on 2026-12-24 that writes raw-HTML cells to CSV and RTF exports as text, after an lt issue reported the tags in exports; it changes lt's export script, which the download button calls, and not its filters, and its NEWS names the exports, not the filters · the research check: no file flagged · open issues and pull requests searched in lt, and across the organisation for `chf_lt`: the staticimports forwarder issue sends `my_dt_table()` to `chf_lt()`, so reports meet both issues through it too; a knowledge-base article that met both (its issue closed on 2026-12-24) prints its issue numbers as plain text until #115 is settled; nothing in flight edits `R/chf_lt.R` or `inst/chf_lt/` · the sweep's own issue, #118

**Verified:** 2026-12-29 against 7 open issues · **Produced by:** a read of the open issue the file did not place (#122, split from move 16) and its comments (none), and the singles' activity since the last pass (none) · #122's premise read on CRAN and in lt's development version on 2026-12-29: CRAN has lt 1.0, published on 2026-12-19, and lt's development version (1.0.3, its NEWS headed 1.1) holds the change that takes the tags out of raw-HTML cells in the CSV (its export script leaves character references such as `&amp;` as written), so #122 waits on a release · the text #122 edits (the limit in `chf_lt()`'s help page and the table in `research/table-functions.md`) read on `origin/main`, where move 16 wrote it · what lt changed since 1.0: its export script, two lines of `lt.js`, and its documentation and tests, and neither its filters nor its icons, which are still unencoded · move 16 merged on 2026-12-29, between this pass's report and its writing, and closed three of the 7 · the research check: no file flagged at the report; `research/table-functions.md` flagged at 3,458 words once move 16 had merged, with no issue filed for it yet, so the next pass proposes one · open issues and pull requests searched in lt, and across the organisation for `chf_lt` and `lt_html`: nothing in flight edits the files #122 names · the sweep's own issue, #124

How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue, naming the move it was split from, and places it nowhere in this file. The split may be recorded by number only in a `**Verified:**` paragraph, the move's state cell, its batch's carry line or an `## Order` table's `gate` cell, which `backlog_moves.sh unplaced` reads as provenance: the next `/backlog-sweep` reads the issue as unplaced, and folds it into a move other than the one it was split from.
`/gh-pr-merge` step 9c ticks the move on merge, and opens a move `**waiting** on PR #N` (this
repo's PR, and no other condition) when that PR merges; `/compact-prep` names the next, skipping a
move whose `waits on` names a move not yet ticked. A plan that defers one of its batches sets that
section's first line to `- [ ] Not yet in a move`: the tick leaves it open and says so, and `next`
names it once the move is done, for the next pass to place. A `NONE` from
`backlog_moves.sh next` that names batch sections means those batches have no move yet, and a
plain `NONE` is not the end either while an open issue is named nowhere here (`/compact-prep`
counts them): run `/backlog-sweep` again, the backlog is not finished.

## Moves

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| - [x] 1 | #53 | 1: published docs (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/61 | B | — | opus |
| - [x] 2 | #54 | 2: column widths (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/59 | A | — | opus |
| - [x] 3 | #55 | 3: fit from the browser's layout (4 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/67 | A | 2, 5 | fable then opus |
| - [x] 4 | #56 | 4: forwarders once public (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/97 | C | 8 | sonnet |
| - [x] 5 | #63 | 5, 6: captions on any page, test data licence line (3 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/65 | A | 2 | sonnet |
| - [x] 6 | #70 | 7: how paged.js lays a table out across a page (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/72 | A | — | fable then opus |
| - [x] 7 | #71 | 8: consolidate the table-engine research (1 issue) | done: https://github.com/NewGraphEnvironment/chef/pull/73 | A | 6 | sonnet |
| - [x] 8 | #79 | 9: chf_dt() on lt (1 issue) | done: https://github.com/NewGraphEnvironment/chef/pull/83 | A | — | opus |
| - [x] 9 | #85 | 10: go public (1 issue) | done: https://github.com/NewGraphEnvironment/chef/pull/87 | A | — | sonnet |
| - [x] 10 | #86 | 11, 12, 13: after lt: caption tip, pkgdown as_is, table-engine research (3 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/93 | A | 9 | sonnet |
| - [x] 11 | #94 | 14: a row-split check that sees any moved line (1 issue) | done: https://github.com/NewGraphEnvironment/chef/pull/102 | B | — | opus |
| - [x] 12 | #100 | 15, 16: Typst pointers, Config/DOI (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/104 | C | — | sonnet |
| - [x] 13 | #106 | 17: lt from CRAN (1 issue) | done: https://github.com/NewGraphEnvironment/chef/pull/109 | A | — | sonnet |
| - [x] 14 | #107 | 18: the research harness's result files (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/110 | B | — | sonnet |
| - [x] 15 | #113 | 19: chf_lt() icons in a self-contained page (1 issue) | done: https://github.com/NewGraphEnvironment/chef/pull/117 | A | — | sonnet |
| - [x] 16 | #120 | 20, 21: chf_lt() filters on a pkgdown page and over HTML cells (2 issues) | done: https://github.com/NewGraphEnvironment/chef/pull/123 | A | — | opus |
| - [ ] 17 | #122 | 22: chf_lt() requires the lt release that takes the tags out of HTML cells in the CSV (1 issue) | **waiting** on a CRAN release of lt after 1.0 whose NEWS says CSV exports turn raw-HTML cells into text | A | — | sonnet |

No tracks.

## Order

| # | tracking | batch | issues | gate | headless | why here |
|---|---|---|---:|---|---|---|
| 1 | #53 | Published docs: #43, #44 | 2 | the site serves publicly while the repo is private; build the PDF figures after PR #52 | — | the article is reviewed on the site; one `_pkgdown.yml` and `DESCRIPTION` edit and one deploy chain |
| 2 | #54 | Column widths: #41, #50 | 2 | how a wrapped table's columns get a floor; skip or stop for `col_width_min` on edge tables | — | one floor-under-each-column remedy and one wrapped-table print test |
| 3 | #55 | Fit from the browser's layout: #48, #40, #45, #51 | 4 | #48's two decisions; close #45 as superseded once PR #52 merges; whether the handler settles #51 | — | one paged.js measurement is the remedy all four name |
| 4 | #56 | Forwarders once public: #15, #17 | 2 | the shared warning text and `Remotes:` pin; fpr's open forwarder and `getOption()` work | — | one event releases both, one forwarder pattern |
| 5 | #63 | Captions on any page: #60, #62 | 2 | a stylesheet rule or an inline style for `chf_caption()`'s width; whether chef places DT's own caption outside bookdown | — | two caption rules in the stylesheet every knit loads, one Bootstrap 5 render test, and the article's interim rule out |
| 6 | #63 | Test data licence line: #58 | 1 | none: decided 2026-11-21, keep the table with no NOTICE | — | one sentence, carried by move 5's PR |
| 7 | #70 | How paged.js lays a table out across a page: #66, #38 | 2 | #66: which bound a row is measured against; #38: chef's or pagedown's (a plain `knitr::kable()` table decides) | — | one print probe through chef's handler that reads each row's page back, and one set of print tests |
| 8 | #71 | Consolidate the table-engine research: #64 | 1 | split into topic files or one file rewritten; the paths that cite it | — | revised once, after move 6 changes what it says about the handler |
| 9 | #79 | chf_dt() on lt: #76 | 1 | keep the name `chf_dt()` or rename with a forwarder; what `...` (passed to `DT::datatable()` today) becomes; how chef's frozen-column script and stylesheet reach a Shiny app | — | DT is maintenance-only; before forwarders and outside users depend on `...` reaching DT |
| 10 | #85 | Go public: #68 | 1 | none left: decided 2026-11-23; the visibility flip and deleting old revisions stay the owner's | — | the last housekeeping before the flip, which ends the Actions minutes a private repo spends and releases move 4 |
| 11 | #86 | chf_caption()'s tip after lt: #81 | 1 | a tip true for lt, or `tip_flag = FALSE` by default | — | one argument default, read through the staticimports forwarder too |
| 12 | #86 | pkgdown as_is: #82 | 1 | keep the site's captions unnumbered if `as_is: true` drops lt's table | — | one `_pkgdown.yml` change, checked on the built page |
| 13 | #86 | Consolidate the table-engine research again: #84 | 1 | — | likely | the lt sections grew it past the line again after move 7 |
| 14 | #94 | A row-split check that sees any moved line: #89 | 1 | whether `rows_split_blind()` stays as the example table's pick filter (dropping it re-picks and changes the bundled `inst/testdata/fiss_sample_sites.csv`); what the band above a page's first id holds on the print tests' PDFs | — | one helper every print test, the paged figures and the example table's build read |
| 15 | #100 | Typst pointers: #96 | 1 | none left: decided 2026-12-18, `CLAUDE.md`'s "Names are proposed in that file" is fixed too, pointing at `research/table-functions.md` | — | one `CLAUDE.md` sentence, in move 12's PR, and two issue bodies edited on GitHub point at a section that moved |
| 16 | #100 | Config/DOI: #99 | 1 | — | likely | one `DESCRIPTION` field that `inst/CITATION`, the citation workflow and the release gate already read |
| 17 | #106 | lt from CRAN: #80 | 1 | — | likely | lt 1.0 is on CRAN, and lt's GitHub head, which chef's checks install, has moved on to the next version |
| 18 | #107 | The research harness's result files: #78, #103 | 2 | #78: whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv` | — | two one-script fixes in the research harness, read by no package code: one plan, PR and review for both |
| 19 | #113 | chf_lt() icons in a self-contained page: #111 | 1 | chef rewrites lt's icon URLs in its own output now (dropped once lt ships them encoded), or changes nothing and self-contained pages keep grey squares until an lt release; posting a report to lt is the owner's word | — | one change to the string `knit_print.chf_lt()` returns, proved by one self-contained render |
| 20 | #120 | A filter box on a pkgdown page: #116 | 1 | — | likely | one stylesheet rule for the table pkgdown turns into a scrolling block, checked in a browser with the frozen columns, beside batch 21 in the same test file |
| 21 | #120 | HTML cells in the filter and the CSV: #115 | 1 | chef leaves the filters to lt (a documented limit and an upstream draft; readers see tags in the checklist until lt changes, and the CSV reads as text from lt's next release), or chef's own script makes the checklist and expression filter read the text now (an lt update can break it; the CSV still waits on lt); either can be changed later; posting a report to lt is the owner's word | — | the same filter popover and test file as batch 20, and one browser check of a `chf_lt()` page for both |
| 22 | #122 | The CSV of an HTML column: #122 | 1 | — | likely | waits on an lt release on CRAN; its own issue is its umbrella, being one issue |

### 1. Published docs

- [x] Carried by move 1, #53 (merged in https://github.com/NewGraphEnvironment/chef/pull/61)

**Touches:** `_pkgdown.yml`, `DESCRIPTION`, `.github/workflows/`, `README.md`, `data-raw/`, `man/figures/`, `dev/dev.R`, `CLAUDE.md`, and two new files, the Get started article under vignettes and an R Markdown source for the README

#43 builds and deploys the pkgdown site from `scaffold`; #44 writes the Get started article and the README, reviewed on that site. Gate: the site is public and unlisted from its first deploy while the repo is private, with `CLAUDE.md` kept out of the build; #44's paged-PDF figures show #46's type scale, so they are built after PR #52 merges.

### 2. Column widths

- [x] Carried by move 2, #54 (merged in https://github.com/NewGraphEnvironment/chef/pull/59)

**Touches:** `R/chf_kable.R`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`

#41 (`col_width_min` fails inside `kableExtra::column_spec()` on a table with no rows or a multi-piece caption) and #50 (a wrapped table's columns collapse to one letter on a page of a few long rows) share one remedy, a floor under each column, and one print test. Waits on PR #52, which edits the same two files.

### 3. Fit from the browser's layout

- [x] Carried by move 3, #55 (merged in https://github.com/NewGraphEnvironment/chef/pull/67)

**Touches:** `inst/chf_kable/chf_kable.js`, `R/chf_kable.R`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`, `research/table-engine.md`

#48's `beforeParsed` handler measures each table in the browser; that measurement reads the line height the document sets (#45), Bootstrap's padding (#51) and a first row the estimate misses (#40). Gate: what stays in R and the margin (#48); #45 closes as superseded by #46 and #48 once PR #52 merges, unless the R warnings stay and must follow a report rule on the cells; whether the handler alone settles #51. The pagedown fork's draft report about a first row that misses its page belongs to #34 but concerns the same handler.

### 4. Forwarders once public

- [x] Carried by move 4, #56 (merged in https://github.com/NewGraphEnvironment/chef/pull/97)

**Touches:** nothing in this repo's paths; forwarders and issues in the fpr and staticimports repos

#15 (`fpr_kable()` forwards to `chf_kable()`) and #17 (`my_dt_table()` and `my_tab_caption()` forward to `chf_dt()` and `chf_caption()`) wait on chef going public and share one forwarder pattern. fpr has open issues on deprecating forwarders for helpers moved to another package and on `getOption()` defaults; read both before filing.

### 5. Captions on any page

- [x] Carried by move 5, #63 (merged in https://github.com/NewGraphEnvironment/chef/pull/65)

**Touches:** `inst/chf_kable/chf_kable.css`, `R/chf_caption.R`, `tests/testthat/test-chf_caption.R`, `tests/testthat/test-chf_kable.R`, `vignettes/chef.Rmd`

#60 (under Bootstrap 5 a `chf_kable()` caption prints below its table, out of sight in the scroll box; `chf_dt()`'s own DT caption sits under its rows) and #62 (`chf_caption()`'s empty one-cell table is a word wide, so its caption wraps one word to a line on a page that sets no table width) are both caption rules in the stylesheet that joins every knit, checked by one render test on a Bootstrap 5 page. The Get started article's interim `caption-side: top` rule comes out once both land. Waits on move 2, which edits the same stylesheet and test file; move 3 waits on this move for the same reason. Gate: a stylesheet rule or an inline style for the width; whether chef places DT's own caption.

### 6. Test data licence line

- [x] Carried by move 5, #63 (merged in https://github.com/NewGraphEnvironment/chef/pull/65)

**Touches:** `inst/testdata/README.md`

#58: drop the sentence that puts the bundled PSCIS table under the Open Government Licence, since the catalogue lists the layer as Access Only; the owner decided on 2026-11-21 to keep the table with no NOTICE. Carried by move 5's PR, being one sentence.

### 7. How paged.js lays a table out across a page

- [x] Carried by move 6, #70 (merged in https://github.com/NewGraphEnvironment/chef/pull/72)

**Touches:** `inst/chf_kable/chf_kable.js`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`, `research/table-engine/`, `research/table-engine.md`

#66 (a row a few lines short of a page prints taller beside a later row's long word than alone, and hangs the print; move 3's 3-line margin cannot cover it) and #38 (a table straight after a heading that opens a page prints its caption and first rows twice, after a blank page) are both faults in how paged.js places a `chf_kable()` table on a page, seen only in a print. Both need one probe that prints a book through chef's handler and reads each row's page and height back, as `probe_browser_fit.R` and `probe_caption_low.R` each half do, and print tests through the render helper. Gate: for #66, the bound a row is measured against (the rows that can share its page, or each column's widest unbroken run among the following rows; measuring inside the whole table was declined at move 3 for marking rows that print whole); for #38, whether a plain `knitr::kable()` table shows it, which makes it pagedown's, fixed on our fork with an upstream draft, as #34's was.

### 8. Consolidate the table-engine research

- [x] Carried by move 7, #71 (merged in https://github.com/NewGraphEnvironment/chef/pull/73)

**Touches:** `research/table-engine.md`, `research/README.md`

#64: `research/table-engine.md` has grown run by run to 11,830 words and the research check flags it. Rewrite it into the current statement of each finding, keeping the evidence pointers and dropping the run narration the archives hold. Waits on move 6, which edits the same file. Gate: split into topic files, each revised in place, or one file rewritten; a split changes the paths `CLAUDE.md`, `?chf_kable`, the tests and the archives cite.

### 9. chf_dt() on lt

- [x] Carried by move 8, #79 (merged in https://github.com/NewGraphEnvironment/chef/pull/83)

**Touches:** `R/chf_dt.R`, `tests/testthat/test-chf_dt.R`, `DESCRIPTION`, `vignettes/chef.Rmd`, `research/table-functions.md`, a new `inst/chf_dt/chf_dt.js`

#76: move `chf_dt()` from DT to lt (`auto_format = FALSE`, xfun >= 0.63, the caption written beside the table, frozen columns by sticky CSS and offsets set from measured widths). First measure the three gaps #75 left: a filter on a text column, the CSV download in Shiny, and column alignment. Gate: the name, what `...` becomes, and how the frozen-column assets reach Shiny.

### 10. Go public

- [x] Carried by move 9, #85 (merged in https://github.com/NewGraphEnvironment/chef/pull/87)

**Touches:** `CLAUDE.md`, `.claude/visibility`

#68's status list, as it stands on `origin/main` after v0.2.0: delete `scaffold` (nothing is based on it); scan the commit messages on `main` for private references and list the hits for the owner, rewriting none; `/claude-md-init --public-clean` on `main`, with the project section reworded for after the release (Status, pkgdown, Branches); then the owner flips the visibility and deletes the old revisions listed privately, re-renders the ecosystem registry, and move 4 opens.

### 11. chf_caption()'s tip after lt

- [x] Carried by move 10, #86 (merged in https://github.com/NewGraphEnvironment/chef/pull/93)

**Touches:** `R/chf_caption.R`, `man/chf_caption.Rd`, `tests/testthat/test-chf_caption.R`

#81: the default `tip_text` tells the reader to click a sort arrow before scrolling, a DT workaround lt does not need. Gate: a tip that is true for lt, or `tip_flag = FALSE` by default.

### 12. pkgdown as_is

- [x] Carried by move 10, #86 (merged in https://github.com/NewGraphEnvironment/chef/pull/93)

**Touches:** `_pkgdown.yml`, `vignettes/chef.Rmd`, `CLAUDE.md`

#82: try `as_is: true` now that `chf_lt()` is not an htmlwidget, checked on the built page (table draws, filters, frozen columns, numbered captions).

### 13. Consolidate the table-engine research again

- [x] Carried by move 10, #86 (merged in https://github.com/NewGraphEnvironment/chef/pull/93)

**Touches:** `research/table-engine.md`, `research/README.md`

#84: `research/table-engine.md` is at 3,023 words, past `research_check.sh`'s line again after move 7's consolidation, the lt sections added by #75 and #79 the growth.

### 14. A row-split check that sees any moved line

- [x] Carried by move 11, #94 (merged in https://github.com/NewGraphEnvironment/chef/pull/102)

**Touches:** `tests/testthat/helper-render.R`, `tests/testthat/test-chf_kable.R`, `data-raw/testdata_fiss.R`, `data-raw/vignette_paged.R`, `research/table-engine/probe_caption_low.R`; only if the example table's pick changes, `inst/testdata/fiss_sample_sites.csv`, `inst/testdata/README.md`, `vignettes/figures/paged-1.png`, `vignettes/figures/paged-2.png`, `vignettes/figures/paged-provenance.dcf` and `man/figures/README-paged.png`

#89: `rows_split()` sees a split only through words of the earlier row that the next row and the header lack, printed in the part of the row that moved, so a split that moves only words the next row shares (the example table's "WATER: conductivity <10ms" endings) or only header words is not counted, and the print tests and the paged figures' build would pass it. The issue's direction: count a split whenever any token prints above a table page's first id, below the top margin, that is not a header token. First measure, on the print tests' PDFs, that only the repeated header prints in that band, and on a page with no id that the region still ends at the prose after the table; the measurement goes in the move's own findings, not `research/table-engine.md`, which move 10 edits. `research/table-engine/check_outputs.R` keeps its copy of the old rule (#78's file). Gate: whether `rows_split_blind()` stays as the pick filter in `data-raw/testdata_fiss.R`; dropping it re-picks the example table from a live catalogue read, which changes the bundled table, its README's retrieval date and the paged figures. `probe_caption_low.R` calls `rows_split()` with its defaults, so it is edited only if the signature changes.

### 15. Typst pointers

- [x] Carried by move 12, #100 (merged in https://github.com/NewGraphEnvironment/chef/pull/104)

**Touches:** `CLAUDE.md`; the bodies of #12 and #36, edited on GitHub

#96: the Quarto with Typst findings moved to `research/table-quarto-typst.md` when move 7 split the table-engine research, and three pointers still name a "Quarto with Typst" section of `research/table-engine.md`: `CLAUDE.md`'s engine paragraph, #12's body and #36's body. Each is pointed at the part of `research/table-quarto-typst.md` that holds what it cites: `CLAUDE.md` at "What chef would supply to print through Typst", #12 (the book's empty list of tables) at "The book", and #36 (the verdict that Typst becomes the second print renderer) at the file, whose opening states it. The `CLAUDE.md` sentence changes in the PR; the two bodies are edited on GitHub before it merges, and the build checks both. The same paragraph's "Names are proposed in that file" no longer resolves either: decided 2026-12-18, it is reworded in the same PR to point at `research/table-functions.md`. No gate left.

### 16. Config/DOI

- [x] Carried by move 12, #100 (merged in https://github.com/NewGraphEnvironment/chef/pull/104)

**Touches:** `DESCRIPTION`, `NEWS.md` (a bullet under the development heading); `CITATION.cff` is rewritten by the citation workflow on the merge, not by the build

#99: add `Config/DOI` with chef's Zenodo concept DOI (the one that resolves to the latest version), read from chef's Zenodo record, as the sibling packages carry theirs, just before `Config/testthat/edition` (away from the `Version` and `Date` lines a release rewrites). `inst/CITATION` already reads the field and the citation workflow already writes `doi` from it, so nothing else changes in this repo. No gate: the owner decided on 2026-12-17 that chef's coordinator release row carries the DOI, so a release cut after this field lands passes the release gate once that row is in.

### 17. lt from CRAN

- [x] Carried by move 13, #106 (merged in https://github.com/NewGraphEnvironment/chef/pull/109)

**Touches:** `DESCRIPTION`, `NEWS.md`, `research/table-functions.md`; the bodies of the fpr and staticimports forwarder issues, edited on GitHub

lt 1.0, on CRAN since 2026-12-19, carries what `chf_lt()` uses (`filter = "auto"`, the `@scope` rules of `lt_css()`, a pager size of `Inf`, `download = list(formats = "csv")`). `DESCRIPTION` drops `Remotes: yihui/lt` and raises the floor to `lt (>= 1.0)`; `xfun (>= 0.63)` stays, since lt 1.0 itself requires 0.64. `NEWS.md`, which opens with the 0.4.2 release, gains a development heading and a bullet saying lt now installs from CRAN. `research/table-functions.md`'s Imports line, which says lt comes from `Remotes: yihui/lt` until lt 0.6 is on CRAN, is brought up to date. The fpr and staticimports forwarder issues each say chef installs lt from GitHub; both bodies are edited on GitHub before the PR merges, worded true on both sides of the merge, and the build checks both. Posit Package Manager, which the shared check workflow installs from beside CRAN, lists lt 1.0 as of 2026-12-20, so nothing waits before the push. Done when the PR's `R CMD check` passes with lt from CRAN and `pak::pkg_deps()` on the branch resolves lt 1.0 from CRAN, so the README's install line still works. `CITATION.cff` is rewritten by the citation workflow on the merge, not by the build. No gate. Members: #80.

### 18. The research harness's result files

- [x] Carried by move 14, #107 (merged in https://github.com/NewGraphEnvironment/chef/pull/110)

**Touches:** `research/table-engine/check_outputs.R`, `research/table-engine/probe_caption_low.R`; `research/table-engine/checks.csv` and `research/table-engine/checks_quarto.csv` only if a run is committed

`check_outputs.R` rewrites `checks.csv` and `checks_quarto.csv` from the files on disk, so a run on a machine without the gitignored web pages drops their rows. It merges by the `file` column instead (unique in both files), keeping every row whose input it did not read this run, as `run_engines.R`'s `write_row()` keeps the rows it did not write, and keeping the file's row order. Proved by a run in a fresh worktree, which has no web pages: the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv` stay, and any re-read row whose values change is reported, not committed silently. `probe_typst_columns.R` loads `check_outputs.R`'s functions by cutting its source at the first line starting `pdfs <- sort`, so that line stays the start of the file loop. `probe_caption_low.R`'s `again` column also matches "against" in the probe's own prose; it matches the closing sentence instead, as `rows_split()` in the test helper finds "After the table:", proved by one subset run to a temporary file, `none before=3 cases=row1_tall_unmarked,row1`: `again` reads FALSE for `row1_tall_unmarked`, where the closing sentence does not print (TRUE before the fix), and TRUE for `row1`, where it does. That run prints through Chrome, so nothing else on the machine prints through it meanwhile (the full probe is not re-run, since no page in the research reads `again`, in this file's results or the two sibling results files that carry it). Gate: whether the six kableExtra PDFs from #10, committed but never checked, get rows in `checks.csv`; under a merge by key a run adds them unless the code leaves them out on purpose, and six rows added can be removed later. Members: #78, #103.

### 19. chf_lt() icons in a self-contained page

- [x] Carried by move 15, #113 (merged in https://github.com/NewGraphEnvironment/chef/pull/117)

**Touches:** `R/chf_lt.R`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`

#111: lt writes its control icons into the table's inline stylesheet as unencoded SVG data URLs (`mask:url("data:image/svg+xml,<svg ...>")`). In a page rendered with `self_contained: true`, pandoc's embedding step reads the `<svg>` tags as HTML and rewrites their quotes, so the URL no longer parses and each icon draws as a grey square; `bookdown::html_document2` does the same, and so does lt without chef. The issue's direction: percent-encode those URLs (`<`, `>`, `#`, `%`, and the quotes as `'`) in what `knit_print.chf_lt()` returns, keeping the output's class, which `regmatches<-` would drop. The batch adds: keep its `knit_meta` too, which `regmatches<-` also drops, and record the rewrite in `research/table-functions.md` beside what it says of `chf_lt()`'s `knit_print()`. lt writes the stylesheet holding its icons only with the first interactive lt table a knit prints, which a `chf_lt()` table is and a bare `lt::lt()` table is not, so the rewrite covers a page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` one. Proof: the issue's reprex rendered self-contained and not, each icon the page draws loading in a browser (its computed URL loaded as an image, since a computed `url(...)` reads the same whether its SVG loads or not), and a test from a fresh knit that the returned output holds lt's five icon URLs, none of them unencoded. `NEWS.md` opens with the 0.4.3 release, so the bullet goes under a new development heading. Gate: chef rewrites the icon URLs in its own output now, dropped once lt ships them encoded, or changes nothing, leaving grey squares in self-contained pages until an lt release fixes it; the finding is kept as an `upstream-draft` issue in soul either way, as there is no fork of lt, and posting it to lt is the owner's word. Members: #111.

### 20. A filter box on a pkgdown page

- [x] Carried by move 16, #120 (merged in https://github.com/NewGraphEnvironment/chef/pull/123)

**Touches:** `inst/chf_lt/chf_lt.css`, `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `tests/testthat/helper-render.R`, `research/table-functions.md`, `NEWS.md`

#116: pkgdown's Bootstrap 5 stylesheet makes every table in an article a scrolling block (`main table { display: block; overflow: auto; }`), and lt opens a column's filter inside the table's header, so the filter's box is clipped to the table's height: 293 px of box in 129 px of table once a filter leaves a row or none, and cut off sideways near the right edge of a narrow screen. The issue's direction: in chef's stylesheet, keep the table from being the scrolling block (`display: table; overflow: visible` on `.lt-wrap.chf-frozen > table`) and let the wrapper scroll sideways, or give the table a minimum height while a filter is open; then check the frozen columns. In a knit, chef's script adds `chf-frozen` to every `chf_lt()` table, frozen columns or none, so that selector reaches a table with no frozen columns too; it misses a page without chef's script. The batch adds: the frozen columns stick to whichever box scrolls, so moving the scroll from the table to the wrapper is checked with frozen columns and without; `R/chf_lt.R` and `man/chf_lt.Rd` change only if a rule moves into `lt_css()` or the documentation gains a limit; the Bootstrap 5 page the tests render (`tests/testthat/helper-render.R`) does not carry pkgdown's `main table` rule, so the helper or the test adds it. `NEWS.md` opens with the 0.4.4 release, so the bullet goes under a new development heading. Done when a browser test on a page carrying pkgdown's rule shows the whole filter box of a column after another filter leaves no row, at a wide and a narrow width, with and without frozen columns, and the frozen columns stay put when the box scrolls sideways; and chef's own Get started article, whose one live `chf_lt()` table freezes the default three columns, shows the same for frozen columns in a local `pkgdown::build_article()` run after installing the branch, since pkgdown renders an article against the installed package and the PR's pkgdown job publishes no page to open (the case with none is the browser test's alone). No gate: which of the two remedies is mechanism, decided by the move's plan. Members: #116.

### 21. HTML cells in the filter and the CSV

- [x] Carried by move 16, #120 (merged in https://github.com/NewGraphEnvironment/chef/pull/123)

**Touches:** `R/chf_lt.R`, `man/chf_lt.Rd`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`, `DESCRIPTION`; `inst/chf_lt/chf_lt.js` only if chef reads the cells' text itself

#115: a column shown with `lt::lt_html()`, which `chf_lt()` documents, reads well, but its filter's checklist lists each cell's HTML source (`<a href='https://example.com'>b</a>`, not `b`), an expression filter matches a word that appears only in a tag, and the downloaded CSV carries the tags. All three are lt's own behaviour. lt's development version (1.0.3, its NEWS headed 1.1, not on CRAN) already writes raw-HTML cells to its CSV and RTF exports as text, through an lt pull request merged on 2026-12-24 after an lt issue reported the tags in exports; that change is to lt's export script, which the download button calls, and not to its filters, so the move's plan re-tests the checklist and the expression filter against lt's development version before deciding. `DESCRIPTION` changes only to raise the floor to the first lt release on CRAN that carries the export fix, once it is there. Gate: (a) chef leaves the filters to lt: `chf_lt()`'s documentation lists the filters' reading of the source as a limit, and the finding is kept as an `upstream-draft` issue in the conventions repo, as there is no fork of lt. Readers then still see the tags in the checklist, and a word in a tag still matches, until lt changes, so a report still gives up a column's links or code font where readers filter it; the CSV reads as text from lt's next release. Or (b) chef's own script makes the checklist and the expression filter read the cells' text now: readers see the words at once, but the script reaches into how lt builds its filters, which an lt update can break, and the CSV still waits on lt's next release. Either can be changed later: (a) can become (b) at no cost, and (b) is removed once lt does it. Posting a report to lt is the owner's word either way. Done when the issue's reprex, read in a browser against the lt the PR requires, shows what the checklist, an expression filter and the CSV hold for the HTML column, and the result matches the choice: under (a) the documentation names each part lt still reads from the source, and an `upstream-draft` issue in the conventions repo holds the reprex; under (b) the checklist and an expression filter read `a` and `b`, not the tags. Members: #115.

### 22. The CSV of an HTML column

- [ ] Carried by move 17, #122

**Touches:** `DESCRIPTION`, `R/chf_lt.R`, `man/chf_lt.Rd`, `research/table-functions.md`, `NEWS.md`

#122: with lt 1.0, the floor in `DESCRIPTION`, the CSV downloaded from a `chf_lt()` table gives a column shown with `lt::lt_html()` as its HTML source. lt's development version takes the tags out and leaves character references as written, so a cell whose source is `Smith &amp; Sons` still reads `Smith &amp; Sons` in the CSV. Once a release with that change is on CRAN, the batch raises the floor to it, cuts the CSV sentence of the limit in `chf_lt()`'s help page (the bullet on a column shown as HTML) down to what the CSV still carries with that release, or out if nothing, and adds a `NEWS.md` bullet. In `research/table-functions.md` it brings up to date the entry "A column shown as HTML" (the versions and dates read, its table, and the sentence on which release chef will require), the Imports line, which says lt 1.0 or later, and the dates in the `**Verified:**` line. The wait is checked by hand: the version `https://crandb.r-pkg.org/lt` gives is above 1.0, and that release's NEWS says its CSV export turns raw-HTML cells into text (its wording may change before the release; the browser read below decides). Move 16 wrote the bullet and the table it edits. Done when `DESCRIPTION` requires that release, #115's reprex with a cell holding `&amp;` added, read in a browser against that release, gives a CSV holding `a` and `b` and no tag, `chf_lt()`'s help page and `NEWS.md` say what that read shows, the result is noted in `research/table-functions.md`, and `R CMD check` passes with lt from CRAN. The filters are not part of it: #115 was answered at move 16's plan gate, and chef leaves them to lt. No gate. Members: #122.

## Singles

- #12: the List of Tables lists no `chf_kable()` table. A feature of its own (chef writes the list, or a Lua filter); no other issue shares its cost.
- #36: send three upstream reports drafted in our quarto-cli and orange-book forks. Each post needs the owner's word, and each waits on a re-run of its reprex on the latest Quarto pre-release.

## Closed and transferred

- #115: closed 2026-12-29, done: move 16's pull request (PR #123) merged.
- #116: closed 2026-12-29, done: move 16's pull request (PR #123) merged.
- #120: closed 2026-12-29, done: move 16's pull request (PR #123) merged.
- #46: closed, merged in PR #52.
- #45: closed 2026-11-21, superseded by #46 (merged in PR #52: chef sets the table's line height, so a report's body line height no longer reaches it) and #48 (the browser measures the line height the document sets). Move 3 carries the rest of its batch.
- #68: closes on the owner's word of 2026-12-17 when this pass's pull request merges, done: every ask on its two lists holds (released, README, registry row rendered public, written public-safe, issues, PRs and commit messages scanned, pkgdown from `gh-pages`, `scaffold` deleted, chef public and on none of the private-name lists, move 4 open); deleting the old revisions is the owner's.
