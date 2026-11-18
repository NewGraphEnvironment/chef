# Findings: chf_kable(): a table starting low on a page loses its caption when the first row moves to the next page (#34)

## Issue context

If we do this, a chf_kable() table that starts low on a page keeps its numbered caption in the paged PDF; if we never do, such a table prints without "Table N:" while cross-references still name it.

## What

`.chf-kable tr { break-inside: avoid; }` (#7) keeps the first row whole. When the table starts low on a page and its first row does not fit the space left below the caption and header, the row moves whole to the next page. The caption and header stay behind in a table fragment with no body row, and pagedown's `hideEmptyTables()` (its `hooks.js`) hides that fragment; `repeatTHead()` gives the next page a header with no caption. The PDF has no "Table 1.1:" anywhere, though the cross-references still print "Table 1.1".

Found in the #13 code review (round 4): a table after 8 to 10 paragraphs of prose, row 1's comment 1,050 characters (about 0.6 of a page, below #13's split threshold). The same print on `scaffold` before #13 also lost the caption, so this predates #13. #13 handles only a first row too tall for a whole page, which breaks in place and keeps the caption.

## Options

- Keep the caption with the first row: e.g. a rule that lets the first row break when needed (`break-inside: auto` on the first row only), measured for lost cells as #13's probes were.
- Start the whole table on a new page when its first row will not fit below the caption (needs where the table starts on its page, which chef cannot know when it writes the HTML).
- Ask pagedown not to hide a fragment that holds a caption.

## Probe 1: reproduce and the candidates (2026-11-18)

`research/table-engine/probe_caption_low.R`, first schema (column `row1`), runs 14:37-14:41Z UTC.
The tests' book (title page first), pagedown 0.24 (hooks.js identical to pagedown main as of
2026-11-18; 0.25 on CRAN since 2026-08-28 is not installed here, and changes nothing here),
paged.js 0.1.43, Chrome on macOS.

- **Reproduced on the scaffold tip.** Row 1 at about 1,050 characters, unmarked: no "Table 1.1:"
  with 3 to 7 or 13 paragraphs of prose ahead of the table; caption kept at 0 to 2 and 8 to 12.
  The windows are about one paragraph wide at the edges, and depend on this prose and these fonts.
  The plan's "8 to 10 paragraphs" came from round 4's set-up and was wrong for this one.
- **A1, A2 (`break-before: avoid` on row 1, `thead { break-after: avoid }`): no effect**, caption
  lost at 3, 5, 7, 13 as with no rule. As the code says: paged.js takes break-before/after out of
  the CSS, `findOverflow` steps back one node to the thead, and hooks.js moves a break inside a
  thead past it again (review-34.md finding 1).
- **B (chef paged.js handler) and C (pagedown hooks.js patched the same way): caption at every
  count**, on row 1's page, every id printed, no row split, same page count as with no rule.
  Page images at 5 and 13 paragraphs: the page before ends after the prose, the next starts with
  "Table 1.1:", the header and row 1.
- **D (`break-inside: auto` on row 1, breaks in place): keeps the caption, but row 1 splits** at
  3, 5, 7 (rows_split = 1), and at 13 its id went missing (ids_missing = 1).
- Short-row control: caption at 10 paragraphs under every candidate.
- Verdict: B, as the gate chose; C confirms the fix belongs in pagedown's hook.

## Probe 2: the shipped handler, every candidate and #13's cases (2026-11-18)

`probe_caption_low.R` rewritten: B is now chef as shipped (`inst/js/chf_kable.js` in the
`chef-kable` dependency, loaded through `knit_meta`); every other candidate blanks that script in
the unbundled book. `results_caption_low.csv` (49 prints, 14:58-15:03Z UTC) and
`results_caption_low_cases.csv` (42 prints, to 15:06Z UTC); every print `ok`, at most 5.8 s.
The first probe's draft handler (`probe_caption_low.js`) is gone: B's numbers above came from it,
these from the shipped script.

- **row1, 0 to 13 paragraphs:** none, A1, A2 lose the caption at 3, 5, 7, 13 (identical). B and C
  print it once at every count, on row 1's page, with the page count unchanged. D splits row 1 at
  3, 5, 7 and loses row 1's id at 13. **E (`.chf-kable { break-inside: avoid }`) keeps the caption
  but moves tables that fit:** at 0 and 10 paragraphs and in the short-row control it starts the
  table a page later (page 4 for 3, 5 for 4), leaving a gap. Rejected on that ground, before the
  120-row control was needed.
- **#13's cases under B, against none:** row 1 tall and row 5 tall print identically (pages, ids,
  splits). Footnote: none loses the caption at 5 and 13, B keeps it. Two pieces: none loses it at 0
  and 13, B keeps it (the numbered piece prints on the rows' page; all 20 ids missing from the text
  both ways, as the table is marked too wide and its ids break mid-number, #13's known wrap
  consequence). 120 rows: B keeps the caption at 5 and 13, no id printed twice, same page count.
- **Heading right before the table:** the first shipped draft read `data-previous-break-after` on
  the table, which paged.js never sets there (it marks the table `data-undisplayed` and skips it);
  the heading stayed alone on the page before. Reading the heading's own `data-break-after` fixed
  it: at 5 and 13 the heading, caption and row 1 share a page.
- **Pre-existing, not B's (same under none):** with a level-2 heading right before the table at the
  chapter's start (0 paragraphs), the caption and rows 1-3 print twice, after a blank page. Filed
  as #38.
- **Row 1 fitting no page (chef marks nothing, as an estimate miss would):** both ways the report
  stops printing after row 1 (19 ids missing). B moves the table once (guard a), and that adds one
  blank page; no loop. Documented as the residual.

## Probe 3: pagedown's fix on our fork (2026-11-18)

`results_caption_low_fork.csv` (42 prints, 15:14-15:18Z UTC): F (the fork's `hooks.js` from
branch `move-empty-table-fragment`, chef's handler blanked) matches B in every case and position;
FB (fork and chef's handler) matches F, so chef's handler does nothing once pagedown moves the
table. The draft's reprex (plain `knitr::kable()`, `html_paged`, rows kept whole, 15 words in five
narrow columns of row 1): stock pagedown 0.24 printed no caption at 12 and 18 paragraphs, the fork
printed it on the table's page with the same page count. Two first tries at a reprex were rows
taller than a page (30 and 60 words), the residual case: there the fork, like chef's handler,
moves the table once and leaves a blank page.

- Fork: `NewGraphEnvironment/pagedown`, branch `move-empty-table-fragment` at `7fbf08b`, from
  upstream `main` at `847c9ea`. Draft: `NewGraphEnvironment/pagedown#1`, label `upstream-draft`.
  Nothing posted upstream.
- soul `research/upstream-projects.md` gained the pagedown entry (soul `58315114`). Yihui also
  holds our open DT issue `#1184` (no reply), so the upstream issue waits by the
  one-item-per-maintainer rule unless the owner decides otherwise.

## Plan review (review-34.md), folded 2026-11-18

Verified before folding: `rebuildAncestors` sets `data-split-from` on a resumed table
(paged.js:726); default-page.css gives section headings `break-after: avoid` and `.level1`
`break-before: recto`; the dependency joins every knit, gitbook included, where `Paged` is
undefined. Folded into the plan: guards (a) move once, (b) real content before the table, (c) no
continuation fragment, (d) a heading with `break-after: avoid` moves with the table; caption pieces
lifted into sibling tables; try/catch and a `window.Paged` check; candidate E
(`.chf-kable { break-inside: avoid }`) with a 120-row control, for the owner's CSS-first rule; a
render test placed by a fixed-height spacer with a precondition that it reached the case; the
script's order after hooks.js; packaging and the `cache = TRUE` roxygen; the page-top residual
documented; Phase 3 ports the measured patch with the guards.

## Code check: how the loop ended (2026-11-18)

| Round | Findings | Fixed | Accepted | Inside previous fix? |
|---|---|---|---|---|
| 1 | 0 | 0 | 0 | — |
| 2 | 3 (Shiny serves the dependency's whole dir; probe CSV overwrite; probe keep= silent) | 3 | 0 | n |
| 3 | 1 (move after paged.js's handlers read the page: stale contents and running heads) | 1 | 0 | n |
| 4 | 2 (heading/section steps ran once each; content guard untested, and the comments misdescribed paged.js's stop) | 2 | 0 | y (round 3's fix) |

Round 4 found defects inside round 3's fix, so the loop ended on an enumeration: every guard and
step of `inst/chf_kable/chf_kable.js` removed in turn, `test-chf_kable.R` run against each
(17:11-17:18Z UTC, on the final handler):

| mutation | tests that go red |
|---|---|
| M1 handler not registered | the low table; the moved heading's contents page; nested headings |
| M2 no "something prints before what moves" | headings opening the page: the rest still prints |
| M3 no step back to a `break-after: avoid` heading | the moved heading's contents page; nested headings |
| M4 no climb to the section a heading opens | the moved heading's contents page; nested headings |
| M5 no "not a part resumed from an earlier page" | none: unreachable, since a resumed part opens its page and M2's check already stops it |
| M6 no "a row stays on the page" check | the 120-row table starts on the page of the sentence before it |

The caption-piece step (moving the caption-only tables of a caption of several pieces) was removed
in round 4's fix: its mutation turned nothing red, and the probe printed the two-piece case the
same with pagedown's fork, which has no such step.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `length(f_hooks) == 1 is not TRUE` (candidate C) | An unbundled book lands beside index.Rmd, not in `_out`: look under `dirname(html)` |
| `let start = table;` dropped by an edit: the handler threw at run time, its try/catch swallowed it | Caught on reading the function back; the low-table test would also have gone red |
| `montage: unable to read font` | `magick a.png b.png +append out.png` |
