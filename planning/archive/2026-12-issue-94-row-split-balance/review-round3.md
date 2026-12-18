## Checklist read

- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped, long lines cut at 900 characters); outside them the opening part of 3 headings ("Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers"); the other 22 H3 not read.
- `code-check-r.md`: 10 of 136 headings, the first 2,600 characters of each: Tests that silently do not run; A `skip_if_not()` skips only its own block; `expect_gt()` and friends; `paste()` with a zero-length argument; `strsplit()` drops a trailing empty field; Under `R CMD check`, tests run from a temp dir; `match()` treats NA as a matchable VALUE; Long non-ASCII text; A `pkg::` call in a test; A `function(...)` mock. 126 not read.
- `code-check-shell.md`, `code-check-spatial.md`: index only; the diff has no shell or spatial code.
- index, diff and changed files read from file (of the changed files: the helper, both data-raw scripts, the probe's header and the print tests; the rest of `test-chf_kable.R` not read)

## Mechanism

A comment gives a reason or a scope for the code from memory of an earlier form of it (the prototype, the plan, a sibling case), and nothing runs that sentence. The same fact is then written in the helper, the tests, the probe and the plan, so the copies differ. Both findings below are this mechanism. Neither changes what the check returns.

## Findings

- **[severity: fragile]** tests/testthat/helper-render.R:224 (and planning/active/task_plan.md:55) — The comment says "NFKC comes first: pandoc puts a no-break space after an abbreviation". That is not why it is first, or why it is there. The white-space step is ICU's `\p{White_Space}`, which takes the no-break space itself. The reason was true of the prototype, which used Perl's `\s`, and the plan still names `\s`. Probe: on "e.g.", a no-break space and "f", the white-space step alone gives "e.g.f", and Perl's `\s` does not. `text_fold()` with NFKC moved last gives the identical result on the test's own string, so no test holds the order either. What the order does serve: 52 characters in the basic plane that are not white space become text holding a space under NFKC (a spacing accent, for one). The ligature and ellipsis reasons are true of using NFKC, not of its place. Not a line an earlier round changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** tests/testthat/test-chf_kable.R:1166 (and planning/active/task_plan.md:20) — Two sentences claim more than the code does. The test's comment says "each case moves or adds one line, at every page boundary". Three of the five cases do. The line that skips a page runs at 12 of the 13 boundaries. The first page's lost line (line 1213) neither moves nor adds a line and runs on one page, so a reader would think a lost line is tried everywhere. In the plan, "Any difference is a split" is contradicted by its own later item and by the helper's comment, which list differences with no row split (a footnote, Markdown in a cell). Found by reading the loops; the case counts are from the stored PSCIS print. Not lines an earlier round changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Every place the mechanism reaches

| sentence | checked by | verdict |
|---|---|---|
| helper 223: one string from the table or the PDF | four unsplit prints read 0 | true, with the Markdown exceptions listed at 249 |
| helper 224: why NFKC is first | probe above | **false** (finding 1) |
| helper 236: 0 only when every row prints whole | 250 random words per long print removed one at a time: never 0 | true of text. A page holding only the header after the last row reads 0, so a row cut where it is blank would not show; not seen in any print |
| helper 237-240: the balance, and the first page's | code; first page's lost line reads 1 on both long prints | true |
| helper 241: sees words the next row or header has; reads no position inside a row | "width" and "7" seen at 23 of 23; ids are placed by page only | true |
| helper 244: boundaries, plus 1; not a count of rows; lost text is missing at every earlier boundary | rows allowed to break: 85 characters off at each of the first three PSCIS boundaries | true |
| helper 246: a message names each one | 13 and 12 messages for counts of 13 and 12 | true |
| helper 246: an id that did not print is counted | each of 120 ids removed alone, both long prints: at least 1 every time | true |
| helper 249: what reads as a split though none did | code; rounds 1 and 2 printed the Markdown and footnote cases | true |
| helper 266, 270, 293, 302: id column, closing sentence, last row, one-page table | code and the probes below | true |
| test 1160, 1181, 1206, 1215, 1234, 1242 | code | true |
| test 1166: each case, every boundary | code | **false** (finding 2) |
| test 1212: only the first page's balance sees its lost line | reads exactly 1 | true |
| test 1252: neither table holds a quote, dash or ellipsis | counted: 0 cells, apostrophes and `--` included | true |
| testdata_fiss.R: the old check read words; the new needs no such rule | code of both rules; round 2 for site 18597 | true |
| vignette_paged.R: "the messages above name the pages" | message order in the code | true |
| probe_caption_low.R 38-42 | code; round 2's runs for the footnote and NA cases | true |
| task_plan 1: the band above the first id holds row words | 13 of 13 and 10 of 10 | true |
| task_plan 2: "Any difference is a split" | helper 249 | **too wide** (finding 2) |
| task_plan 2, 3, 5: the measured counts, the first page, the number's meaning | re-measured | true |
| task_plan 55: the reason for NFKC first | probe above | **false of the shipped code** (finding 1) |
| findings.md: rows allowed to break, 13 off by 20 to 617 and 12 off, old rule 9 and 9; ids 18535 and 19283 missing; "conductivity <10ms" at page 9's foot | re-measured | true |
| findings.md and progress.md: old rule 17 of 23 moved lines (8 and 9), 0 of 23 and 0 of 23, 3 of 21 past a page, 0 of 2 lost; new rule all | re-measured with the old helper | true |

## Probed and sound

- Ids out of order: a later row's id added in the id column of an earlier page reads 12, an earlier row's id on a later page reads 5. Both err toward reporting.
- A middle page with no words reads 4, with no error. With the words of each page in random order it stops, since the closing sentence is found by word order.
- Margins: the test and the helper use the same two bounds.
- Not checked: a Linux print, and the closest-height search on prints other than the stored ones.
