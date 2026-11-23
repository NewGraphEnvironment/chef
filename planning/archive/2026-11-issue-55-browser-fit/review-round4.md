# Code-check round 4: branch 55 (`git diff 7c7f4c1...HEAD`, planning/ and results CSV excluded)

## Checklist read

- **code-check.md**: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). 24 others not read.
- **code-check-r.md**: One very long table cell hangs paged.js, and it presents as a Chrome timeout. Round 3 read the rest of what applies (`tryCatch(warning = )`, C++ warning handler, tests that silently do not run, `skip_if_not()`); not re-read. 130 not read this round.
- **code-check-shell.md**: none (no shell in the diff); 73 not read.
- **code-check-spatial.md**: none (no spatial code); 96 not read.

## Round 3's two fixes

1. **`room` from `at.clientWidth` less padding** (chf_kable.js:235-238). Correct. I checked the new test by restoring the defect in a detached worktree of HEAD: with `getBoundingClientRect().width` put back, "a table in a bordered parent is measured against the width inside the borders" fails three ways (no warning, `length(w)` 0; right edge 517.0 pt > 498.0 pt). At HEAD it passes (3/3). `clientWidth` is a whole number, so it can be off by under 1 px. That is inside the 0.5 px tolerance's order and does not matter. It reads 0 for an inline or `display: contents` parent, but so did the border box, so nothing got worse.
2. **onOverflow's catch calls `toR()`** (chf_kable.js:420-429). Correct. `onOverflow` runs through `triggerSync` (paged.js:1594). `toR` throws from `setTimeout`, outside that call, and the catch still returns `undefined`, which leaves the overflow alone.

## Round 3's enumeration

Checked entries a-j against the code. One reach is missing: (h) covers the width the table's **parent** leaves, but not the width the **table** takes. That side is still a box-model guess (finding below). I also checked a header-only table, a likely gap: `fitAll`'s `bodyRows(t).length` filter looked like it skipped the `!n` branch of `fitOf`. It does not, because knitr writes an empty `<tr>` for a table with no rows, so that table is still checked. Not a defect.

## Findings

- **[severity: fragile]** inst/chf_kable/chf_kable.js:294-300, 311, 314 — `widest()` takes the table's width as `t.getBoundingClientRect().width`, which is its border box, and `fitOf` compares that with `room`, the parent's content width. The table's own horizontal margins are left out, so a table whose border box fits but whose margin box does not goes unmarked. This is round 3's finding 1 (box-model assumption) on the other operand of the same comparison, and round 3's reach table has no row for it. Measured in headless Chrome with the test helper (`render_chf_kable(read_pscis()[1:20, ], "paged", js = TRUE, css = ...)`; the table needs about 529 px against a 589 px block):
  - no margin: right edge 524 pt, under the 527 pt limit.
  - `.chf-kable { margin-left: 70px !important }`: no chef warning, and the table prints past the margin (right edge 540 pt > 527 pt).
  - `margin-left: 120px !important`: no chef warning, and `chrome_print()` times out at 120 s. Run twice, same result both times.

  The second case is the #40 hang that #48's check exists to catch, with nothing in the build to say why. How likely it is in practice: kableExtra writes an inline `margin-left: auto; margin-right: auto` on the table tag, so a report's margin rule needs `!important` to reach it. `kable_styling(position = "float_left"/"float_right")` writes a 10 px side margin, which can show the same miss within a 10 px window. A fix has to cover both places the width is compared. `need` and `fits()` should both use the margin box (rect width plus computed `marginLeft` and `marginRight`), or the table's right edge measured against the parent's content edge. Otherwise the floor bisection still narrows the table to `room` rather than to `room` less the margin.
  - **Rule:** code-check.md "A proxy is not the property"

Nothing else found.

## Triage (session)

- Fragile (the table's own side margins not counted): real, and on the other side of the comparison round 3 fixed, so counted as a defect inside the previous round's fix. First fix (computed margins of the copy in the 1 px box) failed every width test: an overflowing table's right margin is used as a large negative value there, cancelling its width. Shipped fix: the side margins are read once per table from a copy in a `max-content` box (auto margins 0, set ones kept) and added to the widest header-and-row width. Row 1's page check also counts the table's top margin. Test: a 70 px left margin (`!important`, past kableExtra's inline `auto`) on a table needing 529 px of 589 wraps, warns, and prints inside the margin.
