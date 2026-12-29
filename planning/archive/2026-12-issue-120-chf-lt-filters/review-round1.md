# Code check, round 1 (branch 120-backlog-move-16-chf-lt-filters-on-a-pkgd against origin/main at 56f2939)

## Checklist read

- `code-check-r.md`: read 9 headings ("Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`expect_gt()` and friends take no `info` argument"; "Shiny serves a dependency's whole `src`"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "Inserting a helper between a roxygen block and its function rebinds `@export`"); 130 not read.
- `code-check-shell.md`: no heading read (the diff has no shell); 78 not read.
- `code-check-spatial.md`: no heading read (the diff has no spatial code); 103 not read.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; 25 other headings not read.

Index, diff and changed files read from file.

## Findings

- **[severity: bug]** inst/chf_lt/chf_lt.js:241-288 and 327-334 — `room()` measures an open box only when a box's `hidden` changes (the `pops` MutationObserver) or when an open box changes **size** (`boxRo`). A box can also **move** while it stays open and keeps its size: lt's table has automatic layout (it fixes column widths only after a resize drag), so when the open box's own filter changes the rows, the columns are laid out again and the header cell holding the box moves sideways (and the header row can change height). The `translateX` chef worked out for the old position stays, and nothing measures it again. Reproduced in headless Chrome at 375 px with a scratch probe: a three-column table, `cols_freeze_left = 0`, its first column a 45-character word with a long spaced label, its second column `kind` with a checklist. When the box opened, lt had turned it to its cell's right edge and chef had shifted it `translateX(-152.938px)`, so it covered 206 to 360 px, inside the wrapper (15 to 360). After every `kind` choice was unticked in that open box (no rows left), the cell moved about 280 px to the left, the shift stayed at -152.938 px, and the 154 px box started at -73 px: about 88 px of it lay left of the wrapper's edge and off the screen, where no sideways scroll reaches (`elementFromPoint` near its left edge no longer hit the box). The checklist's tick boxes sit in that part, so the reader cannot tick back the choices they just unticked. This is the case the branch exists to fix: the NEWS bullet says the box "now open[s] whole however few rows a filter leaves" and that "a wide box could start past the table's left edge" before. The same gap applies to `min-height` when a row change makes the header taller under an open box (not reproduced). The tests do not reach it: in "a box stays whole when its own choices are all unticked", the box being emptied belongs to a column that is not shifted, or that does not move when the rows go. A remedy would re-run `scheduleRoom()` from the existing `own` MutationObserver or the `ro` ResizeObserver while `shown` is non-empty. Either fires on a redraw and on a label cell resizing.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

Checked and found nothing in these:
- lt's document `pointerdown` close handler is a bubble-phase listener (lt's `on()` is a bare `addEventListener`), so chef's capture listener sets `pressed` before lt hides the box.
- lt places a box through `style.left`/`style.right` and never sets `transform`, so chef's `transform` writes do not clobber lt's.
- The new `z-index: 4` rule outranks lt's scoped `z-index: 3` rule. lt writes `@scope{:scope{...}}` with no prelude, which gives `&` the specificity of `:scope`: (0,5,1) against (0,3,1).
- `.lt-wrap.chf-frozen > table` outranks pkgdown's `main table`.
- A synthesized touch tap (`Input.synthesizeTapGesture`) on the link below the table, with a box open, reached the link while `min-height` was still set.
- The roxygen example runs (`devtools::run_examples(start = "chf_lt")`).
- Every package the new tests reach with `::` is declared.
- No `info =` is passed to `expect_gt()` and its siblings.
- Private text: the added lines hold no home paths, host names, private repository names or local env file names.
