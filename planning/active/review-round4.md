# Code-check round 4, #46 (branch diff against origin/scaffold, merge-base 2b894f9, branch at 155dcc7)

## Checklist read

- **code-check.md**: I read the Mechanisms prose in full for: A proxy is not the property; One fact derived twice; A fixture that cannot reach the failure mode. The other 11 Mechanisms H3s I read from the index only, relying on round 3's full reading of them. Not read in full: 35 of 38 H3s.
- **code-check-r.md**: index read. From round 3's full reading I re-checked these headings against the new code: `$` on a list partial-matches (every `type$` name exists in full, so there is no partial match); A `function(...)` mock hides arguments (the `chf_kable_type` mocks take no arguments, and neither does the real function); `tolerance` in testthat is RELATIVE (`tolerance = 0.01` on 9 and 6.75 pt is tight enough); Tests that silently do not run (the print tests are gated by `skip_without_print()`, and the fixture check fails loudly). Not read in full: 126 of 126 this round.
- **code-check-shell.md**: index only. No heading names a tool this diff uses. Not read in full: 72.
- **code-check-spatial.md**: index only. Nothing in the diff is spatial. Not read in full: 94.

## Check of the round-3 fix (`.chf-kable-paged.chf-kable-paged > (thead|tbody|tfoot) > tr > (th|td)`, (0,2,3))

| cell the estimate counts | does the selector reach it? |
|---|---|
| a body `td` of a one-piece caption | yes: kable writes an explicit `<tbody>` |
| header `th` | yes |
| a footnote's `tfoot > tr > td` (one-piece caption) | yes |
| a multi-piece caption | yes. The browser closes the outer table at the inner `<table>`, so the inner table, which holds the rows, becomes a sibling, and `chf_table_class()` gave it the class. I checked with a single-quoted `table.attr` class too: xml2 re-serialises in double quotes, so the class is added. The footnote's `<tfoot>` there falls outside any table and prints as body text. That predates this branch and the estimate does not count it. |
| rows paged.js splits | yes. `rebuildAncestors` clones the table and tbody shallow, attributes kept, so table > tbody > tr > td holds |
| pagedown's repeated `thead` | yes. `repeatTHead` inserts the cloned thead as a direct child of the split table clone (hooks.js 659-665) |
| `pack_rows` / `add_header_above` rows | they are `td`/`th` under tbody/thead, so yes |
| paged.js selector rewriting | only `+`, `~` and `-of-type` rules are rewritten (NthOfType, Following). Child combinators and a doubled class are left alone |

## Enumeration of competing stylesheets

**Caption rule** (font-size, font-weight, line-height, all at zero specificity):

| source | sets any of the three on `caption`? |
|---|---|
| kableExtra inline `font-size: initial !important` | removed wherever the class is added. Only `htmlTable_styling` writes it, on the first caption only, and the gsub removes it everywhere |
| kableExtra `bootstrapTable.min.css` | `caption{padding;color;text-align}`: no font. Its `.tooltip` and `.popover` rules do not match |
| full Bootstrap (`html_paged(theme = )`, default NULL) | the same `caption` rule. The body's 14px/1.43 is inherited, so the explicit rule beats it |
| kableExtra `lightable.css` | only `.lightable-*` selectors |
| kePrint.js, bootstrapTable.js | set no styles |
| pagedown `default*.css` | `caption` sets breaks only. `html{line-height:1.3}` is inherited |
| pagedown's paged.html template `<style>` blocks | `pre` only |
| paged.js base CSS | no caption or line-height rule |
| pagedown's other templates' CSS (thesis, jss, crc) | none of them touch `caption` fonts. A report that picks one would be a report rule |
| a report's rule | wins by design. A larger caption is a stated limit |

**Cell rule** (line-height at (0,2,3)):

| source | line-height on td/th? |
|---|---|
| Bootstrap `.table>…>td` (0,1,3) | beaten |
| Bootstrap `.table-responsive>.table>…>td` | `white-space` only, under `@media screen` |
| lightable, pagedown, paged.js, the template | none |
| kableExtra inline styles | no kableExtra function writes `line-height` (searched the whole namespace) |
| a report's rule above (0,2,3) | a stated limit |

Both lists are complete for the stack chef ships into, **for a table that carries `chf-kable-paged`**. The gap is a table that does not carry it (below).

## Findings

- **[severity: fragile]** R/chf_kable.R:574-581 (`chf_kable_height()`'s fallback for a kable without `chf-kable-paged`), with NEWS.md:3, R/chf_kable.R:24 and :103-106 (the docs' claims).

  **The defect.** The round-1 fix gave a kable without chef's class (`format = "pipe"` or `"markdown"`, which kableExtra rebuilds without `table.attr`) kableExtra's 16 px regular caption in the estimate. It left `type$line_height` at chef's 1.3 for that kable's cells and caption. Chef's cell and caption rules never reach such a table, so its cells and caption take the line height the report gives its body. This is round 3's mechanism one axis over: the estimate takes its line height from chef's intent, while the cascade gives this table the body's.

  **Measured** (Chrome computed style, `html_paged` book with `body { line-height: 1.6 }`, chef loaded from this checkout, rendered in the scratchpad):

  | table | td line height | caption |
  |---|---|---|
  | `format = "pipe"` (class `table table-condensed table-responsive`) | 14.4 px (1.6 x 9) | 16 px / 25.6 px |
  | default (carries `chf-kable-paged`) | 11.7 px (1.3 x 9) | 12 px / 15.6 px |
  | what `chf_kable_height()` assumes for the pipe kable | 11.7 px | 16 px / 20.8 px |

  A pipe kable's rows are then about 23% taller than estimated in a report with a 1.6 body line height. A row the estimate keeps whole can be too tall for the page and hang `chrome_print()`, the #13 failure.

  **Why it is new on this branch.** Before the branch the limit was stated: "a report that sets a taller line height can see a row too tall for the page go unmarked and hang the print". The branch replaced it with "the table's lines are 1.3 times its type size, whatever line height the report gives its body" (NEWS, `?chf_kable`). The limits bullet now names only "a report rule that sets a taller line height on the table's cells", and `kable_styling(font_size = )`. For a `format = "pipe"`/`"markdown"` kable, both claims are false, and no stated limit covers it. The behaviour predates the branch; the warning that covered it was removed.

  **Reach.** Only callers who pass `format = "pipe"` or `"markdown"` through `...`. `fpr_kable()` passes none, and chef forces HTML. The test suite exercises this path (test-chf_kable.R, "a kable without chef's class…").

  **Fix (choose one).**
  - Name the pipe/markdown kable in the limits bullet, as the one for which a report's line height still applies.
  - Or, in the fallback, leave `line_height` unclaimed the way the pre-branch docs did. Chef cannot know the body's line height, so the limit is the honest fix.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

## Checks run

- In memory against the checkout (`pkgload::load_all`, `chf_output` reassigned to `"paged"`): two-piece caption with a footnote; single-quoted `table.attr` class, with one piece and with two; `format = "markdown"`. Every table tag behaved as the table above says.
- Rendered one `html_paged` bookdown book in the scratchpad (`r4/book`), with a pipe kable and a default kable under `body { line-height: 1.6 }`. Read Chrome's computed styles through chromote, without printing.
- Read kableExtra 1.4.0's `bootstrapTable.min.css`, `lightable.css`, `kePrint.js`, `knit_print.kableExtra` and `htmlTable_styling`. Read pagedown 0.25's `default*.css`, `paged.html` and `hooks.js` (RepeatingTableHeadersHandler), and paged.js's NthOfType and Following handlers.
- `git status` in the checkout is clean apart from this file. No worktree was created.

## Triage (session)

1. A class-less (pipe/markdown) kable takes the report's line height while the docs said "whatever
   line height the report gives its body": **real**, and **inside round 1's fix** (the fallback
   switched the caption only). chef cannot know the body's line height, so the fix is the claim:
   NEWS, `?chf_kable` (the type bullet and the limits) and research/table-engine.md name the
   pipe/markdown case.

## Enumeration (terminal, session, 2026-11-21 01:40 UTC)

Mechanism (round 3): chef derived the printed type from its own intent (class, CSS numbers,
package code) rather than from the cascade. Two sets it implies, each walked mechanically:

- **Every table population `chf_kable()` produces in the paged PDF** (12): default, two-piece
  caption, `table.attr` double- and single-quoted, footnote, `col_width_min`, `font = NULL`,
  `font = "1em"`, no caption, `format = "pipe"`, `"markdown"`, `"latex"`. For each, from the
  output: every `<table>` tag carries `chf-kable-paged` iff kableExtra's inline caption size is
  gone, and the estimate's caption is chef's 12 px x 1.3 a line where the class is present and
  kableExtra's 16 px where it is not; LaTeX untouched. 12 of 12 consistent (script run from the
  scratchpad: `chf_kable()` per case, tags and captions read from its HTML, `chf_kable_height()`).
  The class-less HTML population is exactly pipe and markdown; its line height is the report's,
  now stated.
- **Every stylesheet that competes with chef's caption and cell rules** (round 4): kableExtra's
  inline caption (removed), Bootstrap table CSS and full Bootstrap themes (caption: padding,
  colour, alignment only; cells (0,1,3) < chef's (0,2,3); padding is #51), lightable
  (`.lightable-*` only), kePrint.js/bootstrapTable.js (no styles), pagedown's `default*.css`,
  its template `<style>` (`pre` only), paged.js base CSS, thesis/jss/crc CSS (no caption fonts),
  no inline `line-height` from kableExtra. Nothing above chef's rules but a report's own rules and
  #51, both stated limits.
- **Every line-height/caption claim in the docs** (grep of NEWS, R/, CSS, research): the four
  that spoke for every table (NEWS, `?chf_kable` x2, research) now name the pipe/markdown case;
  the CSS comment and `?chf_font` describe chef's scale for tables chef writes.
