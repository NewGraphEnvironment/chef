# Code check, round 7: `chf_caption()` drops its default tip text

## Checklist read

- code-check.md: the prose (no `|` rows) of all 14 H3 under `## Mechanisms` (opening passages of each, in full for "A guard that fails toward pass", "Zero-length, empty, and unset are three different things"); also "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". Not read: the other 23 headings (Rules that stand alone, Security, Spreadsheets and PDFs; none names a tool or shape this diff uses).
- code-check-r.md: "Tests that silently do not run", "Inserting a helper between a roxygen block and its function rebinds `@export`", "testthat 3e `expect_message()` returns the condition, not the expression's value". Not read: the other 133 headings (no DBI, glue, sf, regex building, file, date or network code in the diff).
- code-check-shell.md: none read (no shell in the diff). Not read: all 77 headings.
- code-check-spatial.md: none read (no spatial code). Not read: all 101 headings.

Checks run: read `R/chf_caption.R`, `tests/testthat/test-chf_caption.R` and the diff; grepped the tree (R, Rmd, md, Rd) for `tip_text`, `tip_flag`, `tip`, "scrolls sideways" and "first columns stay"; read `origin/main`'s `chf_caption()` signature (0.3.1: `tip_flag = TRUE`, sort-arrow text) to check the NEWS bullet; `gh issue view 86` and `81` for the titles the diff cites. Did not run the test suite (one is running).

## Findings

- **[severity: fragile]** research/table-engine.md:93 (not in this diff) — "`chf_caption()`'s DT-era tip asked for one; #81 replaced its text and turned it off by default." After this diff `tip_text` defaults to `NULL`: the text was not replaced, it was removed, and `tip_flag = TRUE` alone now stops. A reader of the durable research file (which `CLAUDE.md` points to) would expect a replacement default note to exist. Same class as round 6's table-functions.md finding, one file over; the grep for "scrolls sideways" misses it because it paraphrases. Suggested: "#81 turned it off by default and #86 removed its text (`tip_text = NULL`)."
  - **Rule:** code-check.md "Documentation Staleness"

Minor, provenance only (no code contradiction): research/table-functions.md:3's header still reads "the `chf_caption()` tip ... 2026-12-15 (#81, #82)" and its **Issues** list has no #86, while line 36 now cites #86 and was re-read 2026-12-17.

The code change itself is sound: the NULL check precedes `chf_check_string()`, so `tip_flag = TRUE` with no `tip_text` gets the clear message; `tip_text` is still unread when `tip_flag = FALSE` (`if (tip_flag) tip_text` in the `paste0`); `chf_lt()` calls with `tip_flag = FALSE` and never reaches the new stop; no other caller in R/ or tests/ passes `tip_flag = TRUE` without `tip_text`. The test's regexp "pass the note as `tip_text`" matches the message (backticks are literal). The NEWS bullet matches 0.3.1's defaults on `origin/main` and the new code; the roxygen, `man/`, vignette, table-functions.md:36 and archive README statements match the code (`paste0` joins with nothing between, so "start it with a space" holds).

index, diff and changed files read from file
