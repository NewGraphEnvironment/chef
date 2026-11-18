# Review of planning/active/task_plan.md (#34)

I read the plan and the issue text, plus R/chf_kable.R, inst/css/chf_kable.css, the test helper and tests, review-round4.md, research/table-engine.md, and pagedown 0.24's hooks.js, paged.js (0.1.43) and default-page.css. Nothing was edited or rendered.

While I was reviewing, three untracked files appeared: `research/table-engine/probe_caption_low.{R,js}` and `results_caption_low.csv`. At the start `git status` was clean, so Phase 1 is running in parallel. I reviewed `probe_caption_low.js` as the current draft of B. The CSV is used below as evidence.

## Bottom line
- **Candidate A cannot move the table.** The code alone settles this, so the probe only confirms it.
- **Candidate B is feasible** in either `afterPageLayout` (the probe's choice) or `onOverflow`.
  - `onBreakToken` alone is not enough.
  - B needs four guards the plan does not specify:
    1. Move each table at most once.
    2. Only move when there is real content before the table on the page.
    3. Never move a continuation fragment.
    4. For a caption in several pieces, also move the caption-only table in front.
  - Without them, a table at a page top either produces pages without end or quietly drops the rest of the report.
- **The render test can reach the bug only by luck of the fonts.** It needs a check that it reached the case, or a placement that does not depend on fonts.

## Findings

### 1. Assumption: Candidate A is impossible, settled by the code (plan:18-21, :50-51)
- paged.js takes `break-before`/`break-after` out of the CSS it hands to Chrome (`Breaks.onDeclaration`, paged.js:28776-28800, `dList.remove`). Chrome's own layout never sees `break-before: avoid`.
- The rule survives only as `data-break-before="avoid"` on row 1. Its neighbour is found with `displayedElementBefore` (paged.js:28828-28838), which returns the thead.
- `findOverflow` reads that attribute only on the node it finds overflowing (paged.js:1662, 1675-1683), and it steps back one node only (`prev = breakAvoid && nodeBefore(node, rendered)`, :1676). For row 1 that one step lands on the thead (paged.js:647 climbs through tbody to its previous sibling).
- hooks.js:580-584 then moves any break inside a thead on to the node after it, which is the tbody. That is the same token as today, so `hideEmptyTables` (hooks.js:592-605) hides the fragment as before.
- The overflowing node is probably the tbody, not the tr. A1's attribute sits on the tr, so A1 may never be read at all.
- A2 (`thead { break-after: avoid }`) puts `data-previous-break-after` on the tbody. That gives the same thead → tbody result.
- The tests' `caption { break-after: avoid }` (helper-render.R:50, default-page.css:166-170) already does this to the thead, which is why it never helped (round 4, row 73).
- **Action:** keep A1/A2 as a confirmation in the probe, and do not let A hold up B.

### 2. Gap: one CSS candidate is missing, `.chf-kable { break-inside: avoid }`
- paged.js leaves `break-inside` in the CSS (only break-before/after/page are taken out, :28776-28780), so Chrome applies it.
- If Chrome pushes the whole table into the next column, the table's left edge is past the column, and `findOverflow` selects the table itself (:1662, 1686-1689). The token then becomes the table, and the whole table moves.
- But the rule moves every table that does not fit below the prose, not just the empty-fragment case. For a table taller than a page, Chrome either pushes it (so every long table after prose starts a new page) or breaks inside it (so the bug stays).
- "CSS first" is the owner's rule, so probe this with a 120-row table placed mid-page as a control, and reject it on stated grounds.

### 3. Blocker for B as worded ("moves the break token to the table"): which hook, and what it must do
- **`onBreakToken` alone is wrong.** It fires at paged.js:1604, but `removeOverflow` then cuts the original range (`this.removeOverflow(overflow, …)`, :1623; `extractContents`, :1843-1849). The caption and thead stay on page N, and the whole table also prints on N+1.
- **`onOverflow`** (paged.js:1594) is clean. Return a Range with `setStartBefore(renderedTable)` and `createBreakToken` turns it into the source table (:1576-1583). The fragment is then removed rather than hidden.
  - It is called even when there is no overflow (`overflow` undefined, :1591-1599). It is also called on every 1,500-character check, so it must be cheap and handle undefined.
- **`afterPageLayout`** (the probe's choice) also works.
  - Mutating the token takes effect: the chunker reuses that same object (paged.js:2739-2755), and pagedown relies on this at hooks.js:583.
  - It runs after pagedown's handler only because chef registers later. Handlers run in registration order (Handler constructor :26444-26455, `Hook.trigger` :366-385, `registeredHandlers` :30868).
  - chef's dependency lands after `paged`/`hooks.js`: rmarkdown's `html_extras_for_document` puts format dependencies before `knit_meta`, and pagedown adds its dependency in `pagedown_dependency()`. The probe instead injects B through `after_body` (probe_caption_low.R:126), not the shipped path in `<head>`.
  - **Action:** add a test that, in the paged HTML (`print = FALSE`), chef's script tag comes after hooks.js.
- **Failure modes differ, which bears on the choice.**
  - If the guard fails under `onOverflow`/`onBreakToken`, the next page starts at the table and the new token equals the old one. Then paged.js:1611-1613 skips the removal, `renderTo` returns `undefined` (:1353-1356, :1274-1277), and the chunker loop stops (:2739). The rest of the report is dropped with no error.
  - If the guard fails under `afterPageLayout`, pages go on without end, with no equality check at chunker level, until `chrome_print()` times out. That at least fails loudly.
  - Whichever hook you pick, record this in findings.md.
- **Handler hygiene:**
  - Wrap the body in `try/catch`. An exception in a hook stops `Hook.trigger`/`triggerSync` (:369-384) and with it the whole layout.
  - Register only `if (window.Paged)`. The dependency is added in any knit, gitbook included (R/chf_kable.R:192-194), and there `Paged` is undefined, so the script would throw a ReferenceError.

### 4. Gap: B's guards (where the plan says only "check what it does beside pagedown's own handler", plan:52-55)
- **(a) Move once per table.** Keep a Set of moved `data-ref`s. This breaks the loop whatever the geometry.
- **(b) Real content before the table.** Check this structurally: printable text or a replaced element in the page wrapper before the table, ancestors not counted. Otherwise you get a blank page, for example a chapter start (`.level1 { break-before: recto }`, default-page.css:143-146) where the table is the first thing in the section.
- **(c) Never a continuation.** Skip a fragment with `data-split-from`, which `rebuildAncestors` sets on a table resumed from an earlier page (paged.js:726). Pointing such a fragment's token at the source table would reprint the table from row 1: duplicate rows, then a loop. This is what a table taller than one page needs.
- **(d) A heading before the table.** default-page.css:150-152 gives headings `break-after: avoid`, so the table carries `data-previous-break-after="avoid"`. Moving only the table leaves the heading alone at the foot of page N. `findOverflow` itself takes that one step back (:1675-1676), so B should too: move from the heading, and run guard (b) before the heading.
  - This is what the plan's "(or the element before it)" should mean. Do not step back to an ordinary paragraph.
- **The probe JS's own guard is fragile** (probe_caption_low.js:24-26, `frag.top - area.top < 1`):
  - pagedown has already made the fragment `position: absolute` (hooks.js:598-599), so the measurement reads an absolutely positioned box's static position.
  - A report rule such as `table { margin-top: 1em }` puts a table at a page top more than 1 px down. The guard then passes and the move repeats forever.
  - It is also unchecked whether Chrome's table rectangle includes the caption.
  - **Action:** replace it with (a) plus (b).

### 5. Gap: a caption in several pieces
- The browser lifts the inner table out, so the caption pieces sit in sibling tables, not nested ones (R/chf_kable.R:222-224, :585-587; research/table-engine.md:663). The probe JS's "outermost chf-kable table" loop (probe_caption_low.js:11-15) therefore never finds the caption table.
- pagedown hides only tables that are ancestors of the token (hooks.js:570-575), so the caption-only table in front stays visible on page N. Today that piece may not even be lost, which means a two-piece render test would pass before the fix.
- B must remove the caption-only `.chf-kable` siblings in front together with the rows table, start the token at the first of them, and run guard (b) before that one.
- **Probe:** record which piece carries "Table 1.1:", and check that each lifted table carries the `chf-kable` class.

### 6. Assumption: what B does to a marked row 1 (#13)
- A marked row 1 breaks in place, so the token falls inside row 1 and the fragment holds a row. B does nothing there, and #13's behaviour is kept.
- B does take over the narrow band where the break falls on row 1's first cell (hooks.js:597, the `refEquals` clause; round 4 found the table moving whole at 13-14 paragraphs). The probe re-run covers this.
- **Keep #13's `:first-child { break-before: auto }` rule** (chf_kable.css:22-26). With a forced break before row 1, `shouldBreak` fires again on the next page, because the caption counts as rendered content (paged.js:1285, :1384-1395). B would just move the table again, or with guard (a), hide the caption once more. Say in the plan that this rule stays.

### 7. Acceptance: the render test may not reach the bug on CI (plan:66-71)
- The in-progress CSV shows the caption lost at `before` = 3-7 and 13, and kept at 1-2 and 8-12. The edges are one paragraph wide.
- The plan's "expect no caption at 8 to 10 paragraphs" (plan:49) is already wrong for this probe's prose.
- CI prints too (helper-render.R:75-77), with other fonts (no Helvetica). The table can fall outside the window, and the test then passes both before and after the fix. In the 13-14 zone the whole table moves on its own, so "caption present" passes with no fix at all.
- **Fix (either or both):**
  - Place the table with a fixed-height spacer (for example `<div style="height:Npx">`) rather than prose.
  - Add a precondition from `pdftools::pdf_data`: the space left below the last element before the table must exceed caption + header but fall short of caption + header + row 1. If it does not, fail with "fixture did not reach the case".
- **Add assertions:**
  - "Table 1.1:" appears exactly once.
  - The trailing cross-reference ("again") prints, so nothing was dropped.
  - No page holds only the running header or footer.
  - The page count is at most baseline + 1.

### 8. Gap: no test reaches B's own hazards
- "A table at a page top" in plan:60 is #13's marked-row case, which splits in place and never reaches the loop guard.
- To reach it, force an unmarked row 1 that does not fit even at a page top. Raise `options(chef.height_paged=)` a little so chef does not mark the row, or put a footnote on the page: pagedown's footnotes float inside the text flow (hooks.js:250-258), so the page has less room.
- Assert that the print finishes in normal time, "again" prints, and no page is blank. This test passes on the scaffold tip; its restore-the-bug step is removing the guard.

### 9. Gap: the dependency's packaging (plan:72-73)
- `chf_kable_dependency()` uses `src = system.file("css")` (R/chf_kable.R:771-777). Either put the JS in `inst/css`, or give it a narrow directory of its own.
- Do not point `src` at the package root: `all_files = TRUE` would copy the whole installed package into every gitbook's `_files` folder.
- Roxygen (R/chf_kable.R:79-81) says only the stylesheet stays behind with `cache = TRUE`. The script will too, so update it.
- Besides the unit test that the dependency carries the script, test that the script's registration checks `window.Paged`.

### 10. Ordering
- Run C on the fork's branch, or port the probe's text patch (`patch_hooks`, probe_caption_low.R:62-90) word for word into Phase 3. That way the upstream fix is the code you measured.
- The Phase 3 fix "move rather than hide" (plan:83-85) must carry guards (a)-(d) and remove the fragment. Otherwise the draft proposes code that loops.
- Re-run #13's cases on B **as shipped** (in `<head>` through `knit_meta`), not through `after_body`.
- Check the script order (finding 3) before Phase 2 relies on pagedown's `visibility: hidden` verdict.

### 11. Assumption: fit with a future pagedown fix
- If pagedown upstream starts moving the table itself, chef's handler must do nothing. The token will already be the table, which is no longer on the page, so `frag` will be null.
- Test B together with the fork's hooks.js.
- B also depends on paged.js 0.1.43 internals (hook names, `data-ref`, `data-split-from`). With `try/catch` and the `Paged` check it fails safe. Note this in findings.md.

### 12. Scope
- The Phase 3 homework writes to soul's `research/upstream-projects.md`, which is another repo with its own commit, and nothing in Validation covers it.
- The fork and its labelled issue are public writes, approved by the owner. Keep "posting nothing upstream" explicit.
- Leave redesigning #13's marked row 1 (finding 6) out of #34.

### 13. Acceptance: residuals and the plan's Verification (plan:111-113)
- Add these to the Verification:
  - Caption exactly once, no blank page, nothing dropped (the "again" cross-reference), print time normal.
  - Two-piece caption: the numbered piece on row 1's page.
  - A heading before the table is not left alone, or the case is accepted and documented.
  - A 120-row table starting low moves whole with no duplicated rows.
  - The web book is unaffected.
- **Document the remaining case** in the roxygen (R/chf_kable.R:29-38) and CLAUDE.md: a table at a page top whose row 1 does not fit still prints without its caption. This can only happen through an estimate error, a page shortened by footnotes, or a wrong `chef.height_paged`. #13's threshold (R/chf_kable.R:250-255) assumes the full text block.
- Leaving the fragment hidden rather than removed would also be wrong for pagedown's page numbers. Target counters take the first id match across all pages (`chunker.pagesArea.querySelector`, paged.js:29935-29950). A hidden copy of the caption on page N would give the list of tables and the cross-references page N. Removing the fragment (as the probe JS does at :30) avoids this; keep it.

### Critical Files for Implementation
- /Users/airvine/Projects/repo/chef-4/research/table-engine/probe_caption_low.js (the B draft: guards, the caption-pieces case, try/catch, `window.Paged` check)
- /Users/airvine/Projects/repo/chef-4/R/chf_kable.R (`chf_kable_dependency()` at :771, roxygen :13-15, :29-38, :79-81)
- /Users/airvine/Projects/repo/chef-4/inst/css/chf_kable.css (keep the :22-26 first-child rule; comments)
- /Users/airvine/Projects/repo/chef-4/tests/testthat/helper-render.R (placement argument, precondition, script-order check)
- /Users/airvine/Library/R/arm64/4.5/library/pagedown/resources/js/hooks.js (:566-605, the handler B must match and the fork patches)

