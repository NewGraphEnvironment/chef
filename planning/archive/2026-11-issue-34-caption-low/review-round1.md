# Code-check round 1: #34 (branch diff c00606a...HEAD)

## Checklist read

- code-check.md: by heading. Read the prose of all 14 H3s under `## Mechanisms`, table rows skipped. None of the 20 headings under "Rules that stand alone", Security, or Spreadsheets and PDFs was read in full; their index lines were checked against the diff.
- code-check-r.md: by heading. Read 4 sections: "One very long table cell hangs paged.js, and it presents as a Chrome timeout"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "Tests that silently do not run". The rest (about 155) were checked from their index lines only.
- code-check-shell.md: by heading, 0 sections read. The diff has no shell code.
- code-check-spatial.md: by heading, 0 sections read. The diff has no spatial code.

## Clean

No issues found.

### What was checked, and how

- **inst/js/chf_kable.js against paged.js 0.1.43 and pagedown 0.24's hooks.js** (installed copies):
  - `breakToken` is the same object as `page.endToken` (Page.layout), so changing `node`/`offset` in `afterPageLayout` reaches the next page's `handleBreaks()` and `page.layout()`.
  - `rebuildAncestors()` puts `data-split-from` only on ancestors, never on the start node. So after a move the table on the next page carries no `data-split-from`, and pagedown's `layout()` hook adds no second header.
  - `data-break-after` is written on source elements by `processBreaks()`, which is what the heading walk reads. `.section > h2 { break-after: avoid }` comes from default-page.css.
  - `.pagedjs_page_content` exists in this paged.js.
  - The handler's return paths for an ordinary table were traced: a break between rows, a table that fits whole, a break inside a row 1 that chef marked too tall, a resumed fragment, and a footer row that does not fit. Each returns before it changes anything.
- **htmlDependency served from the package root with `all_files = FALSE`.** In htmltools 0.5.9, `copyDependencyToDir()` copies only `script` and `stylesheet` and creates the `css/` and `js/` subdirectories. Under `load_all()`, pkgload's `system.file(package = "chef")` shim returns `<root>/inst`, and both files resolve there. Installed, they sit at the package root. `inst/js` is not in `.Rbuildignore`.
- **Tests were run in a detached worktree at HEAD, with Chrome, against the 4 new tests:** 17 expectations, 0 failed, 0 errors. Bug restored, with `inst/js/chf_kable.js` blanked: "a table starting low on a page keeps its numbered caption" failed twice (caption count 0; caption not on row 1's page). The dependency test also failed. So the main test does catch the defect. Worktree removed afterwards.
- **Test dependencies:** pdftools, withr and knitr are all declared. The dependency test reads files through `system.file` paths that exist in the installed layout.
- **Probe script** (research only, excluded from the tarball): read in full. `!cand %in% x` parses as `!(cand %in% x)`. The `F`/`FB` precondition and the regexes that find the unbundled files look right.

### Notes (not findings)

- Each loop guard in the handler (the `moved` set and `contentBefore`) is enough on its own to stop the repeated move in the fixture of "a first row that fits no page is moved once". So deleting either one alone leaves that test green, and only deleting both makes it time out. The test comment says "those guards", plural, so it claims nothing false. Mentioned only for the mutation table.
- When a level-2 heading with `break-after: avoid` is the first thing on a page and the table follows it, nothing moves (the guard sees no content before the heading). If row 1 then misses that page, the caption is still lost, as before the change. This is not a regression. The handler's comment states the rule ("a heading moving with it, is the first thing on its page").
