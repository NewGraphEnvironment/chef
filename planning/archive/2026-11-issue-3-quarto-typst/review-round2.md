# Code-check round 2: #3 Quarto/Typst research (diff 9397033..4da2cdb)

## Checklist read

- **code-check.md**: the prose of all 14 H3s under `## Mechanisms`, without the `|` table rows (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Not read: 24.
- **code-check-r.md**: Read-back shape must match write-back shape; `sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent; Rscript reads a script as it runs, so never edit a script while a run of it is in flight; One very long table cell hangs paged.js, and it presents as a Chrome timeout. Not read: 117.
- **code-check-shell.md**: none read, because the diff has no shell code. Not read: 71.
- **code-check-spatial.md**: none read, because the diff has no spatial code. Not read: 94.

## Probes run (read-only, or writing only to the scratchpad)

- **checks.csv and results.csv** are unchanged from 9397033 (`git diff --stat` is empty).
- **checks_quarto.csv** is in radix order, for both its typst and its web rows. Its 9 web rows all read caption_num and xref_ok TRUE.
- **results_quarto.csv** now has 0 `NA` messages. It holds 110 grid Typst rows (103 ok, 5 timeout, 2 kableExtra errors) and 112 Typst rows in all. The q_book rows match the fixed run_book.R (kable_html, ncol 9, rowkeep TRUE).
- **Clean render times** are 2.2–4.3 s for Typst and 3.5–4.7 s for HTML, which matches the fixed sentence.
- **Re-checked against the CSVs, all hold**: every value in the summary table; 36 unbreakable runs, all stacked (112 and 114); 67 breakable runs with 0 stacked, 63 with 0 missing and 4 wrapped; a header on every table page in every gt and `kable_html` run; at most 37 split rows, and 0 with rows kept whole; all 5 timeouts at 7 pt with full comments and rows kept whole; caption, cross-references and List of Tables TRUE on all 103 PDFs.
- **probe_typst_columns.R** ran from the repo root in 4.9 s and wrote nothing to the repo. It reproduces base.pdf at 177 and auto.pdf at 1,853 words past the margin. A copy that kept its work directory (in the scratchpad) was used to inspect auto.pdf.
- **The 9-column overflow distances** were measured with pdftools on all 24 `*c9_brk*` PDFs.
- **The round-1 message fix was applied in both writers**, run_quarto.R and run_book.R. The existing CSV was repaired too.

## Findings

- **[severity: bug]** research/table-engine.md:209-211, with research/table-engine/probe_typst_columns.R:5-10. The claim is: "put 1,853 words past the margin (`probe_typst_columns.R`). So the table's narrowest layout is wider than the page". The probe does not measure that.
  - **What auto.pdf shows.** All 1,853 overflowing words start at or right of the right margin (x ≥ 527 pt), and none starts inside it. The comment column begins at x = 532, one hyphenated syllable per line ("Coho", "fry", "iden-", "ti-", "fied", ...). The other 12 columns all end inside the text block, with their headers hyphenated ("habi-tat value desc"). No word of theirs is past either margin.
  - **Why.** Typst gives a `1fr` column whatever is left after the `auto` columns. When the auto columns' natural (unwrapped) widths exceed the space, it shrinks them to fit and the `fr` column gets zero.
  - **So the probe shows something weaker.** 1,853 is the number of comment fragments set in a zero-width column. It shows the 12 columns at their natural width are wider than the block, which is trivially true. It does not show that the narrowest layout, each column at its longest unbreakable piece, is wider than the page. The 12 columns did fit inside the margins in auto.pdf, with 68 overprinted words.
  - **What is affected.** The probe's header comment ("the other 12 columns alone leave it no room: the table's narrowest layout is wider than the page") makes the same inference. So does the write-up's link to #1's inferred cause of the pagedown hang. The conclusion may still be true, but nothing committed supports it.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/table-engine.md:6. The header says the Quarto runs took place "2026-11-13 05:14–05:50 UTC". The fix commit re-ran run_book.R: the q_book rows in results_quarto.csv carry run_utc 06:04:07Z and 06:04:08Z, and out/web/q_book.html was written at 06:04:07 UTC. checks_quarto.csv was regenerated after that, since it was committed at 06:05 UTC. The committed data spans 05:14–06:04 UTC. The same "Produced by" line also leaves out probe_typst_columns.R, now the only producer of the 1,853 figure.
  - **Rule:** none

- **[severity: bug]** research/table-engine.md:213-215. Two quantifiers in the 9-column paragraph do not hold over their rows.
  - **"With rows allowed to split there are 5"** holds only with full comments. The 4 cut300 split runs at 9 columns (`q_gt_cut300_c9_brk`, `q_kable_html_cut300_c9_brk`, and the `_cwoff` of each) have 3 words past the margin, the same as with rows kept whole. In "3 or 4 words" the kept-whole count covers both truncations, but the split count does not.
  - **"At 9 columns it fits"** is unscoped, and it fails for the pipe table at its default widths. In `q_kable_md_c9_brk`, `_c9_brk_keep`, `_cut300_c9_brk` and `_cut300_c9_brk_keep`, 152–188 words are past the margin (checks_quarto.csv): the id column and its header sit 14–27 pt left of the left margin. 666–1,852 words overprint, and the header is found on 0–1 of 16–17 table pages. The 12 pt and 32 pt parentheticals name gt and `kable_html`, but "it fits" is not scoped to them. The next bullet covers pipe-table widths only for "the other columns overprint".
  - **Rule:** none

- **[severity: fragile]** research/table-engine.md:221-222: "Compiling the kept `.typ` with `quarto typst compile` alone also ran past 120 s, so the hang is in Typst, not in Quarto or knitr". This rests on a hand-run compile that no committed script or log reproduces. It exists only in planning/active/findings.md:86. Round 1 found the same gap for the 1,853 figure, and it was fixed by committing a probe. This claim carries the "hang is in Typst" conclusion, and will be the first thing to re-test on Quarto 1.9.
  - **Rule:** none
