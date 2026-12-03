# Code check round 5 (#88): the round-4 fixes (5c9f122)

## Checklist read

- `code-check.md`: all 14 H3s under `## Mechanisms` read in prose (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Their evidence tables were not read. The H3s under Rules that stand alone, Security, and Spreadsheets and PDFs: index lines only.
- `code-check-r.md`: read 3 of 136 (A `data-raw/` script must load the source tree, not the installed package; `paste()` with a zero-length argument returns length ONE, not zero; `vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included). 133 not read beyond the index.
- `code-check-shell.md`: 0 of 77 read (the fix has no shell).
- `code-check-spatial.md`: 0 of 101 read (index only; nothing spatial in the fix).

Index, diff and changed files read from file.

## What was measured

Detached worktree at 5c9f122 (removed afterwards); the live layer fetched independently through bcdata on 2026-12-03 (68,842 rows, at 23:30 UTC).

| fix | check | result |
|---|---|---|
| (2) `rows_split_blind()` | committed CSV, names lower-cased with spaces | `integer(0)` (old: `integer(0)`); row 120 has 38 words the header lacks |
| | PSCIS fixture through `read_pscis()` | `97` (old: `97`); row 97 is the pre-existing blind pair round 2 noted, not the last row |
| | zero-row frame | `integer(0)`, no error |
| | one-row frame (row 120) | `integer(0)`; the same row with only header words: `1` |
| | rows 118-120, last row's text all header words (`stream site`, `channel width`, `pool`, `gradient sample site comments`) | new `3`, old `integer(0)`: the fix fires where the old loop could not |
| | last row with only NA and words under 3 characters | `3` (a row with no words cannot be seen split) |
| | tibble input | `integer(0)` |
| (2) `rows_split()` agreement | `rows_split()` driven with mocked `pdftools::pdf_data()` pages | table on page 1, page 2 holds a word only the last row has, above "After": 1; page 2 holds only header words: 0; the table ends on the PDF's last page: 0 (no page follows, so no split is possible); a mid-table split carrying an own word: 1. So `rows_split()` compares the last row with the header alone on the page after the table, as the new comment says |
| (2) the build | `data-raw/testdata_fiss.R` run in the worktree on the fetched layer (bcdata call swapped for `readRDS()`) | CSV byte-identical, md5 1a62431b3372431a8d31651f997ef71d; same summary line (601/713/1391, 1997-08-16 to 2001-10-02, 485.2/631.6) |
| (3) vignette_paged.R:61 | grep | `testdata_fiss.R` reads `cols_text_fiss` from the helper (:85, :100) and never `id_fiss`: holds. `progress.md` round 2 now says the same |
| (4) the probe comments | md5 and reads | all three read `research/table-engine/table.csv`, md5 acb7ab18... = the fixture; 120 rows, 13 columns: holds. No other "bundled" for PSCIS left in R/, tests/, data-raw/, research/, vignettes, README, NEWS |
| (1) ranges comment | the live layer, out-of-range values per column, split into placeholder (99999, 999, -1), zero, other | see the finding |

Round-4 rows touching the changed lines: #33 and #62 now hold for every row, the last included; #41 holds; #51 holds; #28 is still short (below).

## Findings

- **[severity: fragile]** data-raw/testdata_fiss.R:41-42 — the rewritten comment says "A measurement outside these ranges is a placeholder (99999, 999, -1), a zero, or likely in another unit (pool depths of 25 or 30, read as centimetres)". Most of the layer fits that, but not all of it. Measured on the live layer (68,842 sites), these values fall outside the ranges and are none of the three: GRADIENT 104.33, 116.43 and 130 (a slope over 100 % is steep but real, and percent has no other unit to have been read in); SURVEYED_LENGTH 5,100, 5,500, 6,000, 6,200, 7,600 and 8,200 (long surveys in metres); and the unlisted placeholders 9999 (CHANNEL_WIDTH) and 99999.9 (WETTED_WIDTH). Among the 4,394 sites that pass every other filter, one site's value fits none of the three: a gradient of 104.33. Round 4 named these gradients, and the fix did not cover them, so this is inside the previous round's fix. The comment has no effect on behaviour, and the CSV is unaffected. One wording that holds: "outside these ranges the layer holds placeholders (99999, 9999, 999, -1), zeros, values likely in another unit (pool depths of 25 or 30, read as centimetres) and a few extremes (gradients over 100 %), and the site is left out".
  - **Rule:** code-check.md, "A guard that fails toward pass" ("A comment stating a property is an unexecuted claim ... execute it over the population it quantifies over"); code-check.md, "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": the fix's list leaves out a member of the set round 4 named).

Fixes (2), (3) and (4) hold as claimed and add no new claim or behaviour that fails. The new last-row branch in `rows_split_blind()` makes no change to the built CSV.
