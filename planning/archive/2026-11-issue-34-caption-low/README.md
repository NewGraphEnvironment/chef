## Outcome

A `chf_kable()` table that starts low on a page, whose first row does not fit below its caption
and header, now keeps its numbered caption in the paged PDF: the table moves whole to the next
page. Kept whole by chef's stylesheet, the row used to move alone, and pagedown 0.24's
`hideEmptyTables()` hid the part left behind, caption included. CSS could not fix it
(`break-before: avoid` changed nothing; `break-inside: avoid` on the table pushed tables that fit;
letting row 1 break split it and lost its id), so chef ships a paged.js handler,
`inst/chf_kable/chf_kable.js`, in the same dependency as the stylesheet (a directory holding only
those two files, since Shiny serves a dependency's whole directory). It acts in paged.js's
`onOverflow` hook: when the overflow would take every body row of the table off the page, it
starts the overflow before the table, a heading kept with it by `break-after: avoid`, and the
section that heading opens, so paged.js cuts them from the page before its other handlers read it
and the contents and running heads name the right page. It moves only when something prints before
what moves, which is load-bearing: otherwise paged.js ends the layout and drops the rest. The same
fix is on a branch of our pagedown fork with an `upstream-draft` issue; nothing is posted upstream.
The research verdict is in `research/table-engine.md` ("A table starting low on a page lost its
caption", under Limits).

## Measurement

- Reproduced: no "Table 1.1:" with 3 to 7 and 13 paragraphs of prose before the table (caption
  kept at 0 to 2 and 8 to 12), row 1 about 1,050 characters, rows 1-20 of the test table at 9 px.
- Seven candidates at 0, 3, 5, 7, 10, 13 paragraphs (`results_caption_low.csv`): the handler and
  pagedown patched keep the caption once, on row 1's page, page count unchanged; `break-before:
  avoid` loses it as before; `break-inside: auto` on row 1 splits it at 3, 5, 7 and loses its id at
  13; `break-inside: avoid` on the table moves tables that fit a page later.
- #13's cases (`results_caption_low_cases.csv`): tall row 1 and row 5 print the same as the
  stylesheet alone; the handler also keeps the caption with a footnote, a caption of two pieces, a
  heading before the table, and in the 120-row table (no row twice).
- The fork's `hooks.js` (`results_caption_low_fork.csv`) prints the same as chef's handler, alone
  and together.
- Wrong turns kept: the first handler moved the table in `afterPageLayout`; code-check round 3
  measured the stale contents and running heads that left, and round 4 found the heading and
  section steps ran once each and that the content guard, which I had called a backstop, is what
  keeps paged.js from dropping the rest of the document. A first shipped draft read
  `data-previous-break-after` on the table, which paged.js never sets there. Two reprex rows were
  taller than a page (the residual case) before a 15-word row reproduced the loss.
- Code check ended on a mutation table: removing each guard or step turns a test red, except the
  resumed-part guard, which no fixture can reach (`findings.md`).

## Evidence

`research/table-engine/results_caption_low*.csv` (final runs 2026-11-18 17:19-17:27 UTC), from
`research/table-engine/probe_caption_low.R`.

## Owed

- Post the upstream issue to rstudio/pagedown once the owner approves the draft.
- Close #34 by hand after the merge into `scaffold` (closing keywords do nothing there).

Related: #38 (a table right after a heading that opens a page prints its start twice,
pre-existing), the pagedown fork's `upstream-draft` issue `NewGraphEnvironment/pagedown#1`.

Closed by: the PR from branch `34-chf-kable-a-table-starting-low-on-a-page` into `scaffold`.
