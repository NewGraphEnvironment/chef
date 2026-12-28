# Code check, round 4: terminal enumeration (#120)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); the other 25 headings not read.
- code-check-r.md: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "Shiny serves a dependency's whole `src`"; 133 headings not read.
- code-check-shell.md: none read (the diff adds no shell); 78 not read.
- code-check-spatial.md: none read (no spatial code); 103 not read.

Index, diff and changed files read from file.

## Enumeration

Built from the code of `inst/chf_lt/chf_lt.js` at this branch's HEAD (3bc380d) and lt 1.0's
`lt-interactive.js` (a filter box closes on a document `pointerdown` outside its `span.lti-pop`
or on Escape, and toggles on a click of that span; the column menu closes on a document `click`
outside it or on Escape; both are bubble-phase listeners on the document, so chef's capture
listeners run first). Measured in headless Chrome through the test helpers (`filter_page(3)`,
the CROSSING_TYPE_DESC box opened over no rows after BARRIER_RESULT_DESCRIPTION emptied the
table, a link below the table counting its clicks; 375 px unless noted). "Height" is the
wrapper's inline `min-height`: 180px held, or "" given back. Set size: 58 rows (A 19, B 23, C 16).
One row fails (B7).

### (A) Listeners, observers, timers, frames and state the diff added or changed

| # | item | depends on | add has its remove in `gone()` | verdict |
|---|---|---|---|---|
| A1 | `ro` ResizeObserver (table, wrapper, frozen label cells), callback `scheduleMark` | sizes; its frame now also calls `room()` while a box is open (round 1) | `ro.disconnect()` | holds |
| A2 | `own` MutationObserver on the table's subtree | lt's redraws | `own.disconnect()` | holds |
| A3 | `page` MutationObserver (unchanged) | page attributes and nodes | `page.disconnect()` | holds |
| A4 | `mq` change listener (unchanged) | colour scheme | removed | holds |
| A5 | `transitionend` (unchanged) | colour easing | removed | holds |
| A6 | `boxRo` ResizeObserver on each open box | box size | observed in `room()` on open, unobserved on close, `boxRo.disconnect()` | holds |
| A7 | `pops` MutationObserver on `hidden` in the wrapper's subtree | a box or menu opening or closing | `pops.disconnect()` | holds |
| A8 | `pointerdown` capture, `onDown` | start of a press | removed with the same capture flag | holds |
| A9 | `pointerup` capture, `onUp` | release | removed | holds |
| A10 | `pointermove` capture, `onMove` | a mouse with no button held | removed | holds |
| A11 | `click` capture, `pressOver` | the press's click | removed (loop over `pressEnds`) | holds |
| A12 | `pointercancel` capture, `pressOver` | a cancelled press | removed | holds |
| A13 | `contextmenu` capture, `pressOver` | a native menu | removed | holds |
| A14 | `keydown` capture, `pressOver` | any key | removed | **fails, B7**: an auto-repeated keydown of a modifier held from before the press |
| A15 | `noClick` timer (1 s after release) | a press with no click | cleared in `onDown`, `onUp`, `pressOver` and `gone()` | holds |
| A16 | `setTimeout(room, 0)` in `pressOver` | after the click's dispatch | not tracked; `room()` calls `gone()` first | holds |
| A17 | frame in `scheduleMark` (`pendingMark`) | batching | `markAll()` and `room()` call `gone()` | holds |
| A18 | frame in `scheduleRoom` (`pendingRoom`) | batching | `room()` calls `gone()` | holds |
| A19 | state: `shown`, `pressed`, the wrapper's inline `min-height`, each box's inline `transform` | written only by `room()`, `onDown`, `pressOver` | `gone()` leaves `min-height` as it was | holds. Measured: a table removed alone from a wrapper that stays kept 180px for good; no lt path removes the table alone (`LT.render()` replaces its container's whole content, a Shiny re-render the output), so it is not a finding. A box's `transform` is reset whenever it is no longer open |

### (B) Presses

| # | press | measured | verdict |
|---|---|---|---|
| B1 | mouse, primary, click on the link | link reached (1), height held through the press, "" after | holds |
| B2 | pen (`pointerType: "pen"` through `dispatchMouseEvent`), click on the link | reached, "" after | holds |
| B3 | mouse, secondary, on the link (macOS order: `contextmenu` at the press) | box closed, height 180px at the press, "" after `contextmenu` while still held; no click, as expected; `auxclick` at release lands on the moved page, which has no default action for that button | holds |
| B4 | mouse, middle, on the link | 180px at release (so its `auxclick`, sent with the release, lands on the link), 180px at 0.5 s, "" at 1.3 s | holds |
| B5 | mouse, primary, pressed on the link and dragged away | Chrome starts a link drag and sends `pointercancel`; height given back during the drag; no click | holds (nothing is clicked) |
| B6 | Shift held, primary click on the link, no key event during the press | reached, height held | holds |
| B7 | Shift held, primary click on the link, an auto-repeated Shift `keydown` during the press | **missed** (0), height "" before the release | **fails** (finding 1) |
| B8 | Ctrl+click on macOS (a secondary press there) | `contextmenu`, no click | holds |
| B9 | touch tap on the link | reached, "" after | holds |
| B10 | touch drag (scroll) from the link | `pointercancel` after 23 ms, height given back during the scroll, no click | holds |
| B11 | touch held 1.5 s on the link | 180px held, click on release reached the link | holds |
| B12 | two fingers (one on the link), one lifted, the other lifted 1.2 s later | the 1 s timer gave the height back while a finger was down; neither finger produced a click | holds (nothing is clicked) |
| B13 | double tap on the link, 0.15 s apart | first tap reached the link; the second lands where the page then is | holds |
| B14 | touch tap on a checklist item inside the box | box open, height held, 25 of 25 points | holds |
| B15 | mouse press on a checklist item inside the box, then Escape | box open, 25 of 25; "" after Escape | holds |
| B16 | a second press within 1 s of a press with no click | (round 3's test) | holds |
| B17 | a press with no release, ended by a key or a mouse move | (round 3's test) | holds |
| B18 | keyboard: Enter on the focused link, box open | reached; lt leaves a filter box open on a keyboard click | holds |
| B19 | the Escape key (`Input.dispatchKeyEvent`) | box closed, "" at once | holds |
| B20 | a stylus lifting into hover range before a touch-style deferred click | read, not measured: `onMove` ends a press only for `pointerType === "mouse"`, so pen hover moves do not | holds |
| B21 | a window losing focus mid-press (no `pointerup`) | read, not measured: the next mouse move with no button, a key or a press ends it, as in B17 | holds |
| B22 | Windows secondary press (`contextmenu` after the release) | read, not measured: height held from `pointerup`, `contextmenu` ends the press with the menu already placed | holds |
| B23 | a mouse move on a hybrid touch device between a tap's `pointerup` and its click | read, not measured | holds as far as read: a mouse move with no button there means the reader moved the mouse |

### (C) A box changing place, size or visibility, or closing

| # | change | measured | verdict |
|---|---|---|---|
| C1 | lt's `pointerdown` outside (mouse) | B1 | holds |
| C2 | Escape | B19 | holds |
| C3 | the same funnel pressed again (frozen `site` column, 700 and 375 px) | box open at the press, closed after, "" | holds |
| C4 | another column's funnel pressed while a box is open | old box closed, new one open, 235px, 25 of 25 | holds |
| C5 | column menu, primary click on the link | reached, menu closed, "" (and touch, round 3) | holds |
| C6 | column menu, middle or secondary press on the link | menu stays open (no click), 408px, 25 of 25 | holds |
| C7 | column menu, Escape | closed, "" | holds |
| C8 | a column hidden from inside the menu | menu open, 25 of 25 | holds |
| C9 | lt redraws the rows under an open box (its own typed condition) | 144px, 25 of 25 | holds |
| C10 | an open box's own checklist emptied, moving its cell | (round 1's test) | holds |
| C11 | an open box growing | (test) | holds |
| C12 | window narrowed to 330 px and back while open | 25 of 25 both ways | holds |
| C13 | wrapper scrolled sideways 60 px while open | 25 to 15 of 25: the box moves with its column, as the column's content does, and scrolling back returns it | not a finding (as round 3) |
| C14 | the table leaving the page | the wrapper with it: existing test; the table alone: A19 | holds |
| C15 | the table hidden (a tab) while a box is open | read, not measured: `room()` measures zeros and writes `min-height: 0px`, harmless; measured again when shown; the press on the tab closes the box first anyway | holds |
| C16 | an inline `min-height` a page gives the wrapper (`lt::lt_wrap(style = )`) | read, not measured: the first `room()` with no box open and no press (after any click on the page) removes it | not a finding: no caller is known to set one |

## Findings

- **[severity: fragile]** inst/chf_lt/chf_lt.js:111 (`pressEnds` holds `keydown`) and 311-317 (`pressOver`) — an auto-repeated `keydown` from a modifier held since before the press ends the press, so a Shift+click or Ctrl+click on something below the table, the press that closes the box, lands on the moved page. This differs from the accepted tradeoff, which covers a key pressed while a button is held. Here the key went down before the press. Holding a modifier and then clicking is how a link is opened in a new tab or window, and on Windows a held Shift or Ctrl repeats its `keydown` about 30 times a second after about half a second (read, not measured here: headless Chrome on macOS sends no repeats). A click's press then almost always meets one. Measured on the test page at 375 px, box open over no rows, Shift held: with no key event during the press the click reached the link (`chfHit` 1). With one auto-repeated Shift `keydown` (`Input.dispatchKeyEvent`, `autoRepeat = TRUE`) between `mousePressed` and `mouseReleased`, `min-height` was "" before the release and the click missed the link (`chfHit` 0). The event log showed `pointerdown` at 180px, then `keydown`, then `pointerup` and `click` at "". This is in round 3's change (2) (`keydown` joined the press ends there), and it makes the header comment's "after the press that closed one ends with its click" (change (3)) and the research sentence (change (4)) untrue for this press. Skipping a `keydown` whose `repeat` is true, or one for a modifier alone (Shift, Control, Alt, Meta), in `pressOver` would cover it. A key pressed afresh would still end the press, as accepted.
  - **Rule:** code-check.md "A proxy is not the property"

Probe scripts (not kept in the repo) are in the reviewer's scratch folder: probe.R and scen1.R to scen7.R.

No private text found in the added lines (kinds searched: home paths, host names, local env files, tunnel ports, private repository names).
