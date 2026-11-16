# Code review, round 2: #10 branch (origin/scaffold...HEAD, round 1's fixes in particular)

## Checklist read

- code-check.md: I read the prose of all 14 H3s under `## Mechanisms`, skipping the tables. I did not read the other 24 H3s.
- code-check-r.md, by heading, 3 read: "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "A library call that dispatches on a global option is not a pure function"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". 118 not read.
- code-check-shell.md: none read, because the diff has no shell. 71 not read.
- code-check-spatial.md: none read, because nothing in the diff is spatial. 94 not read.

## Method

I ran the probes in a detached worktree of HEAD (30c84e6) and removed it afterwards. The checkout is clean.

- **Chrome 157 through chromote 0.5.1.** I used a bare HTML page in 16 px Helvetica with no `lang`. Each string sat in its own `inline-block` span with `width: min-content`, and I read the span's width. I compared that with the widest run `chf_unbreakable()` + `chf_text_px()` give at 16 px, and counted a difference over 2 px as a mismatch. Round 1 found that a bare page agrees with a pagedown page.
  - The first population was every printable ASCII punctuation mark between letters and digits (`abc?def`, `123?456`, `abc?456`, `123?def`), 128 strings, plus 14 extra cases.
  - The second population was every mark with a space before it, after it, or both (`abcd ?efgh`, `abcd ? efgh`, `abcd? efgh`), 96 strings, plus 3 phrases.
- **pandoc 3.9.0.2** (`-f markdown -t html`) on a raw HTML table.
- **The CSVs.** I recomputed `est_px` and `est_page_px` for all 18 rows of `results_table_width.csv`, and `header_px`, `header_widest_row_px` and `whole_px` for all 9 rows of `results_wide_row.csv`, with the current code. Every value matches.

## Findings

- **[severity: bug]** R/chf_kable.R:286-321 (`chf_unbreakable()`; the same claim appears in the test comment at tests/testthat/test-chf_kable.R:1499-1500 of the diff and in research/table-engine.md's Width bullet). The comment says ICU "splits at white space ... as Chrome does" and that "Chrome differs from it twice", at `/`/`+` and at a hyphen. Over the whole ASCII punctuation population that is false, in both directions. Round 1's fix corrects the two cases its 35 hand-picked strings reached. The class goes on one axis over.

  **Underestimates** (the direction that misses a warning, as `/` did): Chrome does not break after `!`, `|` or `}`. ICU does, and the re-join set `[/+]` does not include them. Content widths in px at 16 px:

  | string | Chrome | chef |
  |---|---|---|
  | `abc\|def` | 52.2 | 30.0 |
  | `123\|456` | 57.5 | 30.8 |
  | `abc!def` | 52.5 | 30.2 |
  | `abc}def` | 53.4 | 31.1 |

  The same holds for every letter/digit pairing of these marks (12 strings). A header or a code column such as `Yes|No` or `count|total` therefore reads at about half its width. A header that is really too wide can then pass with no warning and no `chf-kable-wrap`, which is the case the research says hangs `chrome_print()`.

  **Overestimates** (a false warning, and words broken for nothing): Unicode's LB13 and LB14 rules, which ICU follows, give no break *before* `) , . / : ; ] } ! ?` or *after* `( [ {`, even across a space. Chrome breaks at every space. So `chf_unbreakable()` keeps a space and the mark inside one run:

  | string | Chrome | chef | chef's run |
  |---|---|---|---|
  | `abcd ,efgh` | 35.6 | 74.7 | the whole string |
  | `abcd /efgh` | 35.6 | 74.7 | the whole string |
  | `abcd( efgh` | 40.0 | 75.6 | the whole string |
  | `length / width` | 43.6 | 52.5 | `length /` |
  | `Yes ; No` | 26.1 | 34.2 | `Yes ;` |
  | `culvert ( open )` | 47.1 | 55.1 | `( open )` |

  Of the 99 spaced strings, 31 mismatch. The spaced slash in `a / b` is common in headers and comments, and in each such cell it adds a space and a glyph to the run.

  One fix covers both directions, if it holds when re-measured: split at ASCII white space first (Chrome breaks at every space, though not at a non-breaking space). Then run ICU inside each space-free token, re-join after `[/+!|}]` and split after a hyphen as now. Re-run the full punctuation population against Chrome, not a sample.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/chf_kable.R:238 (`chf_kable_width()`) undoes round 1's abbreviation fix for `<br>`. Line 238 rewrites `<br>` as a space before `chf_unbreakable()` runs. Round 1's join then reads `e.g.<br>Ford` as `e.g. Ford` and joins it with a non-breaking space. pandoc does not join there: it writes `e.g.<br>Ford` unchanged, and Chrome breaks at the `<br>`. For `e.g. <br>Ford` pandoc does write a non-breaking space, but the `<br>` still breaks the line.

  So the fix's stated rule ("spaces, not a line break, come after") holds for `\n`, which the new test uses. It does not hold for the line break an `escape = FALSE` cell actually carries, which only `chf_kable_width()` passes in. Measured: one column `e.g.<br>Electrofishing` (escape = FALSE) at 12 px estimates 101.2 px, against 78.0 for `e.g.\nElectrofishing` and for `x<br>Electrofishing`.

  The error is an overestimate, so the result is a false warning and mid-word wrapping in a table near the limit. Replacing `<br>` with `"\n"` rather than `" "` at :238 would make it agree, because ICU breaks at `\n` and the join's `[ \t]+` does not cross it.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/chf_kable.R:340-341 (`chf_text_px()`) measures every ASCII hyphen as Helvetica's *minus* glyph. R's `ISOLatin1.enc`, which round 1 pinned (and `WinAnsi.enc` and the default alike), maps 0x2D to `/minus`, 584 units, not `/hyphen`, 333 units. `strwidth("-")` at 12 pt is 7.008 pt, while `strwidth("­")` (`/hyphen`) is 3.996 pt.

  Every run containing a hyphen therefore reads 3 px wide per hyphen at 12 px, and 4 px at 16 px. In the Chrome probe all eight letter/digit hyphen strings are exactly 4.0 px over, and `abc–def` (en dash, measured as "M") is 4.4 px over. Round 1's split after every alphanumeric hyphen now gives this to every date and id piece (`2019-`, `BC-`).

  It is also most of the error the branch records. Per column, the 13-column 12 px table matches Chrome to within 0.3 px in 11 columns. The two exceptions are `road name`, +3.0 px, which is exactly the minus-for-hyphen in `Chuchinka-`, and `stream name`, +1.3 px.

  findings.md attributes the "2.8–4.0 px over Chrome" to "Helvetica's AFM metrics against macOS's Helvetica". That attribution is wrong: the error is chiefly this glyph. The error runs toward warning, so the cost is a thinner margin before a false warning. Substituting `-` with `­` before `strwidth()` would remove it. The CSV, research and test tolerances would then move by about 3 px.
  - **Rule:** none

## Checked and not flagged

- Round 1's hyphen split with `strsplit()` and look-arounds. R's zero-length-match quirk does not bite here: a match can never fall at offset 0 of the remaining string, because the lookbehind needs two characters. Results: `2019-07-09`, `0.3-0.5m`, `BC-123`, `1/2-3`, `x/-y`, `a-/b`, `-5` and `x -y` all split as intended. An empty or NA input still gives `character(0)`, not `NULL`.
- Round 1's `/`/`+` carry. It joins only where no space follows (`a/b/c d` gives `a/b/c` and `d`; `abc/ def` splits). A trailing carry is kept, and an empty carry is dropped.
- Round 1's abbreviation lookbehind against pandoc 3.9.0.2. `(e.g. Ford)`, `x_e.g. y`, `...e.g. x` and `Co. (Ford)` all agree. `a.Co. y` does not: pandoc reads the whole alphanumeric-and-dot token `a.Co.`, which is not in its list, so it does not join, while chef joins. That is an overestimate on a contrived input, so I did not flag it.
- Round 1's `pdf()` pin. `pdf.options(family = "Courier")` no longer moves the estimate. The test can fail, because the unpinned call moves 580 to 691 (round 1's numbers). The pinned encoding exists on every platform.
- The ICU locale. Line breaks for the strings that matter are identical under `en_US`, `ja_JP`, `zh`, `fi` and `sv`. `stri_split_boundaries()` under the session's default locale raises no warning in C, en_CA, fr_CA, en_US, de_DE, fi_FI or ja_JP.
- "M" standing in for a character outside Latin-1 underestimates by up to 2.7 px at 16 px for `—` and `…` (1000 units against M's 833), against the comment's "so the table reads wider". The amount is small, so I did not flag it.
- results_table_width.csv (18 rows) and results_wide_row.csv (9 rows) reproduce exactly under the current code.
- The research figures are right: 14 printed runs at 515.0–562.5, 710–712 for the table that hung, 598–658 for the wide row, error 2.8–4.0, and 26 px of headroom.
- stringi and xml2 are in Imports and withr is in Suggests; every package the tests reach is declared.
