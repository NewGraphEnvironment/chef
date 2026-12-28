# Code check, round 3 (#120)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms`, plus "Do not edit files a long test run is reading" and "Documentation Staleness"; 23 headings not read.
- code-check-r.md: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Shiny serves a dependency's whole `src`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "`pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; 129 headings not read.
- code-check-shell.md: none read (the diff adds no shell); 78 not read.
- code-check-spatial.md: none read (no spatial code); 103 not read.

Index, diff and changed files read from file.

## The mechanism behind rounds 1 and 2

The script works out the state it protects from a sequence of events it expects, instead of
reading that state when it acts. Round 1 assumed an open box's place changes only when it opens,
closes or changes size. Round 2 assumed a press ends at `pointerup`. Round 3 finds the same
assumption in what replaced it: one press at a time, held in one `pressed` flag and one fallback
timer, and every press ending in `pointerup` or `pointercancel`.

Every place the mechanism reaches in this diff, with what was checked (headless Chrome probes
through the test helpers, chef at this branch's HEAD, lt 1.0):

| reach | verdict |
|---|---|
| Measured when the box opens or closes (`pops`, the `hidden` MutationObserver) | holds |
| Measured when the box changes size (`boxRo`) | holds (tests) |
| Measured when the table is redrawn, or the table, wrapper or a frozen label cell changes size (`scheduleMark`; round 1's fix) | holds (tests). Probe: box open at 375 px, window narrowed to 320 px, 25 of 25 points before and after |
| Wrapper scrolled sideways while a box is open (no observer fires) | the box moves with its column, as the column's content does. Not a finding |
| Wrapper moved sideways on the page without resizing, against the clamp to the window (`innerWidth`) | not probed. Needs a page wider than its window. Not a finding |
| Height held through a press that closes a filter box (`pointerdown`), mouse and touch (round 2's fix) | holds (tests) |
| lt's column menu, which closes on `click` rather than `pointerdown` | holds. Probe at 375 px, menu open over no rows: the link moved 262 px, a mouse press reached it (1 of 1), and so did a touch tap (1 of 1). The height came back each time |
| Escape | holds (test) |
| A press that ends in no click (right button, released) | holds. The height came back after the 1 s fallback |
| A press that ends in no click, followed by a second press within 1 s | **finding 1** |
| A press with no `pointerup` and no `pointercancel` | **finding 2** |
| `chf_lt.css`: the `:has()` raise of a frozen header cell, and `display: table` under `.chf-frozen` | these read state, not events. Probe: the test page's table sits inside `<main>`, so pkgdown's rule really reaches it (the premise of `pkgdown = TRUE`) |
| `gone()`: document listeners removed once the table has left the page | holds. The next press's `pressOver()` calls `room()`, which calls `gone()` |

## Findings

- **[severity: bug]** inst/chf_lt/chf_lt.js:291-308 — one press's 1 s fallback timer gives the height back while a later press is still down, so that press's click lands on the moved page. `onDown()` only sets `pressed`. It leaves the timer an earlier press started in `onUp()`, which is cleared only by the next `pointerup` or a click. Steps: a press that sends no click (a touch drag on lt's range-slider thumb inside the box, which is `touch-action: none`, or a middle-button press), then within that second a press on something below the table. That press's `pointerdown` closes the box. If the press is still down when the timer fires, `pressOver()` clears `pressed` and gives the height back under the pointer. Measured at 700 px with the box open over no rows. Press 1 was the middle button inside the box, so the box stayed open. Press 2 was on the link below the table, held 0.4 s. With press 2 starting 0.85 s after press 1 ended, the link moved up 34 px (y 280 to 246) during press 2 and its click missed (`window.chfHit` stayed 0). Starting 0.2 s after, the click reached it (1). The window is narrow (the press must be down when the timer fires), but this is the click miss round 2 fixed. This is in round 2's change (2), and it falsifies the header comment's "after the press that closed one ends with its click" (round 2's change (3)) and the research sentence on giving the height back (change (4)). A new press should supersede the old one's wait: `clearTimeout(noClick)` in `onDown()`.
  - **Rule:** none

- **[severity: fragile]** inst/chf_lt/chf_lt.js:291-308, 261-264 — a press that sends `pointerdown` but neither `pointerup` nor `pointercancel` leaves `pressed` true. The height is then held with no box open, even after a box is later closed with Escape, until the next press completes with its click. lt closes a box on any `pointerdown` outside it, whatever the button. A right-click whose release the browser's native context menu takes is the likely real case. Chrome on macOS, including a two-finger trackpad tap, is reported to send no `mouseup` there; this was not verified here, since headless Chrome shows no menu. Measured by withholding the release through the DevTools protocol at 375 px. After a right-button press with no release, the box closed and `min-height` stayed `180px` with no box open. A box then opened and closed with Escape left it at `180px` too. It was given back only by the next full press. Nothing is pressed in the wrong place: the page keeps blank space under the table that it should not. This is in round 2's change (2). Handling `contextmenu` as the end of a press (it never brings a click) would cover the likely case.
  - **Rule:** none

No private text found in the added lines (kinds searched: home paths, host names, private repository names).
