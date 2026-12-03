# Test fixtures

`pscis_assessments.csv`: 120 stream crossing assessments from the Provincial Stream
Crossing Information System (PSCIS), assessed since 2019, 13 columns. Three assessment
comments are 600 characters or longer, so the table is long, wide and carries long text.

Source: BC Data Catalogue, `WHSE_FISH.PSCIS_ASSESSMENT_SVW`, retrieved 2026-11-12.

The tests read this table, not the example table in `inst/testdata/`, because many of them
check chef's width and height estimates against Chrome's measurements of these exact rows,
and record which of these tables printed and which hung `pagedown::chrome_print()`
(`research/table-engine/`). It is the same file as `research/table-engine/table.csv`, built by
`research/table-engine/make_table.R`.
