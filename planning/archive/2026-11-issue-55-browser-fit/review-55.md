# Plan review for chef #55

Plan agent, spawned 2026-11-22T21:33:47Z, delivered about 12 min later (read-only; written here by the
session). Verdicts after probing each claim follow the findings.

## Findings (as delivered, condensed)

- **B1 Blocker: web fonts are not loaded at `beforeParsed`.** paged.js 0.1.43 `Chunker.flow` runs
  `beforeParsed`, then `afterParsed`, then `await this.loadFonts()`; offscreen clones lay out in the
  fallback font. pagedown's `default-fonts.css` imports Old Standard TT for `body`. Fix: an async
  hook that loads the unloaded faces first (`Hook.trigger` awaits a returned promise), catching
  everything, since a rejected promise hangs the print. Test with a local TTF via `@font-face`.
- **S1 Assumption (hang risk): a 3-line margin does not bound the gap** between a row alone and as
  printed: a following row's long unbreakable token narrows the tall row's column. Build an
  adversarial fixture; if it hangs, the owner chooses (option: measure near-limit rows inside the
  whole table laid out at the text width, one layout per table).
- **G1** A table R already wrapped is never re-checked; R's px floors sized for a wrong
  `chef.width_paged` can still overflow. Re-check and narrow its floors.
- **G2** Ancestor copies: keep every attribute but `id` (style, lang, dir); compare against the width
  available inside the ancestors, not the bare text block.
- **G3** During `beforeParsed` paged.js has removed rules with `+` or `-of-type` (re-inserted in
  `afterParsed`), and page-scoped rules never match offscreen. State as a limit.
- **G4** Text block: subtract `--pagedjs-padding-*` and `--pagedjs-border-*`; pagedown puts every
  `.level1` on the named page `chapter`, so state the named-page limit precisely.
- **G5** Captions in several pieces: the browser lifts kable's nested tables into sibling
  `table.chf-kable`; skip tables with no rows, count preceding caption pieces against row 1, name
  the table by all pieces.
- **G6** `line-height: normal` gives NaN: fall back.
- **G7** Floor only `thead`/`tbody` cells, never `tfoot` or nested tables; count rows in the first
  `tbody`, as `chf_mark_rows()`; apply floors to clones before the height pass; `finally` cleanup.
- **G8** Bisection cost is affordable; batch the layouts.
- **O1** Probe re-runs after Phase 3 mix R's marks with the handler's: keep Phase 1's CSV.
- **O2** With the handler in, dropping the padding rule may not redden a #51 test unless it asserts no
  `chef:` warning and no wrap.
- **A1** "Knit silent" must be read from the document (the draft does).
- **A2** Add #51's width hang: the 120-row 13-column table at 9 px under `bsTable` prints with no
  `chef:` warning. Pitch arithmetic: Bootstrap collapses borders, so chef's pitch is ~11.0 pt, not
  11.8; derive from the plain run or loosen.
- **A3** Assert no `chef:` warning on the default-typography and #34 print tests, so a false mark
  cannot silently stop them testing what they test.
- **A4** The width test's premise (rows 119/120 alone on the last page) may move without the knit
  warning block above the table.
- **A5** No test of the failure path.
- **A6** Say which tests are expected red on `scaffold`.
- **Scope** One PR is reasonable; file follow-ups naming move 3 for what is not done here.

## Verdicts

- B1: **confirmed** (`paged.js:2562-2585`; `Hook.trigger` at `:358-378` pushes a returned promise).
  Taken.
- S1: plausible; **a fixture decides it** (Phase 3 checkbox). If the alone-measure with the 3-line
  margin hangs on it, the choice goes to the owner with the numbers.
- G1, G2, G5, G6, G7, G8: taken. G1 narrows an R floor, never removes a class: within gate
  decision 1.
- G3: taken as a stated limit.
- G4: taken, and beyond it: paged.js classes a named page `pagedjs_named_page pagedjs_<name>_page`
  (`:28231-28235`), so the handler reads the named pages the stylesheets define as well (pagedown's
  `chapter` sets no margins of its own).
- O1: taken (Phase 5 does not re-run the probe).
- O2, A2, A3: taken. A3 goes in the render helper, so every paged print test fails on an
  unexpected `chef:` warning.
- A4: checked when the tests run.
- A5: taken as a manual mutation (a throw inside the measure), recorded in findings, not a test: a
  failure hook in shipped code would be surface for tests only.
- A6: the expected-red list is in progress.md with the red run.
