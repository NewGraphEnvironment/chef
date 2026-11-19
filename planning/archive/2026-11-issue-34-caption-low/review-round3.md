# Code-check round 3 on #34

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms`, without their table rows. No other
  sections: none of the stand-alone, Security or Spreadsheets/PDFs headings names something this diff
  does.
- code-check-r.md, 5 headings: "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is
  undeclared", "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "Tests
  that silently do not run", "A `data-raw/` script must load the source tree, not the installed
  package". The other 154 headings I did not read in full.
- code-check-shell.md: none read. The diff has no shell code; my own probe commands use only `git
  worktree add/remove`.
- code-check-spatial.md: none read. Nothing spatial.

## Mechanism behind the earlier findings

Each of round 2's findings came from an artifact that had more readers or writers than the code
accounted for, and the one left out acted on it silently:

- The dependency declared its files for rmarkdown's copier, but Shiny reads `src` as a whole
  directory.
- The probe's default CSV was written by every run, though only a full run produces it.
- `keep=` named a directory nobody checked, and `file.copy()` returned FALSE without a word.

So for each artifact this diff touches, I listed who reads or writes it and checked each one:

| artifact | readers / writers | verdict |
|---|---|---|
| `inst/chf_kable/` (dependency `src`) | rmarkdown's copier, pandoc's self-contained embed, the gitbook, Shiny `createWebDependency()` | fixed in round 2. The test asserts the directory holds the two files only. OK |
| **the laid-out page N, in `afterPageLayout`** | pagedown's `RepeatingTableHeadersHandler` (accounted for); paged.js core handlers registered before chef's: `StringSets`, `TargetCounters`, `Splits`, `Breaks.addBreakAttributes`, `Lists`, running elements, page-counter resets | **`StringSets` and `TargetCounters` read page N before chef's handler changes it: finding 1**. The others are harmless here. `Splits` only marks `data-split-to` on ancestors. Breaks and page resets look at the page's first element, which the content-before guard never moves. Nothing moved is an `ol` or a running element |
| the break token | pagedown's handler reads it first (its `splitTablesRefs` acts only on a `data-split-from` table, which the moved table is not). The next page's `handleBreaks` and named-page `beforePageLayout` read chef's rewritten token | OK |
| the module-level `moved` Set | paged.js re-lays pages out after a page overflows during `flow()` (`removePages(index)` then a new `render()`), and the Set outlives those destroyed pages | it could refuse a needed re-move after such a re-render. I found no trigger: paged.js waits for fonts and images before layout. Not reproduced, so not a finding |
| the probe's committed CSV and `keep=` directory | fixed in round 2. An unknown key (`befor=3`) is still silently ignored, but that only turns the run into a full run, whose output is the committed CSV by design | OK |
| the JS files the probe blanks or patches | `list.files(dirname(html))` lists the temp render's copied libs only. `stopifnot(length == 1)` guards it. The installed pagedown and chef are never written | OK |
| the test fixture (`low_before()` sizes the spacer from chef's own estimate) | the test then measures the room from the PDF and asserts row 1 prints on the page after the marker, so a fixture that missed the case fails | OK |
| `system.file("chf_kable", …)` in the two older probes | both call `pkgload::load_all()` first, so they read the source tree | OK |

## Findings

- **[severity: bug]** inst/chf_kable/chf_kable.js:145-178 (`move()`), with :180-181 (registration
  in `afterPageLayout`). When the handler moves a heading with the table, the table of contents,
  in-text page references and the running head still give the heading's old page.
  - **Why.** paged.js's core handlers are registered before any document script. Hook.trigger
  runs `afterPageLayout` handlers in registration order. So two of them read page N before chef's
  handler removes the heading:
    - `StringSets` (paged.js:~29788) reads it for the running heads.
    - `TargetCounters` (paged.js:29935) reads it for `target-counter()`. It resolves each pending
      `a[href]` against `chunker.pagesArea.querySelector(id)`, records that page, and marks the
      link `data-target-counter` so it never re-resolves. bookdown puts the section id on the
      section div, which stays on page N anyway.
  - **Measured.** Printed by `research/table-engine/probe_caption_low.R` in a detached worktree,
    case `heading`, `none` beside `B`:
    - **Running head.** At 22, 24 and 26 paragraphs, under B the heading and the caption print on
      page 6. Page 5, a right-hand chapter page, prints only prose, yet its running head reads
      "1.1 Headingmarker crossings". Under `none` the heading printed on page 5.
    - **TOC.** In a copy of the probe with `toc = TRUE` (and `lot: true`):
      - At 3 paragraphs the TOC lists "1.1 Headingmarker crossings … 1", but under B the heading
        prints on the chapter's second page.
      - At 13 paragraphs the TOC says 2, while the heading prints on the chapter's third page.
      - Under `none` the TOC matched where the heading printed both times.
    - The same path gives the off-by-one to a bookdown `\@ref()` link to the heading. pagedown's
      `.main a[href^="#"]::after` prints "(page N)" for it.
  - **What it costs.** It hits every report that puts a heading right before a `chf_kable()`
    table starting low on a page and prints a TOC or running heads, which pagedown's default
    template does. The handler trades a lost caption for page references one page early on that
    heading.
  - **Options:**
    - Do the move in a hook paged.js runs before `afterPageLayout`. `onBreakToken` fires inside
      the page's layout (paged.js:1373, :1604). The handler does not need pagedown's hide, since
      it already treats a row-less part as empty.
    - Or move only the table and leave the heading.
    - Or document it with the other accepted limits.
  - **Rule:** none (the nearest is code-check.md "A fix lands in one of two callers that share a
    harness". The handler checked its order against one other reader of the page, pagedown's
    handler, but every handler registered before it reads the same page. That is not quite a pair
    of callers.)

## Checked, not findings

- Order of the scripts: the format's dependencies (paged.js, hooks.js) come before the knit's
  (chef's). The test pins this for a self-contained file, and the probe's unbundled runs printed
  B correctly.
- Guards in `move()`:
  - A part resumed from an earlier page (`data-split-from`) returns.
  - A part that holds a row and is not hidden returns. That covers row 1 split in place, rows 1-4
    on the page, and a `pack_rows()` group label that fits.
  - A row-less part is always hidden by pagedown, and chef proceeds either way.
  - With the fork's `hooks.js`, the part is already gone, so `!frag` returns.
- `contentBefore()` can count text that does not print (display:none, `<style>`) as content.
  That matters only for a table first on its page whose row 1 fits no page (the estimate miss),
  where the accepted outcome is already one blank page.
- The test's `.DS_Store` sensitivity (`all.files = TRUE` on the source tree under `load_all()`)
  is a local nuisance, not a CI failure.
- The pagedown fork the research and CLAUDE.md cite is public, as is the
  `move-empty-table-fragment` branch.
- An aside, pre-existing and unrelated: with `lot: true` the List of Tables printed no entry for
  the chef table under `none` or B.
