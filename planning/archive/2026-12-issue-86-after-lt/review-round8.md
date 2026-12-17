# Code check, round 8: `chf_caption()` drops its default tip text

## Checklist read

- code-check.md: the prose (no `|` rows) of all 14 H3 under `## Mechanisms`, in full; also "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". Not read: the other 23 headings (Rules that stand alone, Security, Spreadsheets and PDFs; none names a tool or shape this diff uses).
- code-check-r.md: "Tests that silently do not run", "Inserting a helper between a roxygen block and its function rebinds `@export`". Not read: the other 134 headings (no DBI, glue, sf, regex building, file, date, network or mock code in the diff).
- code-check-shell.md: none read (no shell in the diff). Not read: all 77 headings.
- code-check-spatial.md: none read (no spatial code). Not read: all 101 headings.

Checks run: read the diff, `R/chf_caption.R`, `tests/testthat/test-chf_caption.R`, `R/chf_lt.R` (callers of `chf_caption()`), the vignette passage, both research files and the issue-86 archive README. Grepped every tracked text file (`git ls-files`, minus `planning/archive/` other than the issue-86 README, minus binaries and data CSVs, which were grepped separately and hold no tip text) case-insensitively for `tip`, `note`, `sort arrow`, `sideways`, `scrolls`, `click`, `first columns stay`, `DT-era` and `my_tab_caption`; read `origin/main`'s `chf_caption()` signature (0.3.1: `tip_flag = TRUE`, sort-arrow text) to check the NEWS bullet's "old one"; confirmed the branch is level with origin (`4be271b`). Did not run the test suite (one is running).

## Mechanism

Rounds 6 and 7 found one fact (what `chf_caption()`'s tip default is) restated in several files, each restatement paraphrased ("its default `tip_text` says what a `chf_lt()` table does", "#81 replaced its text"), so a grep for the removed sentence ("scrolls sideways") finds none of them. This is "A guard's scope, escape hatches, and remedies" (a restatement names its population in words a token grep cannot reach; terminate by enumerating every claim) and "Written data outlives the fix" (when a value changes, enumerate every artifact quoting it). The sweep below is by the words a paraphrase must use (tip, note, sort arrow, scroll, click), not by the old sentence.

## Enumeration: every tracked statement of the tip default or tip text

| place | verdict | why |
|---|---|---|
| NEWS.md:3 | true | `tip_flag = FALSE`, `tip_text = NULL` and the stop all match the code; "the old one ... sort arrow" matches 0.3.1 on `origin/main` (`tip_flag = TRUE`, sort-arrow text). |
| R/chf_caption.R:36-40 (roxygen `@param`) | true | `tip_text` is unread when `tip_flag = FALSE` (`if (tip_flag) tip_text` in the `paste0`, validation inside `if (tip_flag)`); `paste0` joins with nothing between, so "start it with a space" holds; the NULL check stops before `chf_check_string()`. |
| R/chf_caption.R:18 | true | Both arguments are passed through `htmltools::HTML()`. |
| R/chf_caption.R:52-55 (example comment) | true | Passes `tip_text` with `tip_flag = TRUE`, so it would run. |
| R/chf_caption.R:59, 73-77 (code, error text) | true | "chef supplies none" holds (default `NULL`); message matches the test's regexp. |
| man/chf_caption.Rd:10, 20-22, 69-72 | true | Matches the roxygen line for line (regenerated). |
| R/chf_lt.R:25 / man/chf_lt.Rd:67 ("without its tip") | true | `chf_lt()` calls `chf_caption(caption_text, tip_flag = FALSE, label = label)` (R/chf_lt.R:151), so the new stop is unreachable from it. |
| tests/testthat/test-chf_caption.R:7-8, 29-34, 78-80 | true | Asserts `NULL` default, the stop on `tip_flag = TRUE` alone, the joined text, and no read of `tip_text` when off. No other test or R file calls `chf_caption(tip_flag = TRUE)` without `tip_text` (test-chf_kable.R:2185 and test-chf_caption.R:94 pass `FALSE`). |
| vignettes/chef.Rmd:100 | true | Names both arguments; no chunk evaluates `tip_flag = TRUE`. |
| research/table-functions.md:3 (header) | true | Dates the tip 2026-12-17 (#86); #86 in **Issues**. |
| research/table-functions.md:36 | true | `tip_text = NULL`, the stop, and "the old note answered a DT defect" (the DT-era sort-arrow tip) match the code and the owner's reason. |
| research/table-functions.md:35, :20, :42 | true | "keeps `my_tab_caption()`'s arguments" is about names (formals test pins them); :42 leaves the forwarder's adaptation to #17 (out of scope here). |
| research/table-engine.md:93 | true | "#81 turned it off by default and #86 removed its text (`tip_text = NULL`)" matches the code. No other line of the file mentions the tip. |
| research/README.md:11 | true | Lists `chf_caption()` only; states no default. |
| planning/archive/2026-12-issue-86-after-lt/README.md:3 | true | "adds no tip by default and supplies no tip text (`tip_text = NULL`)". |
| planning/backlog.md:38, 56, 140, 146 | history, accepted | The move as filed: its title and its gate ("a tip true for lt, or `tip_flag = FALSE` by default"); :146's present tense describes the 0.3.1 default the move was filed against. Not a claim about the current code. |
| research/table-engine/probe_lt_gaps.R:3, 24-25 | history, accepted | Describes what that probe measured about the DT-era default; the probe's purpose, not the current default. |
| research/table-engine/table-engine.Rmd:130-132 | history, accepted | Describes how reports used `my_tab_caption()`; no tip default stated. |
| NEWS.md:19 | true | Names `my_tab_caption()` as replaced; no tip default. |
| CLAUDE.md (chef project section) | true | Mentions `chf_caption()` only for where chef's stylesheet reaches; no tip default. The rest of the hits are synced convention text ("tip" of a branch). |

Hits for `sideways`, `scrolls`, `click` and `note` elsewhere (R/chf_lt.R:9, :53, :65, R/chf_kable.R:171, inst/chf_lt/*, test-chf_lt.R, test-chf_kable.R, the probe scripts, research/table-pdf-sizing.md:33, research/chrome-print-temp-files.md:32) describe frozen columns, scroll boxes, footnotes or check NOTEs, not the caption tip. Missed by the session's enumeration and checked here: R/chf_caption.R:18, research/table-functions.md:20/:35/:42, research/README.md:11, table-engine.Rmd:130-132, NEWS.md:19, CLAUDE.md; all true or history.

## Clean

No issues found. The code change is sound (the NULL check precedes `chf_check_string()`, `tip_text` stays unread when the tip is off, no in-tree caller reaches the new stop, NAMESPACE untouched), the error message's claim is true and its test matches the literal part of the message, and every tracked statement of the tip default agrees with the code.

index, diff and changed files read from file
