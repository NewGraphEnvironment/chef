# Task: Bundle FISS stream sample sites as the example table, replacing the PSCIS crossings (#88)

chef's bundled example table becomes 120 FISS stream inventory sample sites that carry a site comment. The build keeps a few comments of 600 characters or more, so the table stays long, wide and carries long text. Source: Stream Inventory Sample Sites, BC Data Catalogue.

## Context

chef ships `inst/testdata/pscis_assessments.csv` (120 PSCIS crossings), which the examples,
README, Get started article and tests all read. The BC Data Catalogue lists PSCIS as Access
Only. Stream Inventory Sample Sites (FISS, permanent id `e616864b-8991-42d1-a2f9-4d4402c32be8`)
is under the Open Government Licence – British Columbia (read from the catalogue record on
2026-12-03). So the table a user meets becomes FISS sample sites. Measured on the live layer
today: 68,842 sites, 41,614 with a comment, 1,272 comments of 600 characters or more, none with
a URL.

## Decided at the gate (owner, 2026-12-03)

1. **The tests keep the PSCIS table as a test fixture.** About 95 call sites in
   `test-chf_kable.R` check chef's estimates against Chrome measurements of PSCIS tables
   (751.6 px, 726.62 px, …) and record which ones hung `chrome_print()`. Moving them to FISS
   would mean measuring everything again in Chrome. The CSV moves to
   `tests/testthat/fixtures/pscis_assessments.csv`: it ships in the source tarball but not in
   the installed package, and the same bytes are already in `research/table-engine/table.csv`.
   Access Only grants no licence but does not forbid this. The owner's rule: if it is iffy,
   keep it (as when the licence line was dropped on 2026-11-21). Whether a second table makes
   contributing harder can be discussed as a later, low-key issue: move the measured kable
   tests to FISS and delete the fixture (offered in the report, not filed).
2. **11 columns, not 13: AGENCY_NAME and WATER_TEMPERATURE are dropped.** All 13 need
   603 to 620 px at chef's default 9 px against the 589 px text block. Choosing other rows
   cannot fix that, because the headers and capitalised names set the width. The 11 columns
   (estimated on a candidate pick) need 503 px at 9 px and 554 at 10, but 605 at 11 and 656 at
   12. That matches PSCIS: it fits at the paged default and is too wide at larger type, so the
   demo still shows both. It stays a good demo: 120 rows, 11 columns, three comments of
   600 characters or more. #88's body gets a `## Decisions` section saying this.

Mechanism, decided here:
- **Row pick** (mirrors `research/table-engine/make_table.R`). Keep sites that have a site
  comment, a gazetted name and a survey date between 1970 and today (the layer holds dates such
  as 0996 and 9609), with all 11 columns filled and the measurements in plausible ranges (this
  drops the layer's placeholder values such as 99999, 999 and -1). Drop comments with a URL or
  an email address, comments with a word over 30 characters, and our own surveys (by agency).
  Then take three comments of 600 characters or more (the shortest, the median and the longest
  up to 1,500 characters, near PSCIS's longest of 1,495, so the row still fits a page), and the
  first 117 by id with shorter comments.
- `data-raw/testdata_fiss.R` loads the source tree (`pkgload::load_all()`) and refuses to write
  unless the table fits at 9 px and is too wide at 12 px, the facts the `chf_font()` note
  states.
- The OGL credit is one line wherever the source is credited: the catalogue link plus "Contains
  information licensed under the Open Government Licence – British Columbia", which the licence
  requires.
- Five research probes read `inst/testdata/pscis_assessments.csv`. They are repointed at
  `research/table-engine/table.csv` (same bytes), so research stays self-contained. Nothing
  else in research/ changes.
- The render helpers `ids_missing()` and `rows_split()` gain an `id` argument (default
  `"stream crossing id"`), so `vignette_paged.R` can check the FISS ids.
- NEWS bullet; `Bump: minor` (the file `system.file("testdata", "pscis_assessments.csv")`
  no longer exists).

## Phase 1: Move PSCIS to a test fixture
- [x] Baseline: commit the baseline, then run `devtools::test()` and record the pass/skip counts
- [x] `git mv inst/testdata/pscis_assessments.csv tests/testthat/fixtures/pscis_assessments.csv`; add `tests/testthat/fixtures/README.md` (what it is, source layer, no licence stated, why the tests keep it, identical to `research/table-engine/table.csv`)
- [x] `helper-render.R`: `read_pscis()` reads `testthat::test_path("fixtures", "pscis_assessments.csv")`; `test-chf_lt.R` lines 2 and 732 read the fixture
- [x] Repoint `probe_browser_fit.R`, `probe_caption_low.R`, `probe_lt_gaps.R`, `probe_lt_shiny.R` and `probe_type_scale.R` at `research/table-engine/table.csv`
- [ ] Verify: `devtools::test()` gives the same counts as the baseline

## Phase 2: Build the FISS table
- [x] Write `#88`'s body `## Decisions` (the two gate decisions above)
- [x] Test first: `tests/testthat/test-testdata.R` checks `fiss_sample_sites.csv` has 120 rows, 11 named columns, unique ids, exactly 3 comments of 600 characters or more, and fits at 9 px but not at 12 px (`chf_kable_width()`, 589 px)
- [x] `git mv data-raw/testdata_pscis.R data-raw/testdata_fiss.R` and rewrite it: fetch by permanent id, select, filter and pick as above, assert, write `inst/testdata/fiss_sample_sites.csv` (UTF-8, `na = ""`), print the retrieval date
- [x] Run it; `inst/testdata/README.md` describes the table and credits the source in one line
- [x] Verify: `test-testdata.R` passes; read the CSV for anything that names a project or person beyond the public agency data

## Phase 3: Examples, docs, README, article
- [x] Examples in `R/chf_kable.R`, `R/chf_lt.R`, `R/chf_lt_output.R` read FISS, pick columns by name, with captions and footnote worded for sample sites
- [x] `R/chf_font.R` note: the 11 columns fit a letter page with 30 mm margins up to about the px that `chf_kable_width()` gives (computed, not guessed)
- [x] `devtools::document()`; `README.Rmd` example and Data section (one-line credit with link); `devtools::build_readme()`
- [x] `vignettes/chef.Rmd`: data paragraph, `crossings` → `sites`, `stopifnot` to 11 columns, captions, the credit line at the end
- [x] NEWS bullet under a development heading
- [x] Verify: examples run (`devtools::run_examples()`), the article renders (`rmarkdown::render()` after `load_all()`), `git grep -i -E 'pscis|crossing|assessment'` outside tests/, research/, planning/, NEWS.md and data-raw/testdata_fiss.R finds only data-raw/vignette_paged.R (Phase 4), the data's own words and chf_caption()'s illustrative caption (review G2, declined)

## Phase 4: Paged figures
- [x] `helper-render.R`: `id` (and `cols_text`) arguments on `ids_missing()`, `ids_printed()` and `rows_split()`, `caption` and `intro_text` on `render_chf_kable()`, PSCIS defaults (review B1, B2); `data-raw/vignette_paged.R` prints FISS through its own `read_fiss()`, read by path (review A4), and records the column count (review AC2)
- [x] Commit, then run `Rscript data-raw/vignette_paged.R` on the clean tree; commit `vignettes/figures/paged-*.png`, `man/figures/README-paged.png` and the provenance file
- [x] Verify: read the PNGs (every row whole, no words broken, caption numbered); the provenance row count is 120

## Owed at the end (reported, done after merge)
- [ ] Offer the owner a draft of the low-key issue: move the measured `chf_kable()` tests to FISS and delete the PSCIS fixture (discuss; not filed)

## Validation
- [x] Tests pass (`devtools::test()`, same counts as the baseline plus the new file): `[ FAIL 0 | WARN 13 | SKIP 1 | PASS 936 ]` at 5c9f122, the baseline's 925 plus 11
- [x] `/code-check branch` clean: 5 rounds, ended by enumeration (85 claims; review-verdict.md)
- [x] `R CMD check` (examples and vignette) clean at 24d7841 (0/0/0); lintr 0 lints on `origin/main` and on 1f85f49; `pkgdown::check_pkgdown()` no problems
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive`, then `/gh-pr-push` with `Bump: minor`

