# Findings — Warn in chf_kable() when a table is too wide for the paged PDF (#10)

## Issue context

## Question

How can `chf_kable()` tell, before printing, that a table is likely too wide for the paged PDF's text block, and what should it do then?

## Why

In #1 the 13-column test table at 9 pt hung `chrome_print()` until it timed out, in kableExtra and flextable; with fewer columns or smaller type it printed. That a table wider than the page triggers the hang is inferred, not measured, and Typst (#3) showed the same table does not fit there either. No measure of "likely too wide" was tested.

## Method

- [ ] Measure each column's narrowest width (its longest unbreakable word at the table's type size) and compare the sum with the text width, over #1's configurations that hung and printed
- [ ] Choose the response: a warning, and whether to fall back to `overflow-wrap: anywhere`, which kept the build from hanging but broke ids, stream names and roads mid-letter

## Done when

`chf_kable()` warns on the configurations that hung and stays quiet on those that printed, and `research/table-engine.md` records the measure.

(No comments on the issue at 2026-11-15.)

## #1's plain-layout kableExtra outcomes (`research/table-engine/results.csv`)

"9 pt" in #1 is 12 px (the engines under test); `fpr_kable` and `font=9` runs are 9 px.

| configuration | full comments | cut 300 |
|---|---|---|
| 13 columns, 12 px | timeout | timeout |
| 9 columns (first 8 + comment), 12 px | ok, 22 pp | ok, 17 pp |
| 13 columns, 9 px | ok, 18 pp | ok, 15 pp |
| 13 columns, 9 px, rows whole | ok, 18 pp | ok, 15 pp |
| `fpr_kable(scroll = FALSE)` (9 px) | ok, 18 pp | ok, 15 pp |

The test page lowercases the column names and turns `_` into spaces, so no header is one long
token. `chf_kable()`'s paged default is 9 px (`chf_font()`), the size that printed.

## Planning estimate (Helvetica AFM via `grDevices::pdf(NULL)`, words split on whitespace)

Sum of each column's widest word, header included, full comments: 13 col / 12 px 735 px;
9 col / 12 px 570 px; 13 col / 9 px 490 px. Text width 589 px. With a guessed 10 px padding per
column the 9 px case reads 620 px, above 589, though it printed, so padding must be measured.
Widest columns at 12 px: road name 119 px (a 19-character road name), assessment comment 103 px.

## Phase 1: Chrome's narrowest width (`probe_table_width.R`, `results_table_width.csv`)

Chrome 157 headless via chromote 0.5.1, page scripts disabled (no paged.js), each table moved into
a zero-width box. Text width 589.2 px (8.5 in − 2 × 30 mm).

| configuration | #1 print | Chrome min-content, full / cut 300 |
|---|---|---|
| 13 col, 12 px | timeout | 751.6 / 741.7 |
| 9 col, 12 px | ok | 556.9 / 546.9 |
| 13 col, 9 px (plain, rows whole, `fpr_kable(scroll = FALSE)`) | ok | 577.3 / 569.8 |

**The inference in #1 holds**: every configuration that hung is over 589 px, every one that
printed is under. The margin on the printed side is thin: 12 px (2%) for 13 columns at 9 px,
`chf_kable()`'s own paged default.

What sets the width, each checked in Chrome:

- **Per column**: its widest unbreakable run + the cell's padding (1 px each side, the browser
  default; no stylesheet sets it), and 2 px `border-spacing` (browser default, `border-collapse:
  separate`) between and outside columns: `sum(col) + 2 * (ncol + 1)` = the table's width exactly.
- **Headers are bold** (`th`): "assessment" bold at 12 px is 68.7 px against 64.0 regular.
- **Chrome breaks after a hyphen followed by a letter** (`Chuchinka-Colbourne`, road name column
  62.7 px, not 119; `boulder-dominated`). *Corrected in review round 1:* it also breaks after a
  hyphen before a digit (`2019-` `07-` `09`), which the test table could not show, since its date
  column's width is set by the bold header.
- **pandoc's `smart` extension writes a non-breaking space (U+00A0) after an abbreviation in
  its list** (`Ltd.`, `e.g.`, `Inc.`, … 80 entries, `pandoc --print-default-data-file abbreviations`,
  pandoc 3.9.0.2), even inside the kable's raw HTML, because pandoc parses markdown in HTML
  blocks. So `Ltd. Electrofishing` is one 95 px run in the page while the R data has a plain
  space: the comment column is 97.4 px, not the 88.7 of its widest word. The rendered page has
  7 such spaces (6 × `e.g. Ford`, 1 × `Ltd. Electrofishing`).
- pagedown's CSS sets `hyphens: auto`, but the page has no `lang`, so Chrome hyphenates nothing.
  With `lang="en"` it would (`boulder-dominated` 27 px), making the table narrower than estimated:
  the estimate errs toward warning.
- **Text scales linearly in Chrome** (`assessment` 64.03 px at 12, 48.03 at 9). R's
  `par(ps = )` rounds the point size down to a whole number (6.75 → 6), which made the planning
  estimate at 9 px 11% short. `cex` does not escape it: the device rounds `ps * cex` too (6.75 →
  7, the 9 px estimate 22 px over Chrome). So words are measured at 12 pt (16 px) and the result
  scaled by `font / 16`.

## Phase 2: the estimate against Chrome, and the bracket prints

**Break rule.** ICU's line breaker (`stringi::stri_split_boundaries(type = "line")`, stringi
1.8.9, ICU 71.1) and the regex (white space, hyphen before a letter) give the same width for
every column of the test table. ICU kept: Chrome's breaking is built on it, so it should also
hold for text the test table lacks (`and/or` breaks after the slash; a non-breaking space does
not break). The pandoc abbreviation join stays, since ICU cannot know pandoc.

**Error.** *(Before review round 2:)* The estimate is 2.8–4.0 px over Chrome in all 18 rows of `results_table_width.csv`
(about 0.5%, Helvetica's AFM metrics against macOS's Helvetica), so it errs toward warning. The
`col_width_min = 1` row (`min-width: 1in` on column 1's body cells) is 3 px over Chrome too:
Chrome honours `min-width` on a cell, content-box, so the floor adds to the padding as modelled.

**Bracket (review A1).** Three configurations just over the text width, printed through
`run_engines.R` on 2026-11-16 00:05–00:06 UTC (`results.csv`, PDFs `out/kableExtra_c10*`,
`*_f11_c11*`, `*_f10_c12*`):

| configuration | Chrome min, full / cut | print |
|---|---|---|
| 11 col, 11 px | 587.1 / 578.0 | ok, 4.3 / 4.4 s |
| 10 col, 12 px | 600.2 / 590.3 | ok, 4.8 / 4.4 s |
| 12 col, 10 px | 595.8 / 587.5 | ok, 4.2 / 4.5 s |

**Tables up to 600 px wide printed, and no word in any of them is past the margin** (rightmost
word 526 pt, text edge 527 pt). paged.js splits the table, so each page's piece holds only its own
rows and the repeated header, and is only as wide as they are. The page images show the table
inside the margins (and, in these runs without the rows-whole rule, the displaced split row #1
already found).

So the whole table's width is the wrong measure: it would warn and break words in tables that
print cleanly. chef's estimate of the widest any one page's piece can be, the header with the
widest row (`est_page_px`), and of the header alone:

| configuration | print | whole | header alone | header + widest row |
|---|---|---|---|---|
| 13 col, 12 px, full / cut | timeout | 753 / 742 | **656** | **709 / 707** |
| every configuration that printed (14 rows) | ok | 547–601 | 464–519 | 512–560 |

*(Figures after review round 2's hyphen fix; before it they read 3 px higher.)*

*Corrected:* a first pass gave the header-and-row figures about 24 px wider (736 for the table
that hung): a one-row slice `tab[k, ]` keeps its row name, and kable printed it as an extra
column. The figures above come from the whole table's HTML (`chf_kable_width()[["page"]]`).

## The wide row (`probe_wide_row.R`, `results_wide_row.csv`, PDFs `out/wide_row/`)

9 columns at 12 px (header 464 px), one comment in row 40 given an unbreakable word of 30 or 40
characters, so the header with that row needs 598 or 658 px. Re-run 2026-11-16 00:50–01:00 UTC
after review round 2 (same outcomes; the estimates moved with the hyphen fix).

| word | rows whole | comments | header + widest row | print | words past margin |
|---|---|---|---|---|---|
| none / 30 / 40 | no | full | 514 / 598 / 658 | ok, 4.4–4.9 s | 0 / 5 / 12 |
| none / 30 / 40 | yes | full | 514 / 598 / 658 | **timeout** all three | |
| none / 30 / 40 | yes | cut 300 | 512 / 598 / 658 | ok, 3.8–4.1 s | 0 / 6 / 11 |

- **One row too wide does not hang the print**, with or without rows kept whole: it prints and
  runs past the right margin on its page.
- **The rows-whole runs with full comments hang even with no long word**, so that is the tall row
  of #13, not width: at 12 px with 9 columns the 1,495-character comment in its narrow column
  makes a row too tall to keep whole. A new data point for #13 (#1 printed 13 columns at 9 px
  with rows whole).
- So, by the evidence: a **header** wider than the text block hangs the print (#1's table: every
  page is too wide); a **row** too wide with the header prints past the margin; a table wider only
  **as a whole** prints cleanly. Warning on the header with the widest row catches the first two
  and spares the third. Its nearest printed case is 29 px under 589 (560.0), where the whole-table
  measure left `chf_kable()`'s own default 9 px under.

## Review round 1: the break rule, measured over strings the test table lacks

ICU (stringi 1.8.9) is not Chrome's breaker. Over 35 strings in Chrome 157 at 16 px, ICU alone
breaks after `/` and `+` (`culvert/bridge` 51.6 px against Chrome's 96.0) and keeps a hyphen
between digits whole (`2019-07-09` 81.8 against 40.9). ICU with `/` and `+` re-joined and a
split after a hyphen between letters or digits matches Chrome on 34 of 35; `ab--cd` reads 28.5
against 23.1. The test table's estimates did not move (no column's widest run has either
case). pandoc 3.9.0.2 joins an abbreviation after `(`, `/`, a quote or `-`, not after a letter
or digit, and not across a line break: the join now uses those rules.

## Review round 2: the whole population of break cases (`probe_breaks.R`, `results_breaks.csv`)

Round 1's fix patched ICU at two points found on a sample, and round 2 found more points where
the patched ICU still differed from Chrome. So the rule was derived from Chrome over the whole
population: each printable ASCII punctuation mark and 16 common non-ASCII ones, between letters,
between digits, mixed, and with a space before or after, 288 strings. Against the round 1 rule
34 disagreed:

- Chrome breaks at every space; ICU applies Unicode's LB13/LB14 across a space (no break before
  `) , . / : ; ] ! ?`, none after `( [ {`). Fix: split at spaces first, ICU inside each word.
- Chrome does not break after `!`, `|`, `}` either (with `/` and `+`).
- Chrome keeps a word-initial en dash on its word (`–efgh`), and breaks after a word-initial
  hyphen before a letter (`-` `efgh`, `-5` whole).
- A soft hyphen ends a run and Chrome draws a hyphen there.

After the fixes all 288 agree within 0.5 px. Round 2 also found that R's Latin-1 encoding
measures `-` as a minus sign (9.34 px at 16 px; the hyphen is 5.33): substituting the soft
hyphen's glyph brought the error against Chrome from 2.8–4.0 px to 0.5–1.0 px. The earlier
explanation, Helvetica's AFM against macOS's Helvetica, was wrong: 11 of 13 columns already
matched within 0.3 px, and the road column's 3 px was the hyphen in `Chuchinka-`.

## Review round 3: what pandoc does to a cell, enumerated (`review-round3.md`)

The mechanism behind rounds 1 to 3: `chf_kable_width()` models two external systems, pandoc's
reading of each cell as Markdown and Chrome's breaking and measuring, and each defect was a
place where the model was fitted to the one bundled table. Round 3 enumerated every
transformation between kable's HTML and Chrome's glyphs and measured each end to end (kable,
kableExtra, `pagedown::html_paged` with pandoc 3.9.0.2, Chrome 157), over 107 cell values and
54 mark sequences. Narrow (the direction that misses a warning), before and after the fixes:

| member | before | after |
|---|---|---|
| a leading list marker (`-`, `1.`, `a)`, `2019.`, `- - -`) | −30 to −116 px | 0 (40 px per list) |
| `--abc` (pandoc's en dash, kept whole by Chrome) | −6.7 | 0 |
| `-été` (word-initial hyphen before a non-ASCII letter) | −4.0 | 0 |
| `…` and `—` (measured as "M", 0.833 em) | −2.0 | 0 (Æ, 1 em) |
| `...` at a word's end (pandoc's ellipsis) | −2.0 | 0 |
| a code span (monospace) | −6.9 | −6.9, documented |
| `Mr.  Twospaces` | −0.9 | −0.9, within kerning |

Everything else agrees within 0.8 px or reads wide. Not measured, documented as limits: HTML
under `escape = FALSE`, kableExtra styling added after `chf_kable()` returns, and a stringi built
with a newer ICU. The reviewer's other route, passing the kable to pandoc as a raw HTML block so
pandoc leaves cell text alone, would also stop a cell of `-` printing as a bullet, but it changes
what every report table prints (the reports' `--` NA placeholder would stay `--`), so it went to
its own issue, #26.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `Rscript -e '...'` with `"\\s+"`: R read `'\s'` as an unrecognized escape | `[[:space:]]+` |
| Planning estimate at 9 px 60 px short of Chrome | `par(ps = 6.75)` is 6 pt; scale with `cex` from a whole size |
| Comment column 9 px wider than any word or pair | pandoc's non-breaking space after `Ltd.`, found by bisecting the cell in Chrome |
| Estimate at 9 px 22 px over Chrome after the `ps` fix | the device rounds `ps * cex` as well; measure at 12 pt and scale |
