# Code check, round 5: terminal enumeration (#120)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); the other 25 headings not read.
- code-check-r.md: "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "Shiny serves a dependency's whole `src`"; 133 headings not read.
- code-check-shell.md: none read (the diff adds no shell); 78 not read.
- code-check-spatial.md: none read (no spatial code); 103 not read.

Index, diff and changed files read from file.

## Enumeration

Built from the code of `inst/chf_lt/chf_lt.js` and `chf_lt.css` at this branch's HEAD (dc1c321),
re-derived row by row, and from lt 1.0's `lt-interactive.js` as installed: a filter box
(`div.lti-pop-panel` in `span.lti-pop`) closes on a document `pointerdown` outside its span or
chip, on an Escape `keydown`, and toggles on a click of the span; the column menu and the
download menu (`.lti-menu`) close on a document `click` outside them or on Escape. lt's
document listeners go through `LT.on`, a plain `addEventListener`, so they run in the bubble
phase, after chef's capture listeners. Measured in headless Chrome through the test helpers
(`filter_page(3)`, the CROSSING_TYPE_DESC box opened over no rows after
BARRIER_RESULT_DESCRIPTION emptied the table, a link below the table counting its clicks in
`chfHit`; 375 px unless noted), with CDP `Input.dispatchMouseEvent` (button, modifiers,
pointerType), `Input.dispatchKeyEvent` (autoRepeat) and `Input.dispatchTouchEvent` under
`Emulation.setTouchEmulationEnabled`. "Height" is the wrapper's inline `min-height`: 180px held,
or "" given back. The whole of `test-chf_lt.R` also ran on this tree with `NOT_CRAN=true`: 0
failed, 0 errors, 0 skipped (the 12 blocks the diff added among them).

Set size: 85 rows (A 19, B 30, C 17, D 19). No row fails.

### (A) Listeners, observers, timers, frames and state the diff added or changed

| # | item | depends on | add has its remove in `gone()` | verdict |
|---|---|---|---|---|
| A1 | `ro` ResizeObserver (table, wrapper, frozen label cells), `scheduleMark` | sizes; its frame calls `room()` while `shown` is non-empty (round 1) | `ro.disconnect()` | holds |
| A2 | `own` MutationObserver on the table's subtree | lt's redraws | `own.disconnect()` | holds |
| A3 | `page` MutationObserver (unchanged) | page attributes and nodes | `page.disconnect()` | holds |
| A4 | `mq` change listener (unchanged) | colour scheme | removed | holds |
| A5 | `transitionend` (unchanged) | colour easing | removed | holds |
| A6 | `boxRo` ResizeObserver on each open box | box size | observed in `room()` when a box joins `shown`, unobserved when it leaves, `boxRo.disconnect()` | holds |
| A7 | `pops` MutationObserver on `hidden` in the wrapper's subtree | a box or menu opening or closing; calls `room()` synchronously in the observer's microtask | `pops.disconnect()` | holds |
| A8 | `pointerdown` capture, `onDown` | start of a press; clears `noClick` | removed with the same capture flag | holds |
| A9 | `pointerup` capture, `onUp` | release; starts the 1 s `noClick` timer only while `pressed` | removed | holds |
| A10 | `pointermove` capture, `onMove` | `pointerType === "mouse"` and `buttons === 0` while `pressed` | removed | holds |
| A11 | `click` capture, `pressOver` | the press's click; runs before lt's bubble-phase close and before the target's own handler | removed (loop over `pressEnds`) | holds |
| A12 | `pointercancel` capture, `pressOver` | a cancelled press | removed | holds |
| A13 | `contextmenu` capture, `pressOver` | a native menu | removed | holds |
| A14 | `keydown` capture, `pressOver`, skipping `e.repeat` and a key named Shift, Control, Alt or Meta (round 4) | a key pressed afresh | removed | holds (round 4's B7 no longer fails: rows B7, B10, B11) |
| A15 | `noClick` timer | a press with no click | cleared in `onDown`, `onUp`, `pressOver`, `gone()`; calls `pressOver()` with no event, which the keydown test needs (`e &&`) | holds |
| A16 | `setTimeout(room, 0)` in `pressOver` | after the click's dispatch | not tracked; `room()` calls `gone()` first | holds |
| A17 | frame in `scheduleMark` (`pendingMark`) | batching | `markAll()` and `room()` call `gone()` | holds |
| A18 | frame in `scheduleRoom` (`pendingRoom`) | batching | `room()` calls `gone()` | holds |
| A19 | state: `shown`, `pressed`, `noClick`, the wrapper's inline `min-height`, each box's inline `transform` | written only by `room()`, `onDown`, `onUp`, `pressOver` | `gone()` leaves `min-height` as it was | holds. The press listeners do not call `gone()` themselves, but `pressOver`'s `room()` does, and the `page` observer's `updateBg()` does on any removal outside a frozen wrapper. A table removed alone from a wrapper that stays keeps its height (D17): accepted |

### (B) Presses

| # | press | measured | verdict |
|---|---|---|---|
| B1 | mouse, primary, click on the link | 180px during the press, link reached (1), "" after | holds |
| B2 | pen (`pointerType: "pen"`), click on the link | 180px during, reached, "" after; click in the task of `pointerup` | holds |
| B3 | mouse, secondary, on the link (macOS order) | `contextmenu` at the press, "" while held, no click; `auxclick` at the release lands on the moved page, which has no default action for that button | holds |
| B4 | mouse, middle, on the link | 180px at the release and at 0.5 s, "" by 1.3 s; no click | holds |
| B5 | mouse, primary, pressed on the link and dragged away | Chrome starts a link drag and sends `pointercancel` 16 ms on; "" during the drag; no click | holds (nothing is clicked) |
| B6 | Shift held from before, primary click, no key event during it | (test, round 3/4) reached | holds |
| B7 | Shift held from before, one auto-repeated Shift `keydown` during the press | 180px through the repeat, reached (1), "" after | holds (round 4's finding, fixed) |
| B8 | Control held from before with a repeat, primary press, on macOS | `contextmenu` at the press (a secondary press there), no click, "" after | holds |
| B9 | Control held with repeats, primary click, where Control-click is a primary click (Windows, Linux) | read, not measured (headless Chrome here is macOS): the same code path as B7, B10 and B11, both the modifier's first `keydown` and its repeats skipped | holds as read |
| B10 | Alt held from before with a repeat, primary click | 180px through the repeat, reached, "" after | holds |
| B11 | Meta held from before with a repeat, primary click | 180px through the repeat, reached, "" after | holds |
| B12 | Shift first pressed during the press | 180px, reached, "" after | holds |
| B13 | a printing key held from before the press, repeating during it | 180px, reached, "" after | holds |
| B14 | a printing key pressed afresh during the press | "" mid-press, click missed (0) | accepted tradeoff |
| B15 | touch tap on the link | 180px, reached, "" after (test too) | holds |
| B16 | touch drag (scroll) from the link | `pointercancel` 23 ms on, "" during the scroll, no click | holds |
| B17 | touch held 1.5 s on the link | 180px held, click at the release reached the link | holds |
| B18 | two fingers, one on the link, one lifted, the other 1.2 s later | the 1 s timer gave the height back while a finger was down; neither finger produced a click | holds (nothing is clicked) |
| B19 | double tap on the link, 0.15 s apart | first tap reached the link; the second lands where the page then is | holds |
| B20 | touch tap on a checklist item inside the box | box open, 180px, 25 of 25 | holds |
| B21 | mouse press on a checklist item inside the box, then Escape | box open, 25 of 25; "" after Escape | holds |
| B22 | a second press within 1 s of a press with no click | (round 3's test, passing on this tree) | holds |
| B23 | a press with no release, ended by a key or a mouse move | (round 3's test, passing on this tree) | holds |
| B24 | keyboard: Enter on the focused link, box open | reached; lt leaves a filter box open on a keyboard click; height kept for the open box | holds |
| B25 | chorded: primary held, secondary pressed during it (macOS) | read, not measured: `contextmenu` at the secondary press ends the press before the primary's release; the native menu then takes the pointer | holds as read |
| B26 | a stylus lifting into hover range before a deferred click | read, not measured: `onMove` ends a press only for `pointerType === "mouse"` | holds as read |
| B27 | the window losing focus mid-press (no `pointerup`) | read, not measured: the next mouse move with no button, a key or a press ends it (B23) | holds as read |
| B28 | Windows secondary press (`contextmenu` after the release) | read, not measured: height held from `pointerup`, `contextmenu` ends the press with the menu already placed | holds as read |
| B29 | a mouse move on a hybrid touch device between a tap's `pointerup` and its click | read, not measured; in touch emulation the tap's compatibility `mousedown`/`mouseup` carried no `pointermove` (B15's log) | holds as read |
| B30 | two chf_lt() tables on a page (700 px), box open in the first over no rows, a press on the second table's frozen funnel | the first gave its height back ("" from 180px), the second's box opened at 235px, 25 of 25 | holds |

### (C) Keys reaching `pressOver`

| # | key | press under way | measured | verdict |
|---|---|---|---|---|
| C1 | Shift alone | no | box stays open, 180px, 25 of 25 | holds |
| C2 | Shift alone | yes | B12 | holds |
| C3 | a modifier's repeat (Shift, Alt, Meta; Control on macOS is B8) | yes | B7, B10, B11 | holds |
| C4 | a modifier's repeat | no | read: `pressOver` returns on `!pressed` | holds as read |
| C5 | a printing key (`a`) | no | box open, 180px, 25 of 25 | holds |
| C6 | a printing key | yes | B14 | accepted tradeoff |
| C7 | a printing key's repeat, held from before | yes | B13 | holds |
| C8 | Escape | no | box closed, "" at once | holds |
| C9 | Escape, auto-repeated | no | box closed (lt reads any Escape `keydown`), "" at once through `pops` | holds |
| C10 | Escape | yes | "" mid-press, click missed | accepted tradeoff |
| C11 | Tab | no | box stays open (lt does not close on focus), 180px, 25 of 25 | holds |
| C12 | Tab | yes | read: ends the press, as C6 | accepted tradeoff |
| C13 | Enter | no | box open, 180px, 25 of 25; on a focused link, B24 | holds |
| C14 | Enter | yes | read: ends the press, as C6 | accepted tradeoff |
| C15 | an input method's `keydown` (`key: "Process"`, `isComposing: true`) | yes | "" mid-press, click missed | accepted tradeoff: it is a key the reader pressed. An input method committing its text at the press sends composition and input events, not `keydown` (read, not measured) |
| C16 | an input method's `keydown` | no | read: returns on `!pressed` | holds as read |
| C17 | a key outside the four names held through a click with repeats (AltGraph, CapsLock) | yes | read: its repeats are skipped and its first `keydown` came before the press | holds as read |

### (D) A box changing place, size or visibility, or closing

| # | change | measured | verdict |
|---|---|---|---|
| D1 | lt's `pointerdown` outside, mouse | B1 | holds |
| D2 | lt's `pointerdown` outside, touch | B15 | holds |
| D3 | Escape | C8 | holds |
| D4 | the same funnel pressed again (mouse, 700 px, frozen `site` column) | box open at the press (235px), closed after, "" | holds |
| D5 | the open box's own funnel tapped (touch, 700 px) | box closed, "" | holds |
| D6 | another column's funnel pressed while a box is open (700 px) | old box closed, new one open, 235px, 25 of 25 | holds |
| D7 | another table's funnel pressed while a box is open | B30 | holds |
| D8 | column menu, primary click on the link below | reached, menu closed, "" (touch: round 3's test) | holds |
| D9 | column menu, middle or secondary press on the link | menu stays open (no click), 408px, 25 of 25 | holds |
| D10 | column menu, Escape | closed, "" | holds |
| D11 | a column hidden from inside the menu | menu open, 408px, 25 of 25 | holds |
| D12 | lt redraws the rows under an open box (its own typed condition) | 144px, 25 of 25; "" after Escape | holds |
| D13 | an open box's own checklist emptied, moving its cell | (round 1's test, passing) | holds |
| D14 | an open box growing | (test, passing) | holds |
| D15 | window narrowed to 330 px and back while open | 25 of 25 both ways, 180px | holds |
| D16 | wrapper scrolled sideways 60 px while open | 25 to 15 of 25: the box moves with its column | accepted (round 4) |
| D17 | the table leaving the page | the wrapper with it: existing test; the table alone: 180px kept after a later tap, nothing thrown | accepted (no lt path removes the table alone) |
| D18 | the table hidden (a tab) while a box is open | read, not measured: `room()` measures zeros, harmless; measured again when shown; the press on the tab closes the box first | holds as read |
| D19 | a box element removed without a `hidden` change (a chip's box when its chip goes) | read, not measured: `pops` sees no attribute change, but `boxRo` reports an observed element that leaves the page, so `room()` runs and drops it | holds as read |

Probe artifact, not a finding: round 4's scenario script stopped at its table-removed case on this
tree because its previous case left a typed condition in the box it reopens, which then no
longer pushed the link down by its height; the same case ran in the touch script (D17).

## Clean

No issues found.

Probe scripts (not kept in the repo) are in the reviewer's scratch folder: probe.R, s1.R, s2.R, and
round 4's scen1.R to scen3.R run against this tree.

No private text found in the added lines (kinds searched: home paths, host names, local env files,
tunnel ports, private repository names); the repository's own public name appears in planning
commands, which is not private.
