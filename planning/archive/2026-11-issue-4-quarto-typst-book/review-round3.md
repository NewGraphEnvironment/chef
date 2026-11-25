# Code-check round 3: #4 branch (a14b181...283b186)

## Checklist read

- **code-check.md**: I read the prose of all 14 H3s under `## Mechanisms` and skipped the table rows. I did not read the other 24 H3s.
- **code-check-r.md**: I read 7 sections and did not read the other 115:
  - "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"
  - "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`"
  - "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"
  - "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"
  - "`sub()` takes one replacement, not one per element"
  - "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"
  - "`file(open = "wb", encoding = )` does not re-encode on write"

  Round 2's 14 R sections cover the rest of the code this branch touches, and the only new code is `probe_tall_rows.R` and `words_below`.
- **code-check-shell.md**: I read none of its 72 sections, because the branch has no shell code.
- **code-check-spatial.md**: I read none of its 94 sections, because the branch has no spatial code.

## How I verified

Everything was read-only:
- I ran `Rscript research/table-engine/probe_tall_rows.R` and got the same output the write-up reports.
- I read `checks_quarto.csv`.
- I recomputed `words_below` on the 1.8.25 PDFs, copied out of 638d1d7 with `git show` into the session scratchpad.
- For each kept-whole run, I read with `pdftools::pdf_data()` the comment column on the page that carries each tall row's id, and compared the last printed words with the comment's actual last words.
- I read orange-book 0.7.1's `book()` for its margins.

These held up:
- All 15 twin stems exist, so no row of the probe returns NA.
- `words_below` is 0 in all 36 split runs. It reads 79/101/104 in the full-comment kept-whole runs with a narrow comment column, 95 in the 13-column cut-300 kept-whole runs, 49 in the book, and 1,023–1,994 in the 13-column 9 pt unbreakable runs.
- On the 1.8.25 PDFs, `words_below` is 79 for `q_gt_c9_brk_keep` and `q_kable_html_c9_brk_keep`, 104 for `q_gt_brk_keep`, and 0 for `q_gt_c9_brk` and `q_kable_html_cut300_c9_brk_keep`.
- The book's bottom margin is 2.5 cm (`margin: (x: 3cm, bottom: 2.5cm, top: 3cm)`, with no override in `q_book.typ`).
- The book's printed page numbers equal the PDF page index on pages 2–35, so the page-number exclusion in `words_below` holds for these PDFs.
- `overflow_table_words` now equals `overflow_words` in every Typst row.
- The table-pages restatement in findings.md and the write-up holds.

## Mechanism

**The shared assumption is that one token found in the PDF stands for the whole thing it belongs to having printed.** Each instance has a control that tests whether the token can be found, and none tests whether the token covers what the claim is about.

- Rounds 1–2: the id stood for the row (`ids_missing`, so "every row"), and "pages carrying an id" stood for the table's pages (`table_pages`, `overflow_table_words`).
- Round 3: `probe_tall_rows.R` lets the comment's last unique word of 6+ characters stand for the comment's end. That word can sit well before the end:

  | comment | mark | where the mark sits |
  |---|---|---|
  | 125179 | "sections" | about 290 characters into a 540-character comment |
  | 57696 | "limited" | at 393 of 484 |
  | 57681 | "burbot" | at 437 of 481, ahead of "captured downstream." |
  | 197485 | "diameter" | mid-comment |

  - In the 9-column runs "diameter" is also a header word, printed on every page (29–34 hits), so that comment can never read as cut there.
  - The twin control shares the same predicate (is the mark findable?), so it agrees by construction and cannot see a cut that falls after the mark.
  - A known-cut row reads as found:
    - In the book, row 57681 stops at "captured down-" at the page foot, yet "burbot" is found.
    - Row 125179 stops at "Abundant large woody", missing "debris and gravels suitable for spawning.", yet "sections" is found.
- The probe also assumes its population. Only comments over 400 characters are taken to be tall enough. At 13 columns that is false.

Where the mechanism reaches now:

| place | holds now? |
|---|---|
| check_outputs.R `ids_missing` (id = row), with its limitation now documented beside `words_below` | yes, as documented |
| check_outputs.R `table_pages` (pages with an id), restated as such in the write-up and findings | yes |
| check_outputs.R `overflow_table_words` (now the span from the first id page to the page after the last) | yes (equals `overflow_words` on every PDF) |
| check_outputs.R `words_below`: counts spill and cut alike (stated); excludes words equal to the PDF page index | yes for these PDFs |
| probe_tall_rows.R `end_mark` (last unique 6+ char word = end) | **no** |
| probe_tall_rows.R population (only >400 characters can pass a page) | **no** (at 13 columns) |
| probe_tall_rows.R twin control | **no**: it controls findability, not endness, and its one "twin miss" is the probe's own artifact |
| table-engine.md:172 "losing no row" and :174 "with every row" | yes only by the id definition; 6 of the book's rows lose text |
| table-engine.md:182 "with rows allowed to split, nothing is lost" | yes as far as the data goes (`words_below` 0 in all 36 split runs) |
| table-engine.md:228 "`probe_tall_rows.R` tells the two apart by looking for the end of each long comment" | **no** |
| table-engine.md:280-283 "lose the end of 9 at 13 columns, 5 at 9 columns and 5 at 7 pt" | **no** |
| table-engine.md:283 "(9 of 10 at 7 pt, where the twin itself misses one …)" | **no** |
| table-engine.md:284-285 cut-300 13-column runs "still print 95 words below the page" | the number holds, but 9 rows in those runs lose their ends, which nothing states |
| table-engine.md:306 "losing the ends of 5 long comments" | **no** |
| table-engine.md:314-315 book "ends of 4 of the ten long comments are missing" | **no** |
| table-engine.md:359 verdict "cut down before it prints" | yes at 9 columns (cut-300 kept-whole runs have 0 below) |
| table-engine.md:668 Limits "checks only the ten comments over 400 characters for a lost end" | the scope holds; the implied coverage does not (see above) |
| findings.md:115 `words_below` figures | yes |
| findings.md:117 "9 … 5 … 5; the twins print all 10 (9 at 7 pt). The book misses 4" | **no** |
| findings.md:118 1.8.25 `words_below` figures | yes |
| run_book.R:5-6 "its tallest row runs off the page foot" | **no** (six rows do) |

## Findings

- **[severity: bug]** research/table-engine.md:280-283, 306, 314-315, 228 (with planning/active/findings.md:117 and research/table-engine/probe_tall_rows.R:5-6, 22-27): the counts of long comments that lose their end are undercounts. The probe's "end" is not the end.
  - Comments whose last words do not print on the page carrying their id (the next page opens with the header and a new row):

    | run | lost ends | the write-up says |
    |---|---|---|
    | 9 columns (gt, `kable_html`, pipe `_cwoff`) | 6: 125179, 57690, 57681, 198692, 199278, 204365 | 5 |
    | 7 pt (gt, `kable_html`) | 7: 57696, 125179, 57690, 57681, 198692, 199278, 204365 | 5 |
    | the book | 6: 125179, 57690, 57681, 198692, 199278, 204365 | 4 |
    | 13 columns (gt, `kable_html`, pipe `_cwoff`) | all 10 long comments | 9 |

  - At 13 columns, three more comments under 400 characters also run off the foot and lose their ends (pages 25, 27, 31 of `q_gt_brk_keep`):
    - 125175, 343 characters: printed to "passage was restored at the";
    - 125403, 350 characters;
    - 125253, 329 characters.
  - Examples of the printed tails:
    - `q_gt_c9_brk_keep` page 18: row 125179 stops at "none likely down- stream of surveyed".
    - `q_gt_f7_brk_keep` page 17: row 57696 stops at "Too steep for rain-".
    - `q_book` page 24: row 125179 stops at "Abundant large woody".
    - `q_book` page 31: row 57681 stops at "captured down-".
  - Cause: `end_mark()` picks the last word of 6+ characters that is unique in the table's values, and that word can sit well before the cut:
    - "sections" in 125179;
    - "limited" in 57696;
    - "burbot" in 57681;
    - "diameter" in 197485.
  - Uniqueness is checked against `unlist(tab)`, which holds the values only, not the column names. So in the 9-column runs "diameter" matches the `DIAMETER_OR_SPAN` header on every page.
  - The twin control cannot catch any of this, because it asks the same question: is the mark findable?
  - The ranking of configurations does not change (kept whole still loses text and split does not). Every count quoted does change, and the Limits line implies a coverage the probe lacks.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Restore the bug and prove the guard fires" (a known cut, the book's 57681, reads as printed) ; code-check.md "A fixture that cannot reach the failure mode" (the population assumption)
  - **Inside round 2's fix?** yes

- **[severity: fragile]** research/table-engine.md:284-285 (with research/table-engine/probe_tall_rows.R:8-9, 40, and planning/active/findings.md:115): "Cut to 300 characters, the 13-column kept-whole runs still print 95 words below the page" is the only statement about those runs. `words_below` is said to count both spill and cut, and the probe excludes the cut-300 runs ("cannot hold these marks"), so nothing says which one the 95 words are.
  - They are cut. In `q_gt_cut300_brk_keep` (pages 24–36), the 300-character comments of 9 rows stop short of their 300th character: 125175, 125179, 125403, 57695, 57690, 125247, 125253, 199278 and 204365. One example is 204365, printed to "Due to these factors the".
  - So the probe's premise, that only comments over 400 characters are tall enough to pass a page, is false at 13 columns. It also means "cut down before it prints" (line 359) is not a remedy at 13 columns, although 13 columns is already out on width.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"
  - **Inside round 2's fix?** yes

- **[severity: fragile]** research/table-engine.md:283 (with planning/active/findings.md:117 "the twins print all 10 (9 at 7 pt)"): "(9 of 10 at 7 pt, where the twin itself misses one …)" reads as the split run losing a comment end. That contradicts line 182's "with rows allowed to split, nothing is lost".
  - The split twin prints it. In `q_gt_f7_brk`, row 197485 splits across pages 25–26 as "diame-" / [repeated header] / "ter)". The probe rejoins a line-end hyphen only when the next text follows directly, so the header in between hides the word.
  - The "miss" is the probe's artifact, not text the twin lost.
  - **Rule:** code-check.md "The probe is broken before the world is"
  - **Inside round 2's fix?** yes

- **[severity: fragile]** research/table-engine/run_book.R:5-6: "its tallest row runs off the page foot". In the book, six rows run off the foot and lose text (pages 24, 27, 31, 32, 33, 34), and in the 9-column grid run this comment describes, six do too. The singular sends a reader to look for one row.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a quantifier narrower than the population)
  - **Inside round 2's fix?** yes
