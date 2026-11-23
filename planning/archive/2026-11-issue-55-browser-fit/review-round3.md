# Code-check round 3: branch 55 (`git diff 7c7f4c1...HEAD`, planning/ and results CSV excluded)

## Checklist read

- **code-check.md**: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). 24 others not read.
- **code-check-r.md**: One very long table cell hangs paged.js, and it presents as a Chrome timeout; `tryCatch(warning = )` DISCARDS the value the expression produced; Do not abort inside a handler for a warning raised from C++; Tests that silently do not run; A `skip_if_not()` skips only its own `test_that()` block. 125 not read.
- **code-check-shell.md**: none read (the diff has no shell); 73 not read.
- **code-check-spatial.md**: none read (no spatial code); 96 not read.

## The mechanism behind rounds 1 and 2

All five earlier findings are one shape: **chf_kable.js re-derives a fact that something else already holds, and the two derivations agree only on the cases tried.** Either it transcribes R's decisions out of the HTML (which tbody R reads, which cells R floored and at what value) or it reconstructs the browser's geometry and reporting path from an assumed model (an extra holder div, the @page box model, the console as a channel to R). That is code-check.md "One fact derived twice" ("a classifier transcribed from the config file agrees with the engine until the config declares something the engine ignores"). Where the reconstruction stands in for a measured quantity, it is "A proxy is not the property". The cure that round 2 applied to the floor (R writes `data-chf-floor`, so JS reads R's own value instead of inferring it) is the general one: read the fact from whoever holds it, or measure the thing itself.

Every place that mechanism reaches in this diff, with a verdict:

| # | fact the JS re-derives | held by | verdict |
|---|---|---|---|
| a | body rows R counts and marks (`bodyRows`: first tbody, `:scope > tr`) | `chf_mark_rows()` (first `<tbody` in the string, depth 0) | agree on kable output; accepted (first tbody for heights) |
| b | rows R measures for width and floor (`everyRow`) | `chf_kable_cells()`, `chf_style_cells()` (every tbody) | agree (round 1 fix) |
| c | which body cells carry R's floor (`floorCells`, matched by value against `data-chf-floor`) | `chf_kable_fit()`'s `own` set | agree, except a caller's `col_width_min` given in px equal to R's floor (e.g. `font = 12`, `width_min = "30px"`, floor 30.00) reads as R's and is narrowed when JS narrows. Toward fitting, only when JS narrows: benign, not filed |
| d | R's floor value | `data-chf-floor` | closed: R states it |
| e | header cells R floored (JS: every header cell of every header row) | R: header cells 1..ncol | JS's superset is what it measures and applies, so self-consistent |
| f | caption pieces (`piecesBefore`) | `chf_kable_nested()`, `caption_outer` | agree |
| g | the text block (paged.js variables per page class) | paged.js layout | measured for margin and padding (and border, round 1); `@page :nth()` rules (written as `:nth-of-type`) do not reach the offscreen host: a stated limit ("rules for page boxes") |
| h | width the table's parent leaves (`room`) | the browser's box model | **Finding 1**: border-box less padding, so the parent's own border is counted as room |
| i | line height for the margin | first row's first cell | measured |
| j | channel to R for a failure | `chrome_print()`'s `Runtime.exceptionThrown` | beforeParsed: `toR` (round 2 fix); onOverflow: **Finding 2**, still `console.warn` |

## Findings

- **[severity: fragile]** inst/chf_kable/chf_kable.js:235-236 — `layOut()` returns `room` as `at.getBoundingClientRect().width - paddingLeft - paddingRight`. `getBoundingClientRect()` is the **border** box, so the innermost ancestor's own left and right borders are counted as room the table can use. Measured in headless Chrome (the Chrome `pagedown::find_chrome()` returns): a parent `div` with 20 px left and right borders inside a 589 px box gives `room = 589` while `clientWidth = 549`, and a `width: 100%` table inside lays out at 549. So a table whose header and widest row need between 549 and 589 px is not marked `chf-kable-wrap`. It then prints over the parent's border and past the text block, the failure #10/#40 describe for a row too wide (one too wide by more could hang the print). This is the same box-model assumption as round 1's @page border, here in the direction that misses a mark and confirmed by measurement. The fix is `at.clientWidth` (padding box, no border or scrollbar) less the padding. A report that wraps tables in a bordered `div` (a callout box) reaches it; chef's own fixtures have no bordered ancestor, so no test does.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** inst/chf_kable/chf_kable.js:418-424 — `onOverflow` still catches its own failure with `console.warn()` and returns `undefined`, which is also its "nothing to move" value. Its error path and its no-op path look the same, and the console never reaches R: the branch's own comment at line 356 says so ("console.warn() never reaches R"). When `moved()` throws, the table is left where it overflows and pagedown hides the caption left behind (#34), with nothing said in the build. This predates the branch, but the branch built `toR()` beside it for exactly this, and calling `toR()` from inside the catch is safe, since it throws later from `setTimeout`, outside paged.js's call. It is the other half of round 2's finding (a failed check reported only to the console).
  - **Rule:** code-check.md "A guard that fails toward pass"

Nothing else found. The CSS specificity, the `data-chf-floor` write, the fonts-first wait (the same `load()` loop paged.js runs after beforeParsed, so it adds no new hang), the never-rejecting beforeParsed promise, the test helper's capture of `chef:` warnings and the probe scripts read correctly.

## Triage (session)

- The mechanism (one fact derived twice: the handler re-derives what R or the browser already holds) and its reach table: taken as round 3's enumeration.
- Fragile (`room` from the border box): real; `clientWidth` less padding now, with a test (a section with 40 px side borders, 509 px inside). Not inside round 2's fix: the `room` line predates both rounds' fixes; another instance of the box-model assumption.
- Fragile (`onOverflow` failure only in the console): real, pre-existing; it now warns in R through `toR()`.
- Noted, not filed (a caller's px `col_width_min` equal to R's floor is narrowed with it): harmless, moves toward fitting.
