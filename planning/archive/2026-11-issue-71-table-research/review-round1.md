## Checklist read

Headings of code-check.md (mechanisms: "A proxy is not the property", "Verification that reads its own output", "One fact derived twice", "A guard's scope, escape hatches, and remedies") and the agent-operations rule "Treat every, each, all N ... as words to check", from the global instructions. Read in full: the old `research/table-engine.md` (origin/scaffold, 1,098 lines) and all five new research files; the diff of CLAUDE.md, R/, man/, tests, research/README.md and the two probe scripts. Ran `research_check.sh` (all five table files OK; research/README.md "undated" is a pre-existing FLAG on an index file). Checked the paths cited (archive dirs, out/typst, out/type_scale, out/browser_fit, results_page_layout_464956b.csv, commits 9d2085a, 638d1d7, 464956b) with ls and git cat-file: all exist. R/man/test changes are comment-only and man/*.Rd match the roxygen edits. Public hygiene grep (hosts, paths, private repos, client names): clean; `rstudio/DT#1184` and `NewGraphEnvironment/DT` are backticked and public.

## Findings

- **[severity: bug]** research/table-quarto-typst.md:71 ("Every gt and `kable_html` run in the grid logged it, and so did the 1.8.25 runs"). Old line 377-378 said "the four 1.8.25 runs that timed out" logged the juice failure. The new text widens that to all the 1.8.25 runs, and uses it to say "the comparison is like for like". Only four runs are evidenced. **Rule:** agent-operations, "every/each/all" quantifiers, and "A proxy is not the property". Fix: restore "the four 1.8.25 runs that timed out".

- **[severity: fragile]** inst/chf_kable/chf_kable.css:2, :15, :23 and inst/chf_kable/chf_kable.js:9, :178, plus dev/dev.R:29. These still cite `research/table-engine.md` for things that moved: a row split losing cells (now table-paged-breaks.md), the 2.5 em floor of #50 (table-paged-size.md), a split row starting a page (table-paged-breaks.md), the #34 move-whole handler (table-paged-breaks.md), and the estimate (table-paged-size.md). The task repointed R/ and man/ but not inst/, which ships in the package, so the pointer leads to a file that no longer holds the thing. dev/dev.R:29 (engine choice) is still correct. **Rule:** none (dangling pointer; the same class of defect the repoint was meant to close, "One fact derived twice").

- **[severity: fragile]** research/table-paged-breaks.md:27 ("a row it missed under another font hung the layout, and since #48 the browser's measure marks it"). The old file states the `all3` table 7 row 5 hang (a row the estimate missed) and, separately, that the shipped handler adds `chf-kable-split` to a row within three lines. It never says the handler was run on that row, and the post-#46 re-run only says the `all3` layout "finishes". The new sentence joins the two into a measured-looking fix of that specific row. Old line 1026-1027 says it only for a first row too tall for any page. **Rule:** "Verification that reads its own output" (an inference stated as a result).

- **[severity: fragile]** research/table-paged-size.md:29 ("The browser-side measure in table-browser-fit.md covers a font or line height other than the reports'"). The old file records that under `all3` table 5 is still too wide in the browser after the re-run (579 against 567) and lists rules the handler does not see (table-browser-fit.md:55). "Covers" is stronger than the evidence. **Rule:** quantifier/claim strength. Suggest "measures under".

- **[severity: fragile]** Dropped findings (all minor, none held in an archive README by pointer):
  - old 1024-1027: a row 1 too tall for any page that chef's estimate does not mark lost the caption "and the report printed nothing after that row with or without the handler"; the new breaks.md:27 keeps only "breaks in place below the caption (#40)".
  - old 461: table 7's row 5 printed one line taller than measured (574.69 to 586.38 px) under default, georgia and A4; the one printed-taller example near the limit.
  - old 786: "a spot check through pandoc 3.6.3 (RStudio's) matched", which bounds the #26 result to pandoc 3.9.0.2 only; new size.md:33 names only 3.9.0.2.
  - old 910: in a Quarto knit `chf_dt()` stops, as `chf_caption()` does (new engine.md:89 lists only the unnumbered-caption cases).
  - old 653-654: under scale B the last pages printed every column but the comment one or two characters wide, and A and B split marks read a little high (the evidence behind the floor of #50).
  - old 391-392: gt with juice's CSS had 316-362 words past the margin in the unbreakable runs against 38.
  - old 366: `lot: true` does reach the book format (the list is empty because of what it collects).
  - old 255-256: a shorter kept-whole row can spill into the margin (the words-below-the-page check).
  - old 649: the 9-column cut needs 395 to 514 px.
  - old 1066-1068: the probe's offscreen boxes sit in the body and read a right-hand page, unlike the shipped handler.
  - Also the old "The owner chose the floor on every column" (old 668-669) is gone (the choice is not attributed in size.md:17). **Rule:** none (dropped finding).

- **[severity: fragile]** research/table-paged-size.md:15. "The nearest clean table was 29 px under the limit" follows the sentence about 587-600 px whole tables, so it reads as a statement about those tables; it is about the header-plus-widest-row figure in the table above (560 against 589). Carried from the old order, but now beside different text. **Rule:** "A proxy is not the property" (the two widths are different measures).

## Not defects, checked

Counts, ranges and tables in the engine, size, breaks, browser-fit and Typst files match the old text, including the results tables, the +62 to +154 px range (old +78.0, +93.6, +153.5, +62.4), 5 of 8 runs, eleven `run_engines.R` invocations, 44 against 14 pages, 811/835/829 px, and the 288 strings. "Wrong three times" in breaks.md:62 matches CLAUDE.md's "three readings", though old line 607 said "twice" for the rounds. Cited section names ("Type scale", "A row taller than a page", "HTML tables and juice") exist. Old text carried 109-114 stacked ids against 112-114 in its own table; unchanged.
