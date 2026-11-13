# Code check, round 1: branch `1-pick-the-table-engine-render-one-long-ta` against 1868973

## Checklist read

- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms`, skipping table rows (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Also read "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers". Not read: 25 other headings.
- **code-check-r.md**: read "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "Cross-function consistency for label/string normalization", "Regenerated binaries churn git even when nothing changed", "Read-back shape must match write-back shape". Not read: about 116 headings.
- **code-check-spatial.md**: read "bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query". Not read: about 92 headings.
- **code-check-shell.md**: none read (the diff has no shell code). Not read: about 70 headings.

Probes ran in a detached worktree of HEAD under the scratchpad. Their outputs went to the scratchpad. The checkout was not touched apart from this file.

## Findings

- **[severity: bug]** research/table-engine/check_outputs.R:42: the truncation is read from the PDF's name with `grepl("_cut[0-9]+$", stem)`. That pattern matches only when `_cut300` is the **end** of the name. `run_engines.R:58-61` adds `_f9`, `_c9`, `_rowavoid` and `_fixed` after `_cut300`, so every cut-300 diagnostic PDF (`kableExtra_cut300_f9[_rowavoid]`, `kableExtra_cut300_c9`, `kableExtra_cut300_fixed`, `gt_cut300_*`, `flextable_flat_cut300_*`) is checked against the **full** comments. `split_rows` looks for the last two words of the full comment, and 11 of the 120 comments run past 300 characters, so those rows can never count as split. I re-ran the script in a worktree with the pattern unanchored (`sub(".*_cut([0-9]+).*", "\\1", stem)`). The committed `checks.csv` changes: `kableExtra_cut300_fixed.pdf` split_rows goes from 2 to **9**, and `flextable_flat_cut300_c9.pdf` from 8 to 9. The other cut-300 rows stay the same. The research file's "the 300-character runs gave the same verdict in every case" still holds after the fix, but the committed numbers are wrong.
  - **Rule:** code-check.md "One fact derived twice" ; code-check-r.md "Cross-function consistency for label/string normalization"

- **[severity: fragile]** research/table-engine/check_outputs.R:52 (`left_col <- min(id_x, na.rm = TRUE) + 20`): pages are counted as table pages when a crossing id sits within 20 pt of the leftmost id. In the non-row-avoid kableExtra PDFs, the rows after a split row print shifted right, which is the "one column out of place" effect the research describes. Their ids land at x = 107–119 against a leftmost id at 93, so those pages fall out of `table_pages`, `header_pages` and the `split_rows` loop. For `kableExtra_f9.pdf`, ids appear on pages 5–16, which is 12 pages, and page 17 holds table text with no id. The check counts 10. With the tolerance at 30 pt, which still stays inside the first column:

  | PDF | committed table pages / split rows | at 30 pt |
  |---|---|---|
  | kableExtra_f9 | 10 / 5 | 12 / 8 |
  | fpr_kable_noscroll | 10 / 5 | 12 / 8 |
  | kableExtra_c9 | 12 / 2 | 15 / 5 |
  | flextable_flat_c9 | 15 / 9 | 20 / 13 |

  The recommended configuration (`kableExtra_f9_rowavoid`, 13/13, 0 split) does not change. But research/table-engine.md's results table (lines 64, 66, 67, 72) reports "rows split" counts that are about 3–4 too low. Its "header on every table page: yes" was checked on only some of those pages. The undercount makes the configurations without row-avoid look closer to clean than they are.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/table-engine.md:21-25 (repeated in CLAUDE.md, "a wider one hangs `chrome_print()`"): the file says "a table whose narrowest possible layout is wider than the page hangs `chrome_print()` ... This happened with every engine that tried to split such a table across pages. It is the table's width, not the long cell". It also lists this under "each measured here". No run measured a table's narrowest width. The finding is an inference from which configurations hung (13 columns at 12 px hung, while 9 columns, 9 px or a fixed layout printed), and the file's own data cuts against the quantifier:
  - `gt_visible_f9.pdf` is a table the file itself says "runs off the right margin" (53 words past the margin in `checks.csv`). It split across 2 pages with the header on both, and it did not hang.
  - The table's one unbreakable long token is a ~90-character URL in rows 197492/197493, at character 72 of a 159-character comment. Cutting comments to 300 characters keeps it. It is what overflows in `flextable_flat_c9.pdf`: all 26 of its "words past margin" are on page 16, and they are that URL row. So "the table hung with its comments cut to 300 characters" does not separate table width from a long unbreakable cell. The URL survived the cut.

  Width may well be the cause, but the file states as measured a mechanism that was inferred. That mechanism then sets chef's design rule (CLAUDE.md, and the planned width warning in `chf_kable()`). Either measure it (for example, the min-content width of the `<table>` in the `_paged.html`, or a run with that URL row dropped) or reword it as the inference it is, and drop "every engine".
  - **Rule:** none

- **[severity: fragile]** research/table-engine.md:50-51 ("A control print of a trivial page succeeded every time") and planning/active/findings.md ("Control ... ok, 2.8 s, every run"): `results.csv` holds **one** control row (19:47:53Z). `write_row()` (run_engines.R:126-131) replaces earlier rows with the same key, so each invocation's control row overwrote the one before it. The control rows for the invocations that produced the 19:19–19:29 timeouts are gone. "Every time" cannot be checked against the committed data, and the harness destroys that evidence by design. To fix, either key the control row on `run_utc`, or word the claim as the single surviving row.
  - **Rule:** none

- **[severity: fragile]** planning/active/findings.md, "Cross-references and caption numbering: resolve in every printed PDF and every web page": `checks.csv` contradicts this. `caption_num` and `xref_ok` are FALSE for `flextable_flat_c9`, `flextable_flat_cut300_c9` and both flextable `rowavoid_fixed` PDFs, and `caption_num` is FALSE for `gt_visible.pdf` and `gt_visible_cut300.pdf`. The research file has the correct version for flextable. The findings entry was written before those runs and never revised. The same entry's "header repeated on all 10 table pages" for `fpr_kable_noscroll` inherits the undercount above (12 pages).
  - **Rule:** none

- **[severity: security, low; judgment call]** research/table-engine/table.csv rows for crossings 197492/197493, and the committed PDFs that print them (e.g. `out/flextable_flat_c9.pdf` p16): the comments carry a URL to one of the organisation's report sites whose path names a project (`.../<Project>_Fish_Passage/03_<Project>_report_<id>.html`). The data is verbatim public PSCIS text, but the repo's rule is no project names in committed files, ahead of the public flip. If you want to keep it, say so. Otherwise drop those two rows in `make_table.R` (and note that they are the table's only unbreakable long token, which matters for the finding above).
  - **Rule:** none

Checked and not a defect: version string (gt 1.3.0, flextable 0.10.4, kableExtra 1.4.0, pagedown 0.24, bookdown 0.47, DT 0.34.0 match the installed packages); comment lengths 606/734/1,495, 120 x 13; every number in research/table-engine.md's results table matches `results.csv`/`checks.csv` (print times, pages, rows missing, overflow); 38/38 web rows TRUE/TRUE; the List of Tables page exists and is empty in every PDF (`List of Tables ii`, 4 words); the 1 missing row in `kableExtra_fixed.pdf` is real (197398 is absent between 197397 and 197399, not a broken id); `kableExtra_f9.pdf` and `fpr_kable_noscroll.pdf` lay out identically page by page, which supports "font = 9 is read as 9 px"; `unlink(pdf)` only on the paged run; `.Rbuildignore` already excludes `research/`; the bcdata filter uses a precomputed variable.

## Triage (main session)

| # | Finding | Verdict | Fix |
|---|---------|---------|-----|
| 1 | `_cut` regex anchored at end | Real, reproduced | Unanchored, captures the number |
| 2 | id column slack of 20 pt drops shifted continuation pages | Real | 40 pt slack |
| 3 | Width mechanism stated as measured; "every engine" contradicted by gt_visible_f9; 88-character URL token not separated | Real: the comment column's longest token is the URL (88), next 17 | URL comments dropped from the table; full re-run measures width with no long token; wording to follow the data |
| 4 | Control rows overwritten, "every time" unverifiable | Real | Control rows kept, one per invocation |
| 5 | findings.md "every printed PDF" contradicted by checks.csv | Real | Rewritten from the new checks |
| 6 | URL path names a project | Real for a to-be-public repo | Dropped from table.csv; branch is unpushed, so its commits are rebuilt without it |
