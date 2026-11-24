# Plan review for #70 (Plan agent, spawned 2026-11-24 17:07 UTC, returned 17:23 UTC)

The reviewer read the plan against #70, #66, #38, chef's handler and tests, and paged.js 0.1.43 as
pagedown ships it. It ran nothing. Each finding below carries the verdict reached by probing it:
by `research/table-engine/probe_page_layout.R` (run 17:17 to 17:20 UTC on the handler as it was),
or by reading the lines the finding cites.

| # | kind | finding | verdict |
|---|---|---|---|
| F1 | Blocker | Acting "when the overflow starts at the first body row on its page" also fires on #34's state (the headings-open-the-page control), where paged.js places the row on the next page; marking it would warn and fail that test. | **Right about the plan's wording; the remedy built is not that one.** The probe showed the row fits its page alone, so the step does not mark: it acts only when the first row does not fit beside the rows after it and fits with them hidden, and starts the overflow after it. On the control the row does not fit alone, so the step returns nothing. |
| F2 | Assumption | The character budget is 1,500 on every page, not a running average: the chunker passes its average as a bare number, and `Layout` reads `.maxChars` of it. | **Confirmed in source** (`paged.js` 1236-1239, 2006) **and by the probe**: every page logs `maxChars` 1500. The plan's "unknown before layout" was wrong, and `research/table-engine.md` carries the same error; revised in Phase 4. |
| F3 | Assumption | `onOverflow` is reached; the hang is a cycle across pages; the overflow starts at the `tbody`, whose break token is the source tbody's start. | **Confirmed by the probe** before the review returned: 476 to 557 pages in 30 to 40 s, breaks alternating `TR` row 5 and `TBODY`. |
| F4 | Assumption | The last handler to return a range wins; a throw after a change would leave a stale range. | Confirmed in source (`triggerSync`, `findBreakToken`). The step changes nothing it does not restore (rows hidden inside `try`/`finally`), so a throw leaves the layout as it was. A report's own later handler can still override chef's range: not allowed for. |
| F5 | Assumption | `findOverflow` can be called again; only `break-inside: auto` of the class would apply; the source row needs the class too. | Not needed: no class is added. |
| F6 | Gap | pagedown's `hideEmptyTables` and `moved()` do not collide with the step. | Agreed; `moved()` runs after the new step. |
| F7 | Gap | No fixture for the fault on a table's first row, where paged.js ends the PDF instead of looping. | **Folded:** `late1_400_word` in the probe, and a print test (row 1 tall, row 2 the long word). |
| F8 | Gap | The plan splits a row that fits a page, when a break after it would keep it whole. | **Folded, and it is what was built.** #66's done-when said "row 5 marked"; the body is revised to "whole on its page". |
| F9 | Acceptance | The tests could pass on the browser's own mark, and `ids_missing()` cannot see a row printed twice. | **Folded:** the tests fail "fixture did not reach the case" on any mark from R or the browser, or where the row after the tall one shares its page; `ids_printed()` counts each id in the id column. |
| F10 | Acceptance | The plain 120-row and Bootstrap controls cannot fail under this remedy. | Agreed. They stay as the existing tests; they would matter only to the fallback, which is not built. |
| F11 | Acceptance | "No page holding only the running head" fails on a correct print (the verso before the chapter). | **Folded:** the tests assert the table's pages are consecutive instead. |
| F12 | Ordering | The headings control has #38's shape and may print the fault today. | **Confirmed by the probe:** it printed no caption at all. Both remedies were decided together from the probe's results, and that test now asserts the caption. |
| F13 | Gap | Decision 3's two branches overlap; no variant separates pagedown's hooks from paged.js. | **Settled by the probe:** `h2_plain_styled` (a plain `knitr::kable()` table with an inline style, no chef, rows not kept whole) prints the fault, `h2_plain` and `h2_plain_whole` do not. The cause is in paged.js itself (`UndisplayedFilter`), not in pagedown's `hooks.js`. |
| F14 | Scope | Phase 3 has no mechanism if the fault is chef's; add a gate or split. | The fault is paged.js's. chef's part is one line (a `display` on the table tag) and a four-line fallback in `moved()`, each with a print test and a mutation that turns it red; kept in this PR. |
| F15 | Gap | The probe could not record a `tbody` start as "first row", a two-break cycle, or the budget; `bs13` did not check Bootstrap. | **Folded:** `every_row`, `break_most_repeated`, `max_chars`, the Bootstrap check. The remedy is tried by the shipped handler itself; `handler=` runs an earlier one for comparison. |
| F16 | Gap | The fallback has no stop rule. | Not built, so none is needed. With F2 it would be computable: 1,500 characters from the row, then every node. |
| F17 | Gap | The warning is undefined for two stuck rows or a re-render. | Not needed: the step warns only when it throws. |
