# Code-check round 4: #4 branch, terminal enumeration (a14b181...40f489e)

## Checklist read

- **code-check.md**, the five sections the brief named, read in full:
  - "A proxy is not the property"
  - "A guard's scope, escape hatches, and remedies"
  - "Verification that reads its own output"
  - "One fact derived twice"
  - "The probe is broken before the world is"
- I read no other section of code-check.md, code-check-r.md, -shell.md or -spatial.md. This round only enumerates claims, so I wrote no code beyond scratch probes.

## How I measured (all read-only; scratch scripts outside the repo)

- `Rscript research/table-engine/probe_tall_rows.R` and `Rscript research/table-engine/compare_quarto.R 638d1d7`, run as committed. The tree was clean before and after.
- I merged `results_quarto.csv` with `checks_quarto.csv` on stem and recomputed every range, count and population from the merge.
- **An independent completeness check**, which asks a different question from the probe. For each of the 23 comments over 60 characters, I took the text on the id's own page from the id's line down, with page numbers removed and the text squashed the way the probe does. I then found the last 25-character window of the comment that occurs there, giving "how far the comment prints on its page". A kept-whole row cannot continue on the next page, so a reach short of the comment's length means its end was lost. I ran it on every kept-whole run the probe covers, on the three it does not (`q_kable_md_f7_brk_keep_cwoff`, `q_kable_md_brk_keep_cwoff`, `q_kable_md_cut300_brk_keep_cwoff`), and on the 1.8.25 PDFs from 638d1d7.
- **The 1.8.25 PDFs re-checked with the current `check_outputs.R`.** I copied the script, `table.csv` and the 103 PDFs extracted from 638d1d7 into a scratch tree, ran it there, and diffed the result against the current `checks_quarto.csv`.
- **Side-margin overshoot** for each word past the side margins: `x + width` minus the text-block edge.
- **The book's page 33**, rendered at 200 dpi to read the foot.

## Enumeration

| # | claim (file:line) | producer | measured | verdict | token-for-whole? control? |
|---|---|---|---|---|---|
| 1 | table-engine.md:76 Answer, "printed the 9-column table … with every row" | checks `ids_missing` (q_book) | 0 | HOLDS by the id; qualified in the same paragraph ("cuts it off at the page foot") | yes, the id stands for the row; qualified in the same paragraph |
| 2 | :76-77 "the header on every table page" | `header_pages` = `table_pages` | 26 = 26 (book) | HOLDS | page-with-id stands for table page; the 15 continuation-only pages of `q_gt_brk` and 7 of `q_gt_c9_brk` also carry the header (my read) |
| 3 | :77-78 "the hang Quarto 1.8.25 showed with rows kept whole is gone" | results `status` | 5 timeouts at 638d1d7 → 5 ok | HOLDS | — |
| 4 | :78 "13 columns do not fit" | `overflow_words`, `words_overlap` | 92–246 / 50–266 | HOLDS | — |
| 5 | :172 "losing no row"; :174 "with every row and none stacked" | `ids_missing`, `ids_stacked` (q_book) | 0, 0; but 6 of the book's rows print 2–66% short of their comment (199278: 417 of 1,227 squashed characters) | OVER-WIDE (true only by the id; qualified 7 lines later, at :181) | **yes**, the id stands for the row; no control of a different kind |
| 6 | :175 "header repeated on every table page" | `header_pages`/`table_pages` | 26/26 | HOLDS | see #2 |
| 7 | :175-176 "both cross-references resolved and the list of tables" | `xref_ok`, `in_lot` (q_book) | TRUE, TRUE | HOLDS | — |
| 8 | :179 "the book format's own list comes out titled but empty" | `in_lot` (q_book_lotq) + text | FALSE; "List of Tables" on p. 5 with nothing under it | HOLDS | — |
| 9 | :180 "prints on A4" | `pdf_pagesize` | 595.3 × 841.9 pt | HOLDS | — |
| 10 | :181-182 "kept whole … never prints the rest; with rows allowed to split, nothing is lost" | `words_below`; probe | below 0 in all 36 split runs; twins print every foot-row ending (I checked the probe's twin misses by hand: each continues past a page break) | HOLDS | words_below=0 stands for "nothing lost"; the twin control backs it for the foot rows |
| 11 | :187-188 "#36 carries the three defects" | — | not a measurement | n/a | — |
| 12 | :199 "2.5–4.8 s to Typst" | results `render_s`, 108 ok grid rows | 2.5–4.8 | HOLDS | — |
| 13 | :199 "3.6–4.3 s to HTML" | `render_s`, 8 html rows | 3.6–4.3 | HOLDS | — |
| 14 | :200 "two kableExtra renders failed in 1.4 s" | results | 1.4, 1.4, error | HOLDS | — |
| 15 | :201 "control … 0.9–1 s" | control rows | 0.9–1.0 (7 rows) | HOLDS | — |
| 16 | :203 "All 110 of its Typst runs" | results grid typst rows | 110 (108 ok + 2 kableExtra) | HOLDS | — |
| 17 | :210 "the same file in 1.8.25 and 1.10.19" (also run_quarto.R:27) | source read | not re-read this round; unchanged since round 1 | HOLDS (as recorded) | — |
| 18 | :218-219 the grid's three sizes × two truncations | stems | 3 paths × 2 × 3 × 3 × 2 = 108 + 2 | HOLDS | — |
| 19 | Table row 1 (unbreakable, 13 col, 9 pt): ok 3.7–4.3 s, 3 pp, 0, 112–114, 1 page, 0, 1,023–1,994, 38–124, 1,018–2,134 | merge, 6 stems | 3.7–4.3; 3; 0; 112–114; hp 1; 0; 1,023–1,994; 38–124; 1,018–2,134 | HOLDS, every cell | — |
| 20 | Table row 2 gt brk 13 col: 4.6, 51, 0, 0, yes, 37, 0, 134, 50 | q_gt_brk(+cwoff) | identical | HOLDS | "words past margin" is `overflow_words` (134), not `overflow_table_words` (129); consistent with the column name |
| 21 | Table row 3 gt brk keep 13: 4.6, 37, …, 0, 104, 93, 50 | q_gt_brk_keep | identical | HOLDS | — |
| 22 | Table row 4 kable_html brk keep 13: 4.1–4.3, 37, 0, 104, 177, 266 | 2 stems | identical | HOLDS | — |
| 23 | Table row 5 kable_md brk 13: 3.6, 18, …, 2, 0, 192, 2,820 | q_kable_md_brk | identical (hp 18 = tp 18) | HOLDS | — |
| 24 | Table row 6 gt brk 13 7 pt: 4.4–4.8, 35, 24, 0, 19, 10 | 2 stems | identical | HOLDS | — |
| 25 | Table row 7 gt brk keep 7 pt: 4.4–4.5, 30, 0, 101, 17, 10 | 2 stems | identical | HOLDS | — |
| 26 | Table row 8 kable_html (+pipe cwoff) brk keep 7 pt: 3.9–4.2, 30, 101, 25, 24 | 3 stems | identical | HOLDS | — |
| 27 | Table row 9 gt/kh brk 9 col: 3.7–4.0, 33, 0, 0, yes, 23, 0, 5, 0 | 4 stems | identical | HOLDS | — |
| 28 | Table row 10 gt/kh brk keep 9 col: 3.6–4.0, 29, 0, 79, 4, 0 | 4 stems | identical | HOLDS | — |
| 29 | Table row 11 pipe cwoff brk keep 9: 3.5, 29, 0, 79, 4, 0 | 1 stem | identical | HOLDS | — |
| 30 | Table row 12 book: 4.8, 35, 0, 0, yes, 0, 49, 7, 0 | q_book | identical | HOLDS | — |
| 31 | :251-252 "In all 108 grid PDFs and the book the caption was numbered and both cross-references resolved; every PDF with the stand-in outline listed the table" | `caption_num`, `xref_ok`, `in_lot` | 108/108 + book TRUE; `in_lot` FALSE only for q_book_lotq | HOLDS | — |
| 32 | :253-254 "In all 9 HTML pages (8 from the grid, and the book's chapter)" | web rows | 9/9 TRUE (and the 4 juice pages too) | HOLDS | — |
| 33 | :256-257 "`compare_quarto.R` lists what moved … (commit 638d1d7, re-checked with the current checks)" | `compare_quarto.R 638d1d7` | it reads 638d1d7's committed `checks_quarto.csv`, computed with that commit's checks, not a re-check; it prints `overflow_table_words` moving in 20 runs (85→129, 156→237, …) | WRONG (the producer named does not produce the list described) | — |
| 34 | :259-260 "The five 7 pt rows-kept-whole runs that hung now print, with every row present and none split" | compare + checks | 5 timeout→ok; miss 0, split 0 | HOLDS | the id stands for the row; qualified on the same line ("long rows cut off") |
| 35 | :261-263 split counts 19→23, 11→13, 19→20, 11→14, 0→1 | compare (`split_rows`) | identical | HOLDS | — |
| 36 | :264-265 "as long as before … count of pages carrying an id fell by one in four of those runs" | compare (`pages` unmoved; `table_pages` 26→25 ×4) | identical; `header_pages` moved with it, 26→25 ×4 | HOLDS | — |
| 37 | :266 "Nothing else moved but words overprinted, by one word in 20 runs" | compare / re-check | as printed by compare: `overflow_table_words` also moved in 20 runs. With a real re-check: `words_below` also moved, by one word in the same 20 unbreakable runs (1065→1064, 1028→1029, 999→1000, 1119→1120) | WRONG (either way) | — |
| 38 | :267-270 1.8.25 PDFs: 79, 79, 104 below, and 0, 0; "the rows cut off … are not new" | re-check in scratch; my completeness check on the 1.8.25 PDFs | 79, 79, 104, 0, 0; the same 6 rows cut at 9 columns and 13 at 13 columns in 1.8.25 | HOLDS | equal word counts stood for "the same rows"; my per-row check backs it |
| 39 | :274-275 "In all 36 unbreakable runs … (109–114 ids stacked)" | `ids_stacked` | 36 runs, 109–114 | HOLDS | — |
| 40 | :276 "None of the 72 breakable runs misses or stacks a row" | checks | 72; sum miss 0, stack 0 | HOLDS | the id stands for the row (see #5) |
| 41 | :276-277 "header on every table page in every gt and kable_html run" | hp == tp | 72/72 | HOLDS | page-with-id stands for table page; continuation pages checked, see #2 |
| 42 | :278 "(up to 37 rows); kept whole, none of the 36 runs splits a row" | `split_rows` | max 37; 36 keep runs, 0 | HOLDS | — |
| 43 | :279 "On the 1.8.25 page images, a split row's cells carried on in place" | #3's page images | not in repo; recorded in #3 | HOLDS (as recorded) | — |
| 44 | :281-283 "6 rows lose their end at 9 columns, 7 at 7 pt and 13 at 13 columns, three of those 329–350 characters; cut to 300, 9 … at 13 columns" | probe `end_missing`; my completeness check | probe `end_missing` 6/7/13/9; **probe `cut` (twin-confirmed) 5/7/11/9**; completeness check 6/7/13/9 on all paths incl. the 3 unprobed pipe runs; 125175 343, 125403 350, 125253 329 | HOLDS (numbers); its stated producer disagrees (finding 1) | the ending stands for the whole comment, backed by my completeness check. **The twin control backs only 5 of 6 and 11 of 13** |
| 45 | :283-285 probe "finds each comment's ending at the foot of the page it runs off" (also :228 "at each such page's foot") | probe code | `foot_rows()` picks the row by the foot; `ends_found()` searches the whole PDF's text, every page | OVER-WIDE description (the search is not local) | — |
| 46 | :285-286 "Words below … 79–104 in those full-comment runs and 95 in the 13-column runs cut to 300" | `words_below` | 79, 101, 104; 95 | HOLDS | — |
| 47 | :286-287 "Allowed to split, no run prints a word below the page, and every ending the probe can test is there" | `words_below`; probe twins | 0 in 36; "can test" is defined by the twin finding the ending, so the second half is true by construction | HOLDS, but circular (finding 1) | — |
| 48 | :287-288 "Cut to 300 at 9 columns or at 7 pt, no row is that tall" | `words_below` | 0 in all 8 such keep runs | HOLDS | — |
| 49 | :291-292 "92–246 words past it and 50–266 overprinted in the breakable gt and kable_html runs" | `overflow_words`, `words_overlap`, 8 stems (×cwoff) | 92–246, 50–266 | HOLDS | — |
| 50 | :297-300 "4 words with rows kept whole, up to 12 pt (gt) or 32 pt (kable_html), and a fifth … up to 16 pt and 38 pt; cut to 300, 3 words" | `overflow_words` + my overshoot measure | 4 (12 / 32 pt), 5 (16 / 38 pt, "chris_culvert_id:"), 3 | HOLDS | — |
| 51 | :300-301 pipe table at default widths "152–188 words past the margin and 666–1,852 overprinted" | 4 breakable kable_md c9 stems | 152–188, 666–1,852 | HOLDS for the breakable runs, which the bullet is about (the unbreakable `q_kable_md_c9` has 124 / 2,045) | — |
| 52 | :304 "the 1,495-character comment gets 85% of the width" | #3 archive review: 1496/1754 dashes | 85.3% | HOLDS (knitr pipe output, unchanged) | — |
| 53 | :306 "On 1.8.25, 5 of the 6 full-comment runs hung" | results at 638d1d7 | 5 timeouts; `q_kable_md_f7_brk_keep` ok | HOLDS | — |
| 54 | :308-309 "all six print in 30 pages, or 15 for the pipe table … the five … losing the ends of 7 rows" | pages; completeness check | 30×5, 15; the probe tests 2 of the 5, but the `_cwoff` text is identical to its twin and my check gives 7 for `q_kable_md_f7_brk_keep_cwoff` | HOLDS | — |
| 55 | :310-311 "4.1 s … 0.5 s, 0.6 s without the rule" | `probe_typst_hang.R` output, recorded in findings.md | not re-run (it renders) | HOLDS (as recorded) | — |
| 56 | :316-318 book "35 pages … header on all 26 … no row split … no word overprinted … 6 long rows … (49 words below …)" | checks; completeness check | 35, 26/26, 0, 0, 49; 6 cut (probe `cut` lists 5; 204365 is in `probe_misses`) | HOLDS (6), but the probe's control backs 5 | yes; my completeness check backs it |
| 57 | :318-319 "199278 stops at 'Roughly 150m down-' on page 33, … 125179 at 'Abundant large woody' on page 24" | text + page image | p. 24 ends "Abun- dant large woody"; p. 33's text ends "150m", and "down-" is on the 200 dpi image, cut by the paper's edge | HOLDS | — |
| 58 | :319 "page images (5, 7, 10 and 33)" | findings.md (p. 5, 10), round 2 (p. 33) | p. 7 is LoT text only | HOLDS (as recorded) | — |
| 59 | :328 "The text block is 17 pt narrower than letter's" | arithmetic | A4 − 2×3 cm = 425.2 pt; letter − 2×30 mm = 441.9 pt; 16.7 pt | HOLDS | — |
| 60 | :329-330 "The book's 7 words past the margin are the grid's unbreakable words, run 11–34 pt past" | my overshoot measure | book: Weyrhauser 33.8, forspawn- 25.8, 16603287) 25.8, 16603267) 23.8, salmonids. 14.8, salmonids 10.8, (40-120mm 21.8; 9-col grid runs: only Weyrhauser, forspawn-, salmonids., (40-120mm (+ chris_culvert_id: when split) | 11–34 HOLDS; "are the grid's" OVER-WIDE (4 of 7) | — |
| 61 | :345-350 "Every gt and kable_html run in the grid logged it, and so did the four 1.8.25 runs that timed out" | `message` | 72/72 "juice failed"; 4 timeout rows at 638d1d7 carry the lockfile error | HOLDS | — |
| 62 | :352-353 "on a table longer than 64 KiB … drops the text before byte 65,536" | findings.md:86, hand trace "in scratch" | no committed producer | UNSUPPORTED | — |
| 63 | :355 "q_kable_html_c9_brk_keep_juice: one page, all 120 rows missing" | checks/results | pages 1, ids_missing 120 | HOLDS | — |
| 64 | :356-358 gt juice: "one row missing at 9 columns, 10 past and 10 overprinted against 4 and none; 316–362 … against 38" | checks | 1; 10/10 vs 4/0; 316, 362 vs 38 | HOLDS | — |
| 65 | :358-359 "A 5,000-character cell across byte 65,536 reproduces it in a one-column table; a 2,000-character cell does not" | findings.md:88, hand trace in scratch | no committed producer; not in the header's Produced by | UNSUPPORTED | — |
| 66 | :664-667 Limits: two Quartos; 1.11 not tested; the 7 pt hang not reduced, gone on 0.15.1 | results versions | 1.8.25 / 1.10.19 | HOLDS | — |
| 67 | :668-669 Limits: juice fails in the grid, `_juice` the exception; the book on A4 | `message`, page size | as stated | HOLDS | — |
| 68 | :670-672 Limits: probe "looks for a lost ending only in the row at the foot of a page with text below the margin" | probe code | `foot_rows()` | HOLDS | — |
| 69 | :673-674 Limits: "page images were read for the base runs and the 9-column runs on 1.8.25, and for the book on 1.10.19" | findings/archive | recorded | HOLDS (as recorded) | — |
| 70 | run_book.R:4-6 "split and overprinted no row, with 3 or 4 unbreakable words past the right margin; its long rows run off the page foot" | checks kh c9 keep (full / cut300) | split 0, overlap 0, 4 / 3 past; 6 rows cut | HOLDS | — |
| 71 | run_quarto.R:24-28 kableExtra refused, so "every Typst variant would fail the same way" | results | 2/2 error | HOLDS | — |
| 72 | run_quarto.R:34-36 juice "cuts text out of a long cell at 64 KiB … and Quarto drops the whole table" | `q_kable_html_c9_brk_keep_juice` (the table is dropped); 64 KiB from the hand trace | the drop HOLDS; "at 64 KiB" UNSUPPORTED by committed code (same as #62) | — |
| 73 | check_outputs.R:30-36 `words_below` "also counts a kept-whole row that only spills into the margin and is printed in full" | probe/completeness | foot rows 57696, 125247, 197485 at 9 columns print in full on pages with words below | HOLDS | — |
| 74 | check_outputs.R:39-41 "9 columns carry 17 of the 26 tokens, one above the 60% bar" | `tokens_of()` | 26, 17, bar 16 | HOLDS | — |
| 75 | probe_tall_rows.R:11-12 "a row that tall ends in lines holding only its comment" | completeness check | consistent: no false "found" among foot rows | HOLDS | — |
| 76 | probe_tall_rows.R:12-15 "an end the twin also misses is the probe's miss, not the run's (a word hyphenated across a repeated header breaks the match)" | probe output + completeness check | the parenthesis is right about the twin; the conclusion is wrong in **all 7 instances**: each `probe_misses` row is cut in the run (204365: 380 of 593 on its page in gt/kh c9 keep, 428/593 in the book; 125179 372/446 in md c9 keep cwoff; 125403 228/288 and 197485 248/352 at 13 columns) | WRONG | see "The twin control" below |
| 77 | probe_tall_rows.R:15 "the 9-column letter run stands in for the control" (book) | — | design statement | n/a | — |

## The twin control (task 3)

**Same question or different?** It is the same predicate as the test: is the unique ending of 20+ characters a substring of the whole PDF's text, read line by line? It is applied to a different PDF, the split twin.

**Can it disagree with the test?** Yes, and it does. In `q_gt_c9_brk_keep`, row 125179 reads run FALSE and twin TRUE, as do 57690, 57681, 198692 and 199278. So it does not agree by construction, as round 3's version did.

**What it can and cannot tell.** It shows that the predicate can find a given ending in a PDF where that ending printed whole. That is a positive control for findability, and round 3's mark-word predicate lacked one. It has two blind spots:

1. **It cannot catch a false "found" in the run.** When the run finds an ending, the twin is not consulted, and nothing ties the found ending to the row's own page.
   - None occurs in these PDFs: every foot row the run reads as found prints in full on its page by the completeness check.
2. **Its own failure mode is one the run cannot have.** In the twin, a split row's ending can straddle a page break under the repeated header. In the kept-whole run, the row has no page break to straddle.
   - So a twin miss carries no information about the run.
   - The script reads a twin miss as "the probe's miss, not the run's", and that reading is wrong for every row it was applied to.
   - Example: in `q_gt_c9_brk`, 204365's text runs "…alleviate some of the fish" at the foot of page 32, and "passage issues." comes after the repeated header on page 33. In `q_gt_c9_brk_keep`, the same row prints to "…Coho juveniles were observed" on page 28, and page 29 is the prose after the table. Its end is lost.
   - The same holds for 125179 in `q_kable_md_c9_brk_cwoff` ("suit-" / header / "able for spawning.") and 125403 in `q_gt_brk` ("not a" / header / "priority.").

## Results table, cell by cell (task 4)

All 12 rows × 10 columns match the merge of `results_quarto.csv` and `checks_quarto.csv` (claims 19–30).

- Row 1's ranges are taken over the 6 full-comment unbreakable 13-column 9 pt stems. Its range excludes `_juice`, which is correct.
- "words past margin" is `overflow_words` throughout.
- "rows missing" and "header on every table page" are the id-based columns; see #5 and #2.

## Findings

- **[severity: fragile]** research/table-engine/probe_tall_rows.R:12-15 and :72-73 (`cut` / `probe_misses`), with research/table-engine.md:283-287, :316-318 and planning/active/findings.md:117.
  - The probe's rule "an end the twin also misses is the probe's miss, not the run's" mislabels real cuts as probe misses in all 7 instances:
    - 204365 in `q_gt_c9_brk_keep`, `q_kable_html_c9_brk_keep` and `q_book`;
    - 125179 in `q_kable_md_c9_brk_keep_cwoff`;
    - 125403 and 197485 in `q_gt_brk_keep` and `q_kable_html_brk_keep`.
  - Each row is cut in the run (the completeness check above, and round 3's manual reading). The twin missed only because its ending straddles a page break under the repeated header, a layout the kept-whole run does not have.
  - As a result, the probe's control-backed `cut` column reads 5 at 9 columns, 11 at 13 columns and 5 in the book. The write-up correctly says 6, 13 and 6, and cites the probe "and in the run's twin … as a control" for them.
    - So the write-up's numbers are right.
    - Its named producer, read by its own rule, says otherwise.
    - Someone who re-runs it must reconcile 5 with 6.
  - Related wording problems:
    - "every ending the probe can test is there" (:286-287) is true by construction, because "can test" is defined as "the twin finds it".
    - :228 and :284 say the probe looks "at the foot of the page". `ends_found()` searches the whole PDF; only the choice of row is tied to the foot.
  - Suggested direction: drop the "probe's miss" reading and report `end_missing` as the count. Or replace the twin control with a check that asks a different question, such as how far the comment prints on its own page, which can tell a cut from a straddled break. Then state the 6, 13 and 6 against that.
  - **Rule:** code-check.md "Verification that reads its own output" (a check's detect and explain steps must use the same predicate; here the explain step reads a failure mode only the control has) ; code-check.md "A proxy is not the property" (a twin miss stands in for "the probe cannot find this ending in the run")
  - **Inside round 3's fix?** yes

- **[severity: fragile]** research/table-engine.md:256-257 and :266 ("`compare_quarto.R` lists what moved … (commit 638d1d7, re-checked with the current checks)"; "Nothing else moved but words overprinted, by one word in 20 runs").
  - **As cited**, `Rscript research/table-engine/compare_quarto.R 638d1d7` compares against 638d1d7's committed `checks_quarto.csv`. Those values were computed with that commit's checks and were never re-checked. The command prints `overflow_table_words` moving in 20 runs (85→129, 156→237, 149→237, …), a definition change from round 2, alongside the rest.
  - **When the 1.8.25 PDFs are actually re-checked** with the current `check_outputs.R` (in a scratch copy), `overflow_table_words` does not move. `words_below`, however, moves by one word in the same 20 unbreakable runs (`q_gt` 1065→1064, `q_gt_c9` 1028→1029, `q_kable_html_c9` 999→1000, `q_kable_html_f7` 1119→1120, …).
  - `compare_quarto.R` cannot show that, because `words_below` did not exist at 638d1d7.
  - So the sentence is wrong under both readings, and the producer it names does not produce the comparison it describes. No conclusion changes.
  - **Rule:** code-check.md "One fact derived twice" (two sides from different producers: the old side from 638d1d7's checks, the new side from today's) ; code-check.md "A guard's scope, escape hatches, and remedies" ("nothing else" is a quantifier to check)
  - **Inside round 3's fix?** no

- **[severity: fragile]** research/table-engine.md:352-353 and :358-359 (with research/table-engine/run_quarto.R:34-35).
  - These sentences state two results:
    - juice "drops the text before byte 65,536";
    - "A 5,000-character cell across byte 65,536 reproduces it in a one-column table; a 2,000-character cell does not".
  - Their only producer is a hand trace "in scratch" (planning/active/findings.md:84-88). No script in `research/table-engine/` produces them, and the header's Produced by does not list one.
  - The drop itself is backed by `q_kable_html_c9_brk_keep_juice` (1 page, 120 ids missing). The byte boundary and the minimal case are not.
  - **Rule:** code-check.md "Verification that reads its own output" (re-derive each published number from the artifact it names) ; planning.md "The header is the provenance" (never a number without its producer)
  - **Inside round 3's fix?** no

- **[severity: fragile]** research/table-engine.md:329-330, "The book's 7 words past the margin are the grid's unbreakable words".
  - Only 4 of the 7 also cross the margin in any 9-column grid run: "Weyrhauser", "forspawn-", "salmonids." and "(40-120mm".
  - The other three cross it only in the book's text block, which is 17 pt narrower: "16603287)", "16603267)" and the second "salmonids".
  - The 11–34 pt range holds.
  - **Rule:** code-check.md "The probe is broken before the world is" (narrow a claim rather than widen it over an unenumerated population)
  - **Inside round 3's fix?** no

- **[severity: fragile]** research/table-engine.md:172 and :174, "losing no row" and "with every row and none stacked", in the section's bold opening.
  - Both claims are true by the id (`ids_missing` 0). In the book they describe, 6 rows print only part of their comment, 199278 just 417 of 1,227 squashed characters, and the rest is on no page.
  - The qualifier comes at :181. Round 3 judged these true only by the id definition and did not flag them. They are the named mechanism (an id stands for the row) in the headline.
  - Suggested fix: "every row's id" or "no row dropped", or fold :181's caveat into :172.
  - **Rule:** code-check.md "A proxy is not the property"
  - **Inside round 3's fix?** no

planning/active/review-round4.md
