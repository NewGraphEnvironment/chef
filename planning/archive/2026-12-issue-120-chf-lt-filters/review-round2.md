## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); the other 25 headings not read.
- code-check-r.md: 5 headings read ("chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "Tests that silently do not run", "`expect_gt()` and friends take no `info` argument", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"); 134 not read.
- code-check-shell.md: none read (the diff has no shell); 78 not read.
- code-check-spatial.md: none read (nothing spatial); 103 not read.

Index, diff and changed files read from file.

## Findings

- **[severity: bug]** inst/chf_lt/chf_lt.js:289-295 (`onDown`, `onUp`), with the claim in its header comment at lines 26-28 and in research/table-functions.md (the "A filter box" bullet, "It gives the height back only after the press that closed the box ends") — on a touch screen the tap that closes a box still misses what it was aimed at below the table. `onUp` gives the height back in a `setTimeout(room, 0)` on the premise, stated in the comment at line 290, that "the press's click ... follows pointerup in the same task". That holds for a mouse. For touch it does not: the browser sends `pointerup`/`touchend` first and dispatches the tap's `mousedown` and `click` later, as a separate input event, so the timeout runs first, `min-height` is cleared, the content below the table moves up, and the click is hit-tested at the new layout. A phone is the narrow screen this change was written for, and tapping somewhere else is how a box gets dismissed there.
  Measured in headless Chrome through the test helpers (`filter_page(3)`, 375 px, `Emulation.setTouchEmulationEnabled`, then `Input.dispatchTouchEvent` touchStart/touchEnd at the centre of the `#below` link while the CROSSING_TYPE_DESC box was open over no rows). Control, no box open: the tap reached the link (`chfHit` 1). With the box open, 3 of 3 tries: the box closed, the link moved up 34 px, and the click landed on `<html>`, not on the link (`chfHit` unchanged). An event log showed `pointerdown`, `pointerup` and `touchend` with `min-height` still set, then `mousedown` and `click` after it was cleared. The same sequence with CDP mouse events, which is what the test "a press below the table ... reaches what it pressed" dispatches, reached the link, and so did `Input.synthesizeTapGesture`, which sends the whole tap at once. So the test is green only because its input never takes the touch path. The fix is to give the height back after the click that follows the press, or after a short fallback when no click comes, not in the task after `pointerup`. Round 1's edits do not touch this: it rewrote the header comment's sentence on when the room is measured, but the claim that the height is given back after the press ends was already in it.
  Probe scripts: two R scripts in the reviewer's scratch folder (a touch tap, and a tap with its event log), not kept.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

The private-text check of the added lines found nothing. It searched for home paths, host names, local env files, tunnel ports and private repository names.
