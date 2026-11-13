# Test data

`pscis_assessments.csv`: 120 stream crossing assessments from the Provincial Stream
Crossing Information System (PSCIS), assessed since 2019, 13 columns. Three assessment
comments are 600 characters or longer, so the table is long, wide and carries long text.

Source: BC Data Catalogue, `WHSE_FISH.PSCIS_ASSESSMENT_SVW`, retrieved 2026-11-12.
Contains information licensed under the Open Government Licence – British Columbia.

Produced by `research/table-engine/make_table.R` and copied here by
`data-raw/testdata_pscis.R` in the package's source repository.
