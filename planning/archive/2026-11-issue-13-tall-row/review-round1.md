# Code check, round 1 — #13 branch diff (origin/scaffold...cb3d154)

## Checklist read

- **code-check.md** — read the prose of all 14 H3s under `## Mechanisms` (table rows skipped; the
  longer ones skimmed past their opening paragraphs): A guard that fails toward pass; A fixture
  that cannot reach the failure mode; A proxy is not the property; Verification that reads its own
  output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that
  share a harness; Restore the bug and prove the guard fires; A shared working tree, and what
  generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are
  three different things; and the opening paragraphs of the remaining four (The probe is broken
  before the world is; Written data outlives the fix; Serialization loses meaning silently; One
  fact derived twice). "Rules that stand alone", Security and Spreadsheets/PDFs: not read (none
  applies).
- **code-check-r.md** — read in full: One very long table cell hangs paged.js, and it presents as
  a Chrome timeout; `strsplit()` drops a trailing empty field, so a trailing separator vanishes;
  Tests that silently do not run; `\<` and `\>` are word boundaries in R's default regex, not
  escaped `<` and `>`; A library call that dispatches on a global option is not a pure function;
  `sub()` takes one replacement, not one per element; testthat counts an uncaught error under
  `error`, not `failed`; A replacement function on an `xml_missing` node is a silent no-op. Others
  checked against the index line only (testthat 3e `expect_message()` returns the condition;
  `[[` on a named ATOMIC vector; A `pkg::` call in a test …; Under `R CMD check`, tests run from a
  temp dir …). Roughly 130 headings not read.
- **code-check-shell.md**, **code-check-spatial.md** — not read: the diff has no shell or spatial
  code (all headings unread).

## Findings

- **[severity: bug]** R/chf_kable.R:436-447 and 510-512 (root cause R/chf_kable.R:589) — in a table
  marked chf-kable-wrap, `chf_kable_height()` can call `if (used > 0 && used + cw > room)` with
  `cw = NA` and stop the knit with "missing value where TRUE/FALSE needed". The character set
  `chars` (line 446) comes from `runs`, built from the text with each `<br>` mark turned to `"\n"`;
  the words that `n_lines()` breaks a character at a time come from `prepared`, built from the
  text with the mark left as U+2028. `chf_pandoc_text()`'s lookahead `(?=[^ \t\n\r\f])` does not
  exclude U+2028, so an abbreviation followed by a space and a `<br>` joins across the line
  break in `prepared` (`"e.g. "`), which its own comment says it does not do, and which
  `runs` does not. That puts a no-break space in a word whose characters `char_px` never measured.
  Reproduced in a scratch worktree: 14 columns of a 38-character word, column 1
  `"x e.g. <br>Ford"`, `chf_kable(d, font = 12, escape = FALSE)` with `is.paged.js` set errors.
  `"x e.g.<br>Ford"` (no space before the `<br>`) builds. The trigger is narrow (escape = FALSE,
  an abbreviation, a space, then `<br>`, in a too-wide table whose column is narrowed below that
  word), but the result is a failed knit, not a misestimate. The same no-break-space word can also
  read as NA through `width_of()` on `parts` (line 504), which falls back to `ww`; only the char
  path has no fallback.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** R/chf_kable.R:243 — the threshold counts the row, the header and 8 px.
  It never counts the caption, yet the first body row shares its page with the caption, and
  research found that a too-tall first row is silent truncation (end cut off), not a hang
  (results_tall_row_threshold.csv, the `tall_row = 1` rows). At 9 px a row goes unmarked when
  est(row + head) <= 829 - 35.1 - 8 = 785.9 px. The estimate reads up to 12 px short near a page
  tall (research/table-engine.md), so the true row + header can be about 798 px; with the 8 px
  that leaves about 23 px for the caption. A one-line bookdown caption at the 10 pt body is about
  17 px (pagedown's line-height 1.3; default.css gives a caption no style of its own), and a
  two-line caption, common in reports, is about 35 px. So a first row in a band of roughly
  one line under the threshold, below a two-line caption, prints with its end missing and no
  warning. The probe measured row 1 only under the caption "Cap.", so the data cannot show this
  band. The roxygen ("a row too tall for the text block starts a new page") and NEWS read as
  covering the first row too.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/chf_kable.R:87-89 (roxygen Limits; also man/chf_kable.Rd) with
  R/chf_kable.R:429 — the limit says the row-height estimate "makes the same assumptions as the
  width estimate", and the width paragraph lists those as Helvetica widths, the browser's cell
  padding and spacing, and no hyphenation. The height estimate also hard-codes line height as
  1.3 times the type size (`lh <- 1.3 * font`), pagedown's `default.css` `line-height: 1.3`,
  and no doc sentence names that. A report whose CSS sets another line height (1.5 is common)
  makes every row about 15 % taller than estimated. A row estimated at 700-786 px then really
  runs 805-905 px, goes unmarked and hangs `chrome_print()` with no warning, the failure this
  change exists to prevent. The doc's list of what can make the warning wrong is incomplete on
  the one input that most directly scales the result.
  - **Rule:** none

Checked and not flagged: the `chf_kable_cells()` / `chf_pandoc_text()` extraction leaves
`chf_kable_width()` unchanged (same cell set, same text pipeline, `seq_along(runs)` has the
length of `cells`). `chf_mark_rows()` counts the same rows as `chf_kable_cells()` (the first tbody,
top-level `tr` only; the multi-piece caption's outer `<table>` has no tbody). `strsplit()`
dropping a trailing empty field after a trailing `<br>` matches Chrome, which draws no line for
it. The estimate reproduces research's error spread (-93.5 to +36.4 px over the 320 probe rows,
-11.9 px at the 765 px case). Tests: each new unit test goes red on its defect (depth tracking,
`<br>` vs newline, row selection, option validation), and the render test hangs without the
class. Runtime: 3.1 s for a 1,200-row copy of the test table (width 2.0 s).

## Triage (session)

- Finding 1 (an abbreviation before `<br>` stops a wide-table knit): reproduced. Fixed:
  `chf_pandoc_text()` joins no abbreviation across U+2028, the `<br>` mark; the measured characters
  cover the wrapped words too, with a fallback for any unmeasured one. Test added (fails before).
- Finding 2 (the caption is not counted for row 1): measured the caption in Chrome, 16 px with a
  20.8 px line (kableExtra's `font-size: initial`), wrapping in the table's width. The first row's
  check now adds the caption's estimated height. Test added: a five-line caption marks a first row
  a one-line caption leaves whole. The measurement also showed the table is as wide as its content,
  not the text block: the layout no longer stretches columns (heights unchanged on all 320 rows).
- Finding 3 (line height not stated as an assumption): roxygen limit now names pagedown's 1.3.
