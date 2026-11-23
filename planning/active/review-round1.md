# Code-check round 1: branch 55-backlog-move-3-fit-tables-in-the-paged-p (diff 7c7f4c1...HEAD)

## Checklist read

- **code-check.md**: I read all the prose under `## Mechanisms`: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it. Of the six after those (A wrapper's exit is not the work, Zero-length/empty/unset, The probe is broken before the world is, Written data outlives the fix, Serialization loses meaning silently, One fact derived twice), I read the index lines only. Rules that stand alone, Security, and Spreadsheets/PDFs: index only. Unread: about 30 headings.
- **code-check-r.md**: I read Tests that silently do not run; testthat's failure snapshots land in `tests/` and ride in on `git add -A` (the .gitignore change); One very long table cell hangs paged.js, and it presents as a Chrome timeout; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; `tryCatch(warning = )` DISCARDS the value the expression produced (the helper uses withCallingHandlers, which is correct); `R CMD check` rejects a filename containing a space (the "Courier New.ttf" copy goes to a tempdir and does not ship). Unread: about 125.
- **code-check-shell.md**: none read. The diff has no shell code. Unread: all, about 95.
- **code-check-spatial.md**: none read. Nothing spatial. Unread: all, about 115.

## What I ran

- I ran `tests/testthat/test-chf_kable.R` in full (NOT_CRAN=true, `load_package = "source"`) in a detached worktree of HEAD: 111 tests, 0 failed, 0 errors, 1 skip (the Linux-only TMPDIR test). The new print tests ran.
- In the worktree, `devtools::document()` left `git status` clean, so man/ is in sync. `tools:::.check_packages_used_in_tests()` returned nothing. I removed the worktree afterwards.
- I checked the JS's assumptions against paged.js v0.1.43:
  - `Chunker.flow()` awaits `hooks.beforeParsed.trigger(content)` before `ContentParser`. `loadFonts()` runs only after `afterParsed`, so loading the fonts first is needed.
  - `Hook.trigger` collects returned promises with `Promise.all`, so a rejection stops the flow. The handler's `.catch` is needed.
  - `wrapContent()` empties `<body>`, and `content` is a detached template fragment, so the offscreen layout in `document.body` is the only way to get computed styles.
  - `polisher.add()` runs before `flow()`, so the rewritten sheets and the `--pagedjs-*` variables exist when beforeParsed fires.
  - The selectors from `selectorsForPage()` are `.pagedjs_page[.pagedjs_named_page.pagedjs_<n>_page][.pagedjs_<pseudo>_page | .pagedjs_<n>_first_page]`, which match the class strings `textBlock()` builds and the `namedPages()` regex.
  - `:root` always carries defaults for every margin, padding and border variable, so the "no variable" throw cannot fire spuriously.
  - pagedown's `print_page()` turns `Runtime.exceptionThrown` into an R warning, so the setTimeout throw reaches R as designed.
  - pagedown's own beforeParsed hooks (hooks.js) are synchronous and do not touch tables.

## Findings

- **[severity: fragile]** inst/chf_kable/chf_kable.js:100-103, 243-258 (and 262-276). `bodyRows()` reads only the first `<tbody>`. The JS therefore measures widths only for that tbody's rows, and `setFloor()` writes the floor only on header cells and first-tbody cells. R's side covers every tbody. `chf_kable_cells()` takes `./tbody/tr/td` across all tbodies for the width, and `chf_style_cells()` writes R's floor on the cells of every tbody ("Every body of it is styled", #41). Two failures follow when the table has a second tbody, as an `escape = FALSE` cell can produce:
  - (a) R wraps the table and the JS narrows R's floor because it does not fit in the browser. Cells in the second tbody keep R's wider min-width. A column's min width is the largest across its cells, so the printed table stays as wide as with R's floor, wider than the text block. The JS has measured it as fitting. This is the "header/row too wide hangs the print, or prints past the margin" case the handler exists to prevent.
  - (b) A long unbreakable run in the second tbody is never measured, so a table only the browser would find too wide is left unwrapped.

  Only multi-tbody tables reach this. kable() itself writes one tbody, but chef explicitly supports a second one (#41). For width and floors, the JS should take its row population from the same set R styles (all tbodies at the table's own level). Row heights can stay first-tbody, as `chf_mark_rows()` counts them. I reasoned this from the code and did not reproduce it in a print.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/chf_kable/chf_kable.js:223-237. `layOut()` puts each copied table (and each caption piece) inside an extra `<div>` holder under the copied ancestors. Any report rule that relies on the table's real position does not apply to the copy, but it does apply in print: a child combinator (`.section > table`, `.level2 > table td`), or `:first-child` / `:last-child` / `:only-child` on the table. So the copy can measure at a different type size, padding or line height from the print. A table or row the print makes too wide or too tall can then go unmarked, and kept whole it hangs `chrome_print()`. pagedown's own CSS has no such rule (I grepped resources/css for `> table` and `+ table`), so this needs a report rule. The roxygen ("It does not see a rule that paged.js sets aside …, a rule for a page box, or a rule on an ancestor's id") and the JS header comment list the blind spots as complete, and this one is missing. Either append the copy straight into the innermost ancestor copy without a holder, or name the case in both places.
  - **Rule:** none

- **[severity: fragile]** inst/chf_kable/chf_kable.js:174-187. `textBlock()` measures each variable as `width: var(--pagedjs-border-<side>)`. paged.js writes `--pagedjs-border-*` from the `@page` border shorthand (`addBorderVars()` copies `border: 1px solid #000` verbatim), and `.pagedjs_area` uses it as `border-top: var(...)`. As a `width` value, "1px solid #000" is invalid at computed-value time, so the width falls back to auto, and an empty absolutely positioned div measures 0. A page with an `@page { border: … }` therefore reads a text block 2 × the border width wider and taller than the area paged.js lays out. A table that misses by up to that much is judged to fit, and a header too wide hangs the print. Rare: it needs an `@page` border. The fix is to parse the length out of the shorthand, or to measure an element given `border-left: var(--pagedjs-border-left)` and read its border width.
  - **Rule:** none

No bug-level or security findings. Read against paged.js 0.1.43 and pagedown's print_page(), the handler's control flow holds: no throw inside the hook, a promise that never rejects, the warning deferred with setTimeout, and R's marks never removed. The CSS specificity claims hold too: (0,2,3) cells and (0,1,1) caption, against Bootstrap 3's (0,1,3) and (0,0,1).

## Triage (session)

- F1 (every tbody): real. Widths and floors now read every tbody (`everyRow()`), heights the first, as R does.
- F2 (holder div): real. The copies go straight into the ancestor copies; a rule on the table's place among its siblings (`:first-child`) is stated as a limit in the JS, `?chf_kable` and research.
- F3 (`@page` border read as 0): **disproved by measurement, in the direction that matters.** paged.js 0.1.43 does write the shorthand into `--pagedjs-border-*`, but the page content it lays out is 589.2 px wide with a 20 px border, as without one; a 20 px padding makes it 549.2. Reading the border, as first done for this finding, would have marked tables that fit. The handler reads margins and padding only, and a test checks both: a 40 px padding narrows the block to 509 px (wrap), a 40 px border marks nothing.
