## Outcome

chef's bundled example table is now 120 FISS stream inventory sample sites (`inst/testdata/fiss_sample_sites.csv`, 11 columns, Open Government Licence – British Columbia), built by `data-raw/testdata_fiss.R`, in place of the PSCIS crossings, which the catalogue lists as Access Only. The examples, README, Get started article, paged figures and the `chf_font()` note read it. The tests keep the PSCIS table as a fixture (`tests/testthat/fixtures/pscis_assessments.csv`), because many of them check chef's estimates against Chrome measurements of those rows. Two owner decisions at the gate: drop AGENCY_NAME and WATER_TEMPERATURE so the table fits the paged text block at 9 px, and keep PSCIS for the tests. The code review ran five rounds, and three of its findings sat inside a previous round's fix. Each round had checked a stand-in for "a split of this row would be seen", ending at a limit of the existing `rows_split()` helper itself, which is filed as #89.

## Measurement

- The FISS layer on 2026-12-03 had 68,842 sites, 41,614 with a comment and 1,272 with a comment of 600 characters or more. It holds placeholder values (99999, 999, -1), zeros, pool depths that look like centimetres, and dates such as 0996 and 9609.
- All 13 columns of the first draft needed 603 to 620 px at 9 px against a 589 px text block. The headers and the capitalised names set that width, so no choice of rows fit. With 11 columns, the header and its widest row need 485.2 px at 9 px and 582.8 at 11, crossing 589 at 11.13 px (631.6 at 12). That is why the `chf_font()` note says "about 11 px", in place of the PSCIS table's 9.75.
- The build first counted comment lengths with the catalogue's CRLF, which `read.csv()` drops: the shortest long comment was 604 characters in memory and 601 read back. It also kept 22 sites that repeat another in every column but the id, and then one row with no word of its own (site 18597). The build now picks from the table as read back and rebuilds byte-identical (md5 1a62431b…). The table has long comments of 601, 713 and 1,391 characters, was surveyed 1997-08-16 to 2001-10-02, and prints 120 rows on 11 pages.
- Tests: `[ FAIL 0 | WARN 13 | SKIP 1 | PASS 925 ]` at the baseline and `PASS 936` at the end, the 11 new expectations being `test-testdata.R`. R CMD check: 0 errors, 0 warnings, 0 notes.

## Owed

- Offer the owner a draft of the low-key issue: move the measured `chf_kable()` tests to FISS and delete the PSCIS fixture (discuss; not filed)

Closed by: the pull request for branch 88-bundle-fiss-stream-sample-sites-as-the-e
