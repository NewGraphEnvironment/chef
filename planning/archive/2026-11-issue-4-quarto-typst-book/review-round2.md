# Code-check round 2: #4 branch (a14b181...c82f30b)

## Checklist read

- **code-check.md**: I read the prose of all 14 H3s under `## Mechanisms`, skipping the table rows. I did not read the other 24 H3s: 14 under Rules that stand alone, 6 under Security, 4 under Spreadsheets and PDFs.
- **code-check-r.md**: I read 14 sections:
  - "Read-back shape must match write-back shape"
  - "Moving prose into a code chunk hides it from tools that scan the document"
  - "`on.exit()` at a script's top level never fires"
  - "`$` on a list partial-matches, so a longer sibling key answers for a missing one"
  - "`paste()` with a zero-length argument returns length ONE, not zero"
  - "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"
  - "`data.frame()` recycles a scalar against a zero-length column"
  - "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"
  - "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"
  - "`sub()` takes one replacement, not one per element"
  - "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one"
  - "`clusterApply()` returns `NULL` for no tasks, not an empty list", "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`" and "`trace(exit =)` also fires when the function raises, and `returnValue()` then has no value" (these three were printed next to the ones above; they do not apply)

  I did not read the other 108.
- **code-check-shell.md**: I read none of its sections, because the diff has no shell code. 72 not read.
- **code-check-spatial.md**: I read none of its sections, because the diff has no spatial code. 94 not read.

## How I verified

All of this was read-only and run in the working tree:
- I joined `results_quarto.csv` and `checks_quarto.csv` in Rscript.
- I ran `compare_quarto.R 638d1d7`, which only reads.
- I read the committed PDFs with `pdftools::pdf_data()` and `pdf_pagesize()`. I rendered one page to a PNG in the session scratchpad, not in the repo.
- I grepped the kept `out/typst/q_book*.typ`.

These held up against the CSVs:
- every row of the results table;
- 108 grid PDFs, 110 Typst runs, 72 breakable runs and 36 unbreakable;
- 109–114 ids stacked;
- 92–246 words past the margin and 50–266 overprinted;
- 152–188 words past the margin and 666–1,852 overprinted for the pipe table;
- 2.5–4.8 s, 3.6–4.3 s and 0.9–1 s, and the kableExtra renders at 1.4 s;
- `words_overlap` moving by one word in exactly 20 runs;
- the split-row moves (19 -> 23, 11 -> 13, 19 -> 20, 11 -> 14, 0 -> 1);
- the four 1.8.25 timeout rows carrying the `deno.lock` message (round 1's finding 4 fix);
- the juice twins (1 row missing, 10/10 against 4/0, 316–362 against 38);
- `list-of-table-title` at `q_book_lotq.typ:394`;
- A4 for the book (595 x 842 pt) and letter for the grid;
- 72 of 72 grid gt and `kable_html` Typst rows logging "juice failed".

The R changes are sound for the inputs they meet:
- `cols_printed()` does not match `_cut300` or `_cwoff`.
- `compare_quarto.R` gates `system2` on its status attribute.
- `run_quarto.R` adds the juice suffix after the `only=` filter.
- `run_book.R`'s `on.exit` is inside a function.

## Findings

- **[severity: bug]** research/table-engine.md:171-176, 249, 262-266, 286-287, 292-294 and the answer at 75-77 (with planning/active/findings.md:98, 105): rows taller than a page are cut off at the foot of the page in every full-comment, rows-kept-whole run, the book included. So the headline claims are not supported: "prints the long table at 9 columns cleanly", "with every row", "A breakable figure fixes that, with nothing lost", and the hung 7 pt runs "now print, with every row".
  - The book, `q_book.pdf` page 33 (I looked at the page image): row 199278's comment runs down past the page number to the paper edge (word bottoms at 835 of 842 pt). The rest of that 1,495-character comment, from about "Roughly 150m downstream ..." to "chris_culvert_id: 1467202" (about 48 distinct words), is in no page of the PDF. Page 34 opens with the repeated header and row 204365. `q_book_lotq.pdf` is the same.
  - Words printed below the 30 mm bottom margin, not counting page numbers:
    - 70 in the book;
    - 79 in each 9-column full-comment kept-whole grid run (`q_gt_c9_brk_keep`, `_cwoff`, `q_kable_html_c9_brk_keep`, `_cwoff`, `q_kable_md_c9_brk_keep_cwoff`);
    - 100 in the six 7 pt kept-whole runs that 1.8.25 hung on;
    - 104 at 13 columns.
  - In those 9-column runs the comments of rows 113 and 118–120 lose words. The 9-column split runs (`q_gt_c9_brk`, `q_kable_html_c9_brk`) and the 9-column cut-300 kept-whole runs have 0 words below the margin and lose nothing. So the configuration the verdict picks, the book's "best case", is the one that loses text.
  - None of the checks can see it:
    - `ids_missing` counts ids, and the clipped row keeps its id.
    - `overflow_words` tests only the left and right margins.
    - `split_rows` looks for the previous row's words on the next page, and clipped text never gets there.
    - The book's page images that were read (5, 7, 10) do not include page 33.
  - This is the Typst form of the tall row the Limits section already records for pagedown (#13): kept whole, a row taller than a page cannot print in full. The verdict, the criterion "0 rows lost", and #12's answer rest on the clean result.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"
  - **Inside round 1's fix?** no

- **[severity: bug]** research/table-engine.md:253-255 (with planning/active/findings.md:96, 99, and research/table-engine/check_outputs.R:178): the fix to round 1's finding 1 claims two changes from 1.8.25 that come from how the check counts. Neither describes the PDF.
  - "take one table page fewer (25)": `table_pages` is the number of pages that carry an id. The four runs are 33 pages in both 1.8.25 and 1.10.19 (`pages` did not move). In 1.10.19 the table runs from page 1 to page 31, and 6 pages inside that span (17, 20, 26, 28, 29, 30) carry only a split row's continuation. With 23 split rows instead of 19, one more page holds no id. The table takes as many pages as before. findings.md:96 says "span one table page fewer", and the span did not change.
  - "five 9-column split runs count one more word past the margin on a table page (5)": `overflow_words` (all pages) is 5 in all five runs at 638d1d7 and still 5 now. Only `overflow_table_words` moved, 4 -> 5. That column sums `overflow_p[table_pages]`, so it skips the continuation pages. In 1.8.25 the fifth word sat on a page with no id; now it sits on one with an id. No extra word runs past the margin. Section line 278 itself says split runs have "a fifth word" in both versions.
  - The fix restates the column's name as the property. `overflow_table_words` is meant to keep a book's cover and contents out of the count, but it also drops a split row's continuation pages. So in split runs it undercounts, and it moves whenever a split shifts.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "One fact derived twice"
  - **Inside round 1's fix?** yes

- **[severity: fragile]** research/table-engine.md:180: the opening bullet still says the table path is "`kable_html` or gt". The fix to round 1's finding 5 changed the verdict list (line ~343) to "`kable_html`, since gt with its CSS printed worse than without it", but not this bullet. The section now recommends gt in one place and rules it out in another. The same recommendation was written twice and fixed once.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside round 1's fix?** yes

- **[severity: fragile]** research/table-engine.md:277-278: the fix to round 1's finding 2 scoped the kept-whole clause, but left "with rows allowed to split, a fifth word, up to 16 pt and 38 pt" with no comment condition. Read after "(3 words with comments cut to 300)", it covers the cut-300 split runs too. All five of those (`q_gt_cut300_c9_brk`, `_cwoff`, `q_kable_html_cut300_c9_brk`, `_cwoff`, `q_kable_md_cut300_c9_brk_cwoff`) have `overflow_words` = 3, not a fifth word. This is the same dropped condition, one clause over.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside round 1's fix?** yes

- **[severity: fragile]** planning/active/review-round1.md:98: the committed file ends with an absolute local path that names the user's home directory. `planning/` is committed, and the repo is to become public, so personal machine details should stay out. Drop the line. It was the reply's delivery line, not part of the review.
  - **Rule:** none
  - **Inside round 1's fix?** yes (the file was added in c82f30b)
