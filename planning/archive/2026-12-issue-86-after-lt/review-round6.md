# Code check, round 6: `chf_caption()` drops its default tip text

## Checklist read

- code-check.md: the prose (no `|` rows) of all 14 H3 under `## Mechanisms`; also "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". Not read: the remaining ~30 headings under "Rules that stand alone", Security, and Spreadsheets and PDFs (none name a tool or shape this diff uses).
- code-check-r.md: "Tests that silently do not run", "Inserting a helper between a roxygen block and its function rebinds `@export`". Not read: the other ~150 headings (the diff uses no DBI, glue, sf, regex, file, date or network code).
- code-check-shell.md: none read (the diff has no shell). Not read: all ~100 headings.
- code-check-spatial.md: none read (the diff has no spatial code). Not read: all ~120 headings.

Checks run: `NOT_CRAN=true` `testthat::test_file("tests/testthat/test-chf_caption.R")` after `load_all()`: 11 expectations' blocks, 0 failed, no error, 0 skipped. Grepped the tree for `tip_text`, `tip_flag`, "scrolls sideways" and "first columns stay"; read issue #17's, issue #86's and PR #93's bodies for the tip.

## Findings

- **[severity: fragile]** research/table-functions.md:36 — the `chf_caption()` bullet still says "`tip_text`'s default now describes `chf_lt()`'s default freezing, so it overstates for `cols_freeze_left = 0`". After this diff `tip_text` defaults to `NULL` and `tip_flag = TRUE` without it stops, so the durable research file (the one `CLAUDE.md` points readers to for table decisions) states a default the code no longer has. The instructed grep for "scrolls sideways" misses it because the line paraphrases the sentence rather than quoting it.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/archive/2026-12-issue-86-after-lt/README.md:3 — this branch's own archive summary says "its default `tip_text` says what a `chf_lt()` table does". The diff contradicts that outcome statement, which is the one future sessions read to catch up on #86.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** issue #17 body (the planned `my_tab_caption()` forwarder; not in this diff) — the snippet forwards `tip_flag` whenever the caller gave it (`if (!missing(tip_flag)) args$tip_flag <- tip_flag`) and `tip_text` only when given. A report call `my_tab_caption(tip_flag = TRUE)` with no `tip_text` (plausible, since the staticimports copy defaults to `TRUE`, so some reports spell it out) used to print a tip and, once #17 lands as written, now stops with this diff's new error. The body's reason ("chef adds no tip by default") still reads true, so nothing in it flags the change. The forwarder needs a rule for `tip_flag = TRUE` without `tip_text` (drop the flag, or pass the copy's own text); that is work owed in #17's body.
  - **Rule:** none

Note, not a code finding: PR #93's body (line 2) still quotes the reworded default tip ("NOTE: The table scrolls sideways; its first columns stay in place.") and line 28 says "The default tip's wording is yours to change". The task's step 4 already covers updating it.

The code change itself is sound: `tip_text` is validated only when `tip_flag` is `TRUE`, the NULL check comes before `chf_check_string()`, the error's claim ("chef supplies none") is true, `chf_lt()`'s call (`tip_flag = FALSE`) never reaches it, and the NEWS, roxygen, `man/` and vignette text match the code.

index, diff and changed files read from file
