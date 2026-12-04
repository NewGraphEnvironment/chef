# Findings — Bundle FISS stream sample sites as the example table, replacing the PSCIS crossings (#88)

## Issue context

chef's bundled example table becomes 120 FISS stream inventory sample sites that carry a site comment, 13 columns: `STREAM_SAMPLE_SITE_ID`, `GAZETTED_NAME`, `SURVEY_DATE`, `AGENCY_NAME`, `SURVEYED_LENGTH`, `CHANNEL_WIDTH`, `WETTED_WIDTH`, `GRADIENT`, `POOL_DEPTH`, `WATER_TEMPERATURE`, `DOMINANT_BED_MATERIAL`, `CHANNEL_PATTERN`, `SITE_COMMENTS`. The build keeps a few comments of 600 characters or more, so the table stays long, wide and carries long text.

Source: [Stream Inventory Sample Sites](https://catalogue.data.gov.bc.ca/dataset/stream-inventory-sample-sites), BC Data Catalogue.

What changes:
- `inst/testdata/`: `pscis_assessments.csv` becomes `fiss_sample_sites.csv`, and the folder's `README.md` describes the new table and credits its source in one line
- `data-raw/testdata_pscis.R` becomes `data-raw/testdata_fiss.R`, which fetches and filters the layer and writes the CSV
- the examples in `R/chf_kable.R`, `R/chf_lt.R` and `R/chf_lt_output.R`
- the font note in `R/chf_font.R`
- `README.Rmd` and `README.md`, with the source credited in one line with its link
- the paged vignette (`data-raw/vignette_paged.R`) and the Get started article (`vignettes/chef.Rmd`)
- the tests that read the table: `tests/testthat/test-chf_kable.R`, `test-chf_lt.R`, `test-chf_caption.R` and `helper-render.R`

## Layer facts (measured 2026-12-03)

- Catalogue record `e616864b-8991-42d1-a2f9-4d4402c32be8` (Stream Inventory Sample Sites): Open Government Licence - British Columbia, audience Public. PSCIS (`pscis-assessments`): Access Only.
- 68,842 sites, 81 fields; 41,614 carry a comment, 1,272 of 600 characters or more (max 2,642); no comment carries a URL; 899 carry an `@` (mostly "at", some email addresses).
- GAZETTED_NAME is upper case and missing on 51,067 sites; SURVEY_DATE missing on 11,334, with dates such as 0996-08-22 and 9609-10-01; measurements carry placeholders (CHANNEL_WIDTH 99999, POOL_DEPTH 999, WATER_TEMPERATURE 903, -1).
- 45 sites are surveys by the package author's own company (AGENCY_NAME), excluded from the pick.

## Width at the paged default (chf_kable_width(), 589 px text block)

Candidate pick (complete rows, first by id plus three long comments):

| table | 9 px | 10 px | 11 px | 12 px |
|---|---|---|---|---|
| FISS, 13 columns | 620.5 | | | 809.3 |
| FISS, 13, comment words <= 12 chars | 602.6 | | | 785.4 |
| FISS, 13 columns | 8.5 px: 589.0, 8 px: 557.5 | | | |
| FISS, 12 (no AGENCY_NAME) | 559.1 | | | |
| FISS, 12 (no WATER_TEMPERATURE) | 564.4 | | | |
| FISS, 11 (neither) | 503.1 | 553.9 | 604.7 | 655.5 |
| PSCIS, 13 columns | 577.9 | | | 751.6 (Chrome) |

The headers ("temperature", "material") and capitalised gazetted names set the 13-column width, so choosing rows cannot bring it under 589 px at 9 px.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `'\.' is an unrecognized escape` from a multi-line `Rscript -e` | Run probes from a script file in the scratchpad |
