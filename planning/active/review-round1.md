# Code-check round 1: #4 branch (a14b181...938dfa0)

## Checklist read

- **code-check.md**: I read the prose of all 14 H3s under `## Mechanisms`. I did not read the other 24 H3s: Rules that stand alone, Security, Spreadsheets and PDFs.
- **code-check-r.md**: I read 8 sections:
  - "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"
  - "Regenerated binaries churn git even when nothing changed"
  - "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"
  - "`paste()` with a zero-length argument returns length ONE, not zero"
  - "One very long table cell hangs paged.js, and it presents as a Chrome timeout"
  - "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete"
  - "`on.exit()` at a script's top level never fires"
  - "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"

  I did not read the other 114.
- **code-check-shell.md**: I read none of its sections, because the diff has no shell code. 72 not read.
- **code-check-spatial.md**: I read none of its sections, because the diff has no spatial code. 94 not read.

## How I verified

I joined `results_quarto.csv` and `checks_quarto.csv` in a read-only Rscript. I ran `compare_quarto.R 638d1d7`, which only reads, and grepped the committed `out/typst/q_book*.typ`. All of this ran in the working tree, and nothing was written.

These numbers in the "Quarto with Typst" section match the CSVs:
- every row of the results table, including the render-time ranges;
- 108 grid PDFs and 110 Typst runs;
- 72 breakable runs and 36 unbreakable;
- 109–114 ids stacked;
- 92–246 words past the margin and 50–266 overprinted;
- six 7 pt runs at 30/15 pages;
- the book's 35 pages, 26/26 header pages and 7 words;
- 74 of 74 gt and `kable_html` Typst rows logging "juice failed";
- `q_kable_html_c9_brk_keep_juice` at 1 page with 120 rows missing;
- 3.6–4.3 s for HTML and 0.9–1 s for the control.

The R code changes look correct:
- `cols_printed()` matches the `_c<n>` column selection in `table-engine.qmd` and `book/results.qmd`.
- In `compare_quarto.R`, `system2` gates on its status attribute.
- In `run_book.R`, the `on.exit` is inside a function, and stems are replaced by prefix.
- In `run_quarto.R`, the juice suffix is added after the `only=` filter.

The committed `.typ` files carry no local paths.

## Findings

- **[severity: bug]** research/table-engine.md:252-253 — "Nothing else moved but words overprinted, by one word in 20 runs" is false against `compare_quarto.R 638d1d7`.
  - `overflow_table_words` moved 4 -> 5 in five runs: `q_gt_c9_brk`, `q_gt_c9_brk_cwoff`, `q_kable_html_c9_brk`, `q_kable_html_c9_brk_cwoff` and `q_kable_md_c9_brk_cwoff`.
  - "The 9-column split runs take one table page fewer" (line 252) covers only the four full-comment gt and `kable_html` runs. `q_kable_md_c9_brk_cwoff` stays at 26 table pages, and all five `cut300_c9_brk` runs stay at 23.
  - The source line in planning/active/findings.md:96 ("everything not listed is unchanged except `words_overlap`") has the same omission.
  - The prose summary dropped rows that the script it cites prints.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/table-engine.md:273-274 — "with rows kept whole, 4 words ... with rows allowed to split, a fifth word" holds only for full comments.
  - All ten `cut300_c9` breakable runs (gt, `kable_html`, pipe with `tbl-colwidths: false`) have `overflow_words` = 3, whether rows are kept whole or split.
  - The text this replaces said "3 or 4 words" and "rows allowed to split and comments in full". The rewrite dropped the condition, so the sentence now makes a claim that is false for half the set it names.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/table-engine.md:306 — "Quarto ignores `lot:` for Typst before 1.11" is contradicted, for a book, by the repo's own artifact.
  - `out/typst/q_book_lotq.typ:394` carries `list-of-table-title: "List of Tables"`, so on 1.10.19 `lot: true` reached orange-book's `book()`. findings.md:113 says so too, and the PDF prints the titled list page.
  - The empty list comes from orange-book's `figure.where(kind: table)` target, not from Quarto ignoring `lot:`.
  - The sentence sits in the book bullet, so a reader takes it as the reason the book has no list.
  - The same 1.8-era wording repeats in `book/index.qmd:5` ("Quarto before 1.11 ignores `lot:` for Typst") and in Limits at line 628 ("1.11, the first with `lot:` for Typst"). The 1.11 changelog entry is about Typst *documents*, which `table-engine.qmd` is. A book is not.
  - **Rule:** none

- **[severity: bug]** planning/active/findings.md:78 — the sentence "whether the 1.8.25 gt runs had their CSS depends on how that install was owned, which can no longer be checked" is contradicted by the committed data.
  - At the re-baseline commit 638d1d7, `results_quarto.csv` records the four 1.8.25 timeout rows (`q_gt_f7_brk_keep`, `_cwoff`, `q_kable_html_f7_brk_keep`, `_cwoff`) with the message `error: Failed writing lockfile Operation not permitted (os error 1) (for '/Applications/RStudio.app/Contents/Resources/app/deno.lock') (E) Running juice failed with exit code: 1`.
  - So juice failed on 1.8.25 too, and the 1.8.25 gt runs printed without their CSS. The 1.8.25 rows only lacked a "juice failed" message on success because the old `render()` kept `message` empty for `ok` runs.
  - This matters for the write-up's 1.8.25 -> 1.10.19 comparison: both runs are like for like on gt styling, and that should be stated rather than left as unknowable.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** research/table-engine.md:334 (with 317 and 322) — the verdict lists "gt once juice works on long tables" as a table path. Every gt measurement behind that recommendation ran unstyled, because juice failed.
  - The only styled-gt runs are the `_juice` rows, and each prints worse than its unstyled twin:

    | run | words past the margin | words overprinted | rows missing |
    |---|---|---|---|
    | `q_gt_c9_brk_keep_juice` | 10 (vs 4) | 10 (vs 0) | 1 |
    | `q_gt_juice` | 362 (vs 38) | 2,041 (vs 1,046) | 0 |
    | `q_gt_cut300_juice` | 316 (vs 38) | 1,772 (vs 1,046) | 0 |

  - The doc reports only "gt's lost one row". It also frames the juice failure as gt merely "losing its styling", while the data shows the styling changes gt's layout for the worse.
  - The sample (all gt runs unstyled) cannot say whether styled gt prints the 9-column table cleanly, so the recommendation is a claim about a set the evidence does not cover.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** planning/active/findings.md:78 — the committed text names a private repo: "<private repo> installs it with `sudo cp -R`".
  - The repo is to become public, and `planning/` is committed. The CLAUDE.md public-text rule bars private repo names.
  - Restate it, for example as "our machine-setup scripts install it with `sudo cp -R`", as task_plan.md already does.
  - **Rule:** none

- **[severity: fragile]** research/table-engine.md:194 — "A grid render took 2.5–4.8 s to Typst". The two kableExtra grid renders (`q_kableExtra`, `q_kableExtra_cut300`, status `error`) took 1.4 s each.
  - The text this replaces said "A clean grid render". Dropping "clean" widens the range claim to runs it excludes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/table-engine.md:262-263 and 634 — "On the page images, a split row's cells carry on in place under the repeated header" and "The page images were read for the base runs and the 9-column runs" are now stated for the 1.10.19 grid.
  - findings.md records 1.10.19 page images only for the book (pages 5, 7 and 10). The only grid page image it records is a 1.8.25 PDF (`q_kable_md_c9_brk_keep`, page 3).
  - Split counts changed on 1.10.19 (19 -> 23 and 11 -> 13/14), so the page-image observations were carried forward from the 1.8.25 run without re-reading them. Either re-read them, or scope these sentences to 1.8.25.
  - **Rule:** none

/Users/airvine/Projects/repo/chef-4/planning/active/review-round1.md
