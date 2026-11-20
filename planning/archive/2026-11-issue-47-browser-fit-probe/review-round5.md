# Code-check round 5 (enumeration) — #47 branch, commit b9e748d and #48's patch

## Checklist read

- code-check.md `## Mechanisms`: I read the prose of all fourteen H3s and skipped the `|` rows. They are: A guard that fails toward pass; A fixture that
  cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A
  guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness;
  Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A
  wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is
  broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One
  fact derived twice.
- Also read: round 4's file (planning/active/review-round4.md) and fix4.txt. fix4.txt is byte-identical to
  `git diff b9e748d^ b9e748d -- research/`. I also read `R/chf_kable.R` `chf_kable_fit()` and `chf_kable_height()`, which define the
  layout the R estimate models, and probe_browser_fit.R's read-back (lines 245–251) and probe_browser_fit.js's
  `partOf()`, `measure()` and `afterRendered()`.

Layouts: (1) is the handler's offscreen clone (`browser_*`). (2) is chef's R estimate (`chef_*`). (3) is the page paged.js
printed (`printed_*`, which all3 does not have).

## Findings

- **[minor]** research/table-engine.md, "A row measured alone is not the row as printed": "(574.69 → 586.38 px
  on letter)". #48's bullet says "Table 7's row 5, near the limit, printed one line taller (574.69 → 586.38 px)".
  The figures are layout 1 → layout 3 under `default` only. `georgia` is also on letter, and there the row went
  621.44 → 633.12. So "on letter" labels by page a figure that belongs to one of the two letter typographies.
  #48 is wider still. It gives the sentence no typography, right after "In each of the four typographies …"
  and "In each, …", so it reads as holding in all four. Under `lh16` the row printed 0 px taller
  (707.14 → 707.14). It printed one line taller (+11.69/+11.68/+11.69 px at an 11.7 px line) under default,
  georgia and a4 only. Round 4 passed this phrase (its items 33 and 118), but it is the "typographies merged"
  shape. Fix: in the md, "(574.69 → 586.38 px under default)". In #48, "printed one line taller under default,
  Georgia and A4 (574.69 → 586.38 px under default)".
  - **Rule:** code-check.md, Mechanisms, "One fact derived twice" (one name carrying different
    populations). Also "A guard's scope, escape hatches, and remedies" (compression drops the condition:
    three of four typographies, and the figures of one).
- **[fragile]** research/table-engine.md, the answer note's *Revised 2026-11-20 (#47)* (lines 90–91): "(a row
  alone with its header; beside other rows a row printed up to 8 lines taller)". Round 4's finding 3 named
  this note together with the paragraph and #48. b9e748d added the split-piece condition to the paragraph,
  and #48 added it to its bullet and to plan gate 2, but this note was not touched. The number holds
  (+153.5 / 19.2 = 8.0, lh16). It is the one restatement that still gives 8 lines with no condition. The
  maxima all sit on split-piece pages. Off those pages the largest gaps are +31.19, +15.59, +38.38 and
  +15.6 px (about 2, 1, 2 and 1 lines). Fix: "… up to 8 lines taller, the most on pages that also held part
  of a split row". Or point the note at the paragraph without the figure.
  - **Rule:** code-check.md, Mechanisms, "A fix lands in one of two callers that share a harness" (fixed in two
    restatements, not the third). Also "A guard's scope, escape hatches, and remedies" ("Compression runs
    both ways").

## The split-piece claim, worked

"In each typography the largest gap was on a page that also held part of a row paged.js split across
pages" (md). #48 says "In each, the largest gap was on a page that also held part of a split row", and gate 2 says "the
largest gaps were on pages that also held part of a split row".

Unsplit rows (`printed_split` FALSE), with gap = printed_row − browser_row:

| typography | largest gap | row | page | split row with a piece there | why it has a piece there |
|---|---|---|---|---|---|
| default | +77.96 | t6 r8 | 15 | t6 r5, from p14, 986.16 px | 986.16 > 829.22 block, so it spans ≥ 2 pages; t6 r6 is on p15, so the tail is on p15 |
| georgia | +93.56 | t6 r8 | 16 | t6 r5, from p15, 750.50 px | split TRUE, so ≥ 2 pages; t6 r6 on p16, so the tail is on p16. Its height alone (750.50 < 829.22) would say one page. The 268.09 px header repeated above it on p15 is what pushes it over |
| lh16 | +153.50 | t6 r6 | 17 | t6 r5, from p16, 884.62 px | 884.62 > 829.22; t6 r6 on p17 |
| a4 | +62.37 | t6 r8 | 14 | t6 r5, from p13, 1037.08 px | 1037.08 > 895.73; t6 r6 on p14 |

Result: HOLDS in all four. A split row's pieces run on consecutive pages from `printed_page` to at most the
page of the row after it. The split flag shows it has at least two pages, and the next row's page bounds the
tail. For the plural in gate 2, the top two gaps in every typography are on split-piece pages. The third is not
in lh16 (+38.38, t4 r1 p8, and t4 r17 p9) but is in the other three.

The width read-back skips these pages (R lines 249–251: `!pr$page %in% pr$page[pr$split]`). Every piece of
a split row carries `data-split-from` or `data-split-to`, so `pr$split` is TRUE on each piece's page and
every such page is excluded. "the reason the width read-back skips such pages" HOLDS.

## Round 4's six findings

1. Start-of-page subgroup (md "Rows that started a page …", #48 gate 2 "including one that starts the page"):
   RESOLVED. Both are gone, and no "started/starts a page" claim remains in the section, findings.md, #48 or the
   comments.
2. Table 7's row 5 "started its page" under A4: RESOLVED. The phrase is gone from the md and #48. The residual
   scoping of its figure is new finding 1, which was not caught in round 4.
3. Split-piece condition dropped: RESOLVED in the paragraph, #48's bullet and gate 2. NOT resolved in the
   answer note (finding 2 above).
4. Caption: RESOLVED. The browser read 25.59 under lh16 and all3, the estimate 20.8 in all five, and 20.8/20.8 under
   default, georgia and a4.
5. R header "chef marks it": RESOLVED. chef_split is TRUE for row 5 of tables 5, 6 and 8 and FALSE for table 7 in all five
   typographies, and table 7 is 9 px with 9 columns.
6. JS comment "as paged.js lays a row out on a page of its own": RESOLVED. The new wording is true. `chf_kable_height()`'s
   own doc says "each body row laid out on a page of its own with the header", and the comment no longer
   claims anything about layout 3.

Spot-check of the rest of the section: fix4.txt equals the commit's diff for research/. The md changed in only
two hunks, the paragraph and the caption sentence, and the rest of "Fitting from the browser's layout" is untouched.
I re-ran the paragraph's unchanged figures against the CSV: 43/29/28/43 of 157, the maxima, median 0 in
each typography, and minimum −14.39 (lh16). They hold. The planning file added in the commit is round 4's report.

Not counted, and outside this branch: `R/chf_kable.R:507`'s roxygen "as paged.js lays it out when it moves a row
to a fresh page" is #13's claim in package code. The probe's R header line 12 "(the row's height, as on a page
of its own)" was accepted in round 4 as a description of the model.

## Enumerated claims

Format: location, claim, layout(s), verdict, evidence.

### research/table-engine.md, "A row measured alone is not the row as printed"

1. Heading: a row measured alone is not the row as printed. 1 vs 3. HOLDS. Items 4–5.
2. A printed table shares column widths with every row on its page, while the measure lays out the header with one row. 3, 1. HOLDS. `partOf(table,[tr])`, and printed_table_w = content_w.
3. Unsplit rows matched at the median. 3 vs 1. HOLDS. Median gap is 0 in each of the four.
4. 28 to 43 of 157 per typography printed more than 1 px taller. 3 vs 1. HOLDS. 43/29/28/43.
5. Up to +78.0 (default), +93.6 (georgia), +153.5 (lh16), +62.4 (a4). 3 vs 1. HOLDS. 77.96/93.56/153.50/62.37.
6. About 8 lines at most. 3 vs 1. HOLDS. 153.5 / 19.2 (12 px × 1.6) = 7.99.
7. In each typography the largest gap was on a page that also held part of a split row. 3. HOLDS. See the table above.
8. paged.js lays a split row out in overflow columns. 3. HOLDS as recorded (findings.md, superseded run; round 4 item 107). The CSV cannot show it, because those pages are excluded.
9. That is the reason the width read-back skips such pages. Code. HOLDS. R lines 249–251; every piece is flagged.
10. "So the extremes may owe something to that." Hedge. HOLDS. All four maxima are on split-piece pages; off them the maxima are 31.19/15.59/38.38/15.6.
11. Others printed shorter, by down to −14.4 px. 3 vs 1. HOLDS. Minimum −14.39 (lh16); −11.69 in the other three.
12. Table 7's row 5 is "a row near the limit". 1. HOLDS, loosely. It is the tallest unsplit row in every typography. With its header it needs 612.8, 659.5 and 753.3 of 829.2 px (default, georgia, lh16), 671.2 of 895.7 (a4), and 897.2 + 8 = 905 of 895.8 (all3, over the block).
13. One line taller than measured under default, georgia and A4. 3 vs 1. HOLDS. +11.69/+11.68/+11.69 at 11.7 px; lh16 +0.00 is rightly left out.
14. "(574.69 → 586.38 px on letter)". 1 → 3. **FAILS as scoped.** These are default's figures; georgia on letter gave 621.44 → 633.12 (finding 1).
15. paged.js 0.1.43 checks overflow after a character budget of 1,500, then the running average per page. paged.js. HOLDS (round 4 item 34).
16. So a row is normally laid out beside the rows that follow it on its page. paged.js, 3. HOLDS (hedged inference).
17. A handler marking from the measure alone needs a margin or a measure with the rows that share the page. Inference. HOLDS. It follows from items 4–5.
18. No printed rows for all3, whose layout never finished. 3. HOLDS. all3 printed_* are NA and the layout timed out.

### research/table-engine.md, the caption sentence

19. The caption beside the first row was 20.8 px in the browser and in the estimate. 1 and 2. HOLDS. 20.80/20.8 under default, georgia and a4, the same for every table.
20. Under a 1.6 line height the browser read 25.6 and the estimate stayed at 20.8. 1, 2. HOLDS. 25.59/20.8 under lh16 and all3.

### probe_browser_fit.js comments

21. The wide box is the text block's width; it reads the row's height and the header's, with the classes chef wrote. Code. HOLDS. `partOf()` clones with attributes, and the wide copy keeps `chf-kable-wrap`, unlike the narrow one.
22. "The layout chef's R estimate models". 1 vs 2. HOLDS. `chf_kable_height()` doc: "each body row laid out on a page of its own with the header".
23. "(not measured against the pages)". Meta. HOLDS. The comparison with the pages happens in R's read-back, not here.
24. Line 82: "Each chf_kable() table laid out offscreen, as chef's R estimate models it". Code. HOLDS. Same basis as item 22.

### probe_browser_fit.R comments

25. Line 245: a split row prints in pieces, recorded as its first page and its height summed. Code. HOLDS. `tapply(min)` and `tapply(sum)`.
26. Lines 249–250: the width is taken from pages holding no piece of a split row, because paged.js lays a split row out in side-by-side columns there. Code, 3. HOLDS. The code excludes every piece's page, and the overflow columns are as recorded in findings.md.
27. Header: row 5's comment as it is, or the longest comment twice. Meta. HOLDS. reps is 0 for tables 1–4 and 2 for tables 5–8.
28. Header: chef marks that row too tall in tables 5, 6 and 8. 2. HOLDS. chef_split TRUE in all five typographies.
29. Header: not in table 7. 2. HOLDS. chef_split FALSE ×5.
30. Header: table 7 is 9 px with 9 columns. Meta. HOLDS. font_px 9, ncol 9.
31. Header: these are cases of probe_row_height.R (#13). Meta. HOLDS (round 4 item 14).

### #48, bullet "A paged.js beforeParsed handler can measure…"

32. The handler can measure before pagination. 1. HOLDS.
33. It cloned each table offscreen under the document's stylesheets and laid out the header with each row at the text block's width. 1. HOLDS. Code.
34. Every row height matched #13 to 0 px. 1 vs #13. HOLDS. default, the only typography #13 has (round 4 item 115).
35. A row measured alone is not the row as printed. 1 vs 3. HOLDS.
36. On a printed page the columns are shared with the other rows there. 3. HOLDS.
37. In each of the four finished typographies, 28 to 43 of 157 unsplit rows printed more than 1 px taller, by up to about 8 lines. 3 vs 1. HOLDS.
38. In each, the largest gap was on a page that also held part of a split row. 3. HOLDS. See the table above.
39. The split row is laid out in overflow columns. 3. HOLDS as recorded.
40. paged.js checks after a character budget, so a row is laid out beside the rows that follow it on its page. paged.js. HOLDS.
41. Table 7's row 5, near the limit, printed one line taller (574.69 → 586.38 px). 1 → 3. **FAILS as scoped.** No typography is named in a four-typography context; lh16 printed 0 px taller, and the figures are default's (finding 1).
42. all3 has no printed rows because its layout never finished. 3. HOLDS.
43. The @page box was 589.25 × 829.25 and 566.94 × 895.77, within 0.04 px of the page area. Handler, 3. HOLDS.
44. Eight tables of 20 rows took about 43 ms. 1. HOLDS. 41–44 ms.

### #48, plan gate item 2

45. R splits within three lines of the page height because its estimate read up to a line short (#13). 2. HOLDS (round 4 item 136).
46. The handler's measure is a row alone with its header. 1. HOLDS.
47. Printed beside the other rows on its page, a row came out up to about 8 lines taller. 3 vs 1. HOLDS.
48. The largest gaps were on pages that also held part of a split row. 3. HOLDS. True of each typography's maximum and of the top two in each.
49. A margin can be sized from printed_row against browser_row in the CSV (four typographies, none for the one that hung). 3. HOLDS.
50. Or measure each row with the rows that would share its page. Option. HOLDS.

### research/table-engine.md, the answer note (unchanged, checked for round 4's finding 3)

51. "beside other rows a row printed up to 8 lines taller". 3 vs 1. HOLDS numerically, but the condition is still dropped (finding 2).

### b9e748d commit message

52. The rows counted as starting a page included rows below a split row's tail; table 7's row 5 is mid-page on A4; the caption estimate stays 20.8 under a 1.6 line height. HOLDS. Round 4's evidence; a4 rows 3–5 are on page 16; chef_caption 20.8.

Count: 52 claims enumerated. 2 FAIL as scoped (14 and 41, one finding), and 1 holds with its condition still
dropped (51, round 4's finding 3 left unresolved in the answer note). Two findings above.
