## Checklist read

Read in /tmp/codecheck.nNeNas/code-check.md: "A proxy is not the property", "Verification that reads its own output", "One fact derived twice", "A guard's scope, escape hatches, and remedies", and "Written data outlives the fix" (the same family). Not read before my own pass: planning/active/review-round*.md.

## Mechanism

Every defect below is a figure or claim taken from one artifact and shown against another. Two probes were re-run after the first browser-fit run (`probe_row_height.R` on 2026-11-21 for #54, `probe_browser_fit.R` on 2026-11-22 for #55), and the shipped CSVs hold the later run. A sentence copied from the earlier prose is then true only of the file's older revision, or only of the pre-#46 caption. The two defects inside round 1's fixes are the same shape: a cause named in a parenthesis with no measurement behind it, and a qualifier dropped from the old text ("here the text block set far too tall").

## Enumeration

About 200 individual figures checked, each against its own artifact. The old file is `git show origin/scaffold:research/table-engine.md`. For the first browser-fit run I used `git show 9d2085a:research/table-engine/results_browser_fit.csv`, since the shipped CSV is the re-run.

- **table-browser-fit.md** (about 55, all of the numbers with a unit or count):
  - First-run CSV: the full 5-typography table (width, whole table, row height, header height, within-1px counts 157/124/0/159/0), the caption 20.8 / 25.6 px, content box 589.25/829.25 and 566.94/895.77 against 589.22/829.22 and 566.92/895.73, 41–44 ms, 28–43 of 157, +62.4/+78.0/+93.6/+153.5, −14.4, table 7 row 5 574.69→586.38, 621.44→633.12 and 633.12→644.81, all3 579.08/566.93/547.01, georgia 579, row 5 of tables 5/6/8 split in every typography, and 905 = 851.05+46.17+8 against 895.77, 679, 861.
  - Re-run CSV: lh16 157 of 160, bs 605.42/623.72 against 528.38/547.01, all3 table 5 still 579, cellrule.
  - `_warn.csv`: all 7 modes, 23 pages, 8 captions, 60 s timeout, `$ is not defined` once per print.
  - `_hang.csv`: all3 cases 1–6 and 8 ok, case 7 timeout.
  - Versions, Chrome 158 and 157, and run times.
  - 55 ms and 96 ms are only in planning/archive findings, not in a CSV. I confirmed 54.6 ms and 96 ms there.
- **table-paged-size.md** (about 45):
  - `results_table_width.csv`: 742–752, 547–600, 14 clean runs at 512–560, 707–709, 587–600, the 29 px margin, and the 18 rows at 0.5–1.0 px.
  - `results_wide_row.csv`: 598/658 px, 5–12 words.
  - `results_breaks.csv`: 288 strings, max difference 0.28 px, 48 codepoints × 6 contexts.
  - `results_markdown_cells.csv`: 51 = 37 + 14, 32 lists, 2 line blocks, 1 cell in 3 rows.
  - `results_row_height.csv`: 726.62, 890.84, 1,404.5, header 112.16, and old 206–299 from commit cb09849.
  - `results_type_scale.csv` and `_web.csv`: the 8 scale rows, and the 545…709 px list against the archive.
  - The 14/17/44-page and 5–10/17–22 pt figures in planning/archive #54 and #46.
- **table-engine.md** (about 25):
  - `results.csv`: 11 control prints at 2.8–3.5 s, 109 rows, truncate-0 against truncate-300 statuses identical in all 24 pairs, and the 3 runs of #10 at 4–5 s.
  - `checks.csv`: the 16-row Results table spot-checked on about 10 rows, 44 of 44 web pages, and 5 of 8 split runs with a missing id.
  - The text of the table is byte-identical to the old file's.
- **table-paged-breaks.md** (about 25):
  - `results_tall_row.csv`: whole table.
  - `results_tall_row_threshold.csv`: 811/835/829.
  - `results_caption_low.csv`: caption lost at 3, 5, 7, 13, A1/A2, D, and page counts for B.
  - `results_page_layout.csv`: 691.6 of 829.2.
  - The "123 pages / 103 rows" figures come only from planning/archive #70, not from a CSV, and they hold there.
- **table-quarto-typst.md** (about 60):
  - All 12 table rows recomputed from `results_quarto.csv` joined to `checks_quarto.csv`: render ranges, pages, stacked, split, below, past margin, overprinted.
  - The 36 / 72 / 36 counts, the 79/101/104/95 words below the page, the 4/5/3 unbreakable words, 152–188 and 666–1,852, 92–246 and 50–266, and the juice rows (316–362 against 38, 10/10 against 4/0).
  - All 129 check rows have caption_num and xref_ok TRUE.
  - 2.5–4.8, 3.6–4.3 and 0.9–1 s, the grid run window, and the 1.8.25 timeouts at 638d1d7 (5 timed out, 4 of them gt or kable_html).
- **Citation repoints** in R/, man/, inst/ and the tests: each of the 14 new pointers lands on a file and section that holds the claim.

Not checked against an artifact:
- the 6/7/13/9 rows-lost counts (`probe_tall_rows.R` output is not in a CSV);
- "4.1 s / 0.5 s" for the once-hung Typst case;
- "hundreds of pages in 30 s";
- the DT 3/0/0 slider counts;
- the 12 px short and 3.5 % short row-height figures (the chef_row column exists only in the browser-fit CSVs);
- the 1,900-character "lost its first part" run.

## Findings

**[severity: fragile]** research/table-browser-fit.md:9 (the "It reads what the row-height probe measured" paragraph). "every row of the 160 matched `probe_row_height.R`'s heights and header heights to 0 px" is true against `results_row_height.csv` at commit cb09849 (2026-11-17), which is the file the first run was compared with. It is false against the file the repo ships. That file was re-run on 2026-11-21 (bf71387, #54), and table-paged-size.md's header names that re-run as the probe's artifact. Joining the first-run default rows to the shipped CSV (same font_px, ncol, reps, row, line height 1.3) gives 34 of 160 rows that differ. All 34 are the 12 px, 13-column wrapped rows, differing by −982 px at most, with header heights up to +140 px. The 9 px rows and the unwrapped 12 px rows still match to 0. Round 2 pinned the browser-fit run ("first run, commit 9d2085a") but not the probe CSV it was compared with, so a reader who checks it gets 34 misses. Say "against `probe_row_height.R` as it stood on 2026-11-17 (commit cb09849)", or restrict the claim to the rows the floor did not change. Partly inside round 2's fix, which added the first-run framing but left the comparison unpinned. **Rule:** "Written data outlives the fix" / "One fact derived twice".

**[severity: bug]** research/table-paged-size.md:49 (Row height) and research/table-browser-fit.md:27 (the caption sentence after the "Browser minus estimate" table). The shipped CSV, the code and the file's own Type scale section disagree about the caption.
- paged-size.md says "The caption beside the first row is set in the browser's initial 16 px (20.8 px a line)", in the present tense.
- browser-fit.md says "The caption beside the first row was 20.8 px in the browser and in the estimate; under a 1.6 line height the browser read 25.6 px."
- Both are the pre-#46 / pre-#51 state. The same file's Type scale section says chef now sets the caption at 9 pt bold, and the re-run CSV (the one shipped) has `browser_caption` and `chef_caption` both 15.6 px in every typography.
- In the first run `chef_caption` was 20.8 in every typography, so "the estimate stayed at 20.8" is also true only there, and it is the reason the sentence was in the file.
- A reader opening `results_browser_fit.csv` finds 15.6, not 20.8 or 25.6.

Date the sentence ("before #46") and give the current 15.6 px (9 pt bold at a 1.3 line height), or drop it from Row height. Not inside either fix. **Rule:** "Written data outlives the fix" / "Verification that reads its own output".

**[severity: fragile]** research/table-paged-size.md:17. "at 11 px the 13-column table printed 14 pages (the type-scale run below, scale B, counted 12 pages with a different row-split estimate)". The cause named for the 12-against-14 difference is not measured.
- `results_type_scale.csv` records the difference it does show: scale B has line_height 1.25, while the #54 control run (planning/archive #54 findings: "The full test table at 11 px: 14 pages") ran on scaffold after #46 with chef's line height of 1.3.
- The probe's split marks "read a little high" under B, but nothing shows that moved the page count.
- A different line height is a measured candidate, and the file names a different, unmeasured one.

State both runs' settings (B: 1.25, #54: 1.3) and drop "row-split estimate", or say the cause is not isolated. Inside round 1's fix (cfa53dd), which added the parenthesis. **Rule:** "A proxy is not the property" (presence is not provenance).

**[severity: fragile]** research/table-paged-breaks.md:31. "A first row too tall for any page, which chef's estimate does not mark, lost the caption and printed nothing after it, with or without the table-moving handler". The old text bounded the measurement: "(here the text block set far too tall)". The evidence is one probe in which `chef.height_paged` was set far too large so the estimate missed, not a general behaviour of an unmarked first row. As written, it reads as what any miss of the estimate produces, and the all3 case in table-browser-fit.md contradicts it: a missed row there hung the layout rather than losing the caption. Restore the condition. Inside round 1's fix (cfa53dd), which wrote this sentence, and the dropped qualifier is the defect. **Rule:** "A guard's scope, escape hatches, and remedies" (the quantifier's scope).

**[severity: fragile]** research/table-browser-fit.md:11 ("A row measured alone is not the row as printed"). The old text said the largest gap was on a page that also held part of a split row, "so the extremes may owe something to that". The rewrite keeps the observation, drops the hedge, and keeps the extremes as the headline ("up to +62 to +154 px (about 8 lines at most)", "down to −14.4 px"). In the shipped re-run CSV, with the same selection (printed rows paged.js did not split, 157 per typography), the maxima are +46.8 px (default) and +76.8 px (cellrule), and the minima are −31.2 px (default) and −38.4 px (cellrule). So the extremes move by roughly 2x between runs, and the "about 8 lines at most" is a first-run property. The conclusion (the margin is needed) stands, but the extremes should carry "first run" and the "may owe something" hedge. Not inside a fix (original transcription). **Rule:** "A guard's scope, escape hatches, and remedies" / "Verification that reads its own output".

**[severity: fragile]** research/table-quarto-typst.md:35 (Results table, "header on every table page" column). The old text said "For these runs the header check reads the header words of the columns printed, not of all 13 (`check_outputs.R`)". The rewrite drops it, so "yes" in the 9-column rows now reads as all 13 headers. `check_outputs.R:89–119` counts a page as having the header when at least 60 % of the printed columns' header tokens sit above the first id. Restore the one-line caveat. Not inside a fix. **Rule:** "A proxy is not the property".

## Fixes of the last two commits

Checked for a new error, not just for removal of the old one.
- Round 1's 1.8.25 juice fix ("the four 1.8.25 runs that timed out, so those gt runs printed without their CSS too") is half-right. Four of the five 1.8.25 timeouts logged the juice failure: 2 gt and 2 `kable_html`, the fifth being the pipe table. "Those gt runs" names only two of the four. No error in the claim itself; wording only.
- "In 5 of the 8 ... runs that split rows" (round 2) checks out against `checks.csv`: 8 runs split rows, 5 have `ids_missing` of at least 1.
- "all eleven (one per invocation) ... 2.8–3.5 s" (round 2) checks out against `results.csv`: 11 control rows, 2.8 to 3.5 s.
- "547–600 px" (round 1) checks out against `results_table_width.csv`: 546.9 to 600.2 over the `ok` rows.
- "the nearest table that printed cleanly was 29 px under the limit" (round 1) checks out: 589.2 − 560.
- "only those six counts were sampled" (round 2) checks out against `results_caption_low.csv`: before = 0, 3, 5, 7, 10, 13, and the lost set is {3, 5, 7, 13}.
- The Quarto 1.10.19 `lot:` rewrite and the 316–362 against 38 figures check out against `results_quarto.csv`.
- Two of the six findings above sit inside round 1's fix: the unmeasured "row-split estimate" parenthesis and the dropped "here the text block set far too tall". One is partly inside round 2: the first-run pin that left the probe CSV unpinned. The other three are not inside either fix.
