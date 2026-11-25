# Enumeration ending `/code-check branch` for #55

Round 4 found a defect inside round 3's fix (the table's own margins, on the other side of the
comparison round 3 corrected), so only an enumeration ends the loop. The mechanism, as round 3 named
it: **one fact derived twice.** `chf_kable.js` re-derives facts that R or the browser already holds,
and the two agree only on the cases tried (code-check.md, "One fact derived twice"; "A proxy is not
the property").

The candidate set is every quantity the handler derives and acts on. I walked `inst/chf_kable/chf_kable.js`
at `3a007c2` from `fitAll()` down, and listed each one the code computes, compares or writes:
**15 quantities**. Each has its source of truth, and evidence from a measurement or a print that the
derived value does not sit above it. The evidence column names tests in
`tests/testthat/test-chf_kable.R` or measurements recorded in `findings.md` and the round files.

| # | quantity the handler derives | how | source of truth | evidence | verdict |
|---|---|---|---|---|---|
| 1 | text block width and height | `--pagedjs-pagebox-*` less margins and padding, smallest of the first, left, right and named pages | the page content paged.js lays out | #47: 589.25 × 829.25 against 589.22 × 829.22 laid out; 566.94 × 895.77 on A4. A 20 px `@page` padding gives 549.2 laid out, and a border gives 589.2, the same as none (round 1, measured). Test: "an @page padding narrows the text block …, a border does not" | agrees |
| 2 | room: the width the table has | the parent copy's `clientWidth` less its padding | the width the table lays out in | a parent with 40 px side borders leaves 509 px. Test: "a table in a bordered parent …". Under the old border-box reading it goes red (3 failed, round 3) | agrees |
| 3 | the table's narrowest width | the border box of the header with each row in a 1 px box | Chrome's min-content layout | #47: matched #13's offscreen measures to 0 px on all 160 rows | agrees |
| 4 | the table's own side margins | a copy in a `max-content` box: content width less the table's width | the margins the table prints with | 70 px wraps and prints inside the margin (test: "a table's own side margins …"). 120 px, which hung before the fix, prints every id with a warning (650 px needed), 2026-11-23 | agrees |
| 5 | rows measured for width and floored | every `tbody` (`everyRow()`) | R: `chf_kable_cells()` reads `./tbody/tr`, `chf_style_cells()` styles every body | code read against R (round 1). There is no print test: kable() writes one tbody, and a second needs a cell's raw HTML | agrees (by code) |
| 6 | rows counted and marked too tall | first `tbody` (`bodyRows()`) | R: `chf_mark_rows()` counts the first tbody | code read; the warnings' row numbers match R's in the tall-row tests ("(row 5)", "(row 1)") | agrees |
| 7 | which cells take the floor | every header cell, plus each body cell with no `min-width`, R's floor (`data-chf-floor`), or the handler's own (`data-chef-floor`) | R: `chf_kable_fit()` floors every header cell, and body cells not in a `col_width_min` | test "a table with no header that R wrapped …" (red under the header-based lookup, round 2), and the readable-columns check under a width miss | agrees |
| 8 | the floor's value | 2.5 × the cell's computed type, bisected 12 times down to what fits; a floor R wrote is kept where it fits | R: `chf_kable_floor()` (2.5 em, bisected) | test "a table too wide that the estimate misses …" runs `expect_readable_last_page()`. Under "no floor" it goes red (5 failed) | agrees |
| 9 | a row's height | the union of each copy's table and caption rects at the room's width | the row as paged.js prints it alone on a page | #47: 0 px against #13 on 160 rows. Prints: #40's fixture, the cell-rule fixture, and a tall row the estimate misses each split and print every id | agrees, alone; beside its page-mates see #66 (owner's decision 5) |
| 10 | what sits above row 1 | the caption (in row 1's copy), the caption pieces lifted out before the table, and the table's top margin | what prints above row 1 on its page | two-piece caption with a tall row 1 the estimate misses: marked, its end prints, and the warning names both pieces (2026-11-23). #40's test covers the single caption | agrees |
| 11 | the margin | 3 × the cells' computed line height, or 1.2 em where it reads `normal` | the owner's 3 lines (gate decision 2), at the line height that prints | the cell-rule test: a 1.6 line height, read and used | agrees |
| 12 | fonts | every unloaded `document.fonts` face loaded before measuring | the fonts paged.js loads before layout | test "a table in a web font …", red without the load (3 failed) | agrees |
| 13 | the warning reaches R | a `setTimeout` throw, for each table changed | `chrome_print()`'s `Runtime.exceptionThrown` handler | every browser-mark test reads `chef_js()`; #47's warning modes, 8 of 8 | agrees |
| 14 | a failure reaches R | the same throw, from the per-table catch, the hook's catch and `onOverflow`'s catch | as #13 | a throw in the measure arrives as `chef: chf_kable.js could not measure "…"`, and every id prints (round 2, mutation) | agrees |
| 15 | the rules that reach the copies | copies of the ancestors (every attribute but `id`), with the table straight inside | the rules that reach the printed table | `.section > table` reaches the copy. Out of reach, all stated as limits in `?chf_kable` and research: rules paged.js sets aside during the hook (`+`, `-of-type`), page-box rules, an ancestor's id, the table's place among its siblings | agrees within the stated limits |

Nothing sits above its source of truth outside the two stated exceptions: the late-word case (#66,
the owner's decision) and the rules listed in row 15. Rows 5 and 11 rest on code agreement or a
single fixture rather than a sweep, which this table says rather than hides.
