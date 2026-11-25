# Enumeration for #70: every decision the handler's new steps make, against the property it stands for

Code-check round 3 named the mechanism behind rounds 1 to 3: each step inferred **why** Chrome or
paged.js put a node somewhere from **where** the node is, and each fix added one more such reading.
The candidate set is every decision in `kept()`, `moved()`, `tableAt()`, `contentBefore()`,
`after()` and `unskipped()` in `inst/chf_kable/chf_kable.js`. Round 3 walked 21 of them at
`626feec` (`review-round3.md`, "Enumeration"); three (its rows 8 to 10) were the third measure in
`kept()`, which is gone. This is the set as it stands after round 3's fix, each row with the
evidence for its verdict. "Round 3" is that reviewer's reading or print; "final run" is
`findings.md`, "Code-check round 3".

| # | where | the property | what stands in for it | verdict |
|---|---|---|---|---|
| 1 | `tableAt()` | this overflow is this table's | the node at the range's start is, or is inside, a `table.chf-kable` on the page | Agrees in every state printed (start at `TBODY`, `TABLE`, `TR`, a text node). Differs, read by round 3, where a report puts `break-before: avoid` on the table tag: paged.js starts the overflow at the node before the table. No step acts, which is the handler as it was before this branch. |
| 2 | `tableAt()` | the table is the one that holds the rows | the nearest `table.chf-kable` | Differs for a caption in several pieces (a caption-only tag before the real one); lines not changed here, and `kept()` returns at "fewer than two rows". |
| 3 | `kept()` | `bounds` is the page's column | `bounds` is truthy | Agrees (round 3: `Layout.bounds` at the four `renderTo()` calls; on the ResizeObserver path the overflow is undefined and `kept()` returns first). |
| 4 | `kept()` | rows after the first exist | two or more body rows on the page | Agrees. |
| 5 | `kept()`, `moved()` | no row, whole or begun, stays on the page | no row's start lies before the range's start | Agrees, measured by round 3. |
| 6 | `kept()` | the first row is off the page | its box does not lie in the page's column, by paged.js's own test | Agrees, measured by round 3 (a row moved to the next column, and a row cut across columns). |
| 7 | `kept()` | the first row fits its page without the rows after it | with the later rows `display: none`, its box lies in the page's column | Agrees in every state printed. The rows are hidden, not removed; the `tfoot` and what follows the table stay, and moved no verdict. |
| 8 | `kept()`, `opensPage()` | paged.js's own break would restart the table or end the layout | nothing stands before the table on its page: at the table and every ancestor up to the page's content, no previous sibling that is an element or non-blank text | **Round 4 found this row did not hold as first written** ("`kept()` runs only after `moved()` has returned nothing"): `moved()` also returns nothing behind a box that holds no text, where paged.js's own break moves a table whole, and `kept()` cut a kept-whole table there. As it stands: a table resumed from an earlier page is always the first node of its page (round 4, row 10: `rebuildAncestors()` runs only for a page's first node), and there the break is the source tbody's start, a restart; a table that is the first thing on its page and not resumed leaves a hidden caption and header, and the next page's break is the one it began at. With the condition removed, "a table a report keeps whole moves whole behind a box that holds no text" fails (ids on two pages); with it reduced to the DOM test alone, the resumed-table tests still pass, which is why no separate `data-split-from` test is kept. **Stated limit:** where a report keeps a `tbody` whole on a table longer than a page, the step acts on every page and prints one row to a page until the rest fits (round 4: 120 rows on 123 pages), where the handler before printed 5 pages and lost 103 rows. Acting is not "right whatever put the row off the page"; it prints every row. |
| 9 | `kept()` | the rows after the first start the next page | the range restarts before the second body row | Agrees: each id once in every print where the step acted. |
| 10 | `moved()` | the table is resumed from an earlier page | `data-split-from` on the table tag | Agrees (read by round 3). |
| 11 | `moved()` | this element is kept with the table by its own rule | the previous sibling carries `data-break-after="avoid"` | Agrees for a heading. Differs for a caption piece; lines not changed here. |
| 12 | `moved()` | what moves is the first content of its parent | `contentBefore(up, start)` is false | Agrees for a heading that opens its section; row 14's limits apply. |
| 13 | `moved()`, new | the headings that would move with the table open the page, and the table does not | nothing prints before `start`, and something prints before the table | Agrees: the headings-open test, and with the branch removed that test prints no caption. |
| 14 | `contentBefore()` | something prints before this element | a non-blank text node or an image-like element precedes it | Differs both ways, unchanged code: a box that prints with no text reads as nothing, and text inside `display: none` reads as something. Its new use (row 13) then leaves the table where it is, the outcome before this branch. Row 8 rested on this scan too until round 4; it no longer does. |
| 15 | `after()` | the element paged.js's `elementAfter()` returns | the next sibling, or that of the nearest ancestor with one | Agrees (read against paged.js by rounds 2 and 3); with the climb cut, the closes-its-section test fails. |
| 16 | `unskipped()` | paged.js set this table aside | `data-undisplayed` on the tag | Agrees: paged.js's own mark. |
| 17 | `unskipped()` | the rule on the next element skipped this table | the first element not set aside after the table carries `data-previous-break-after="avoid"` | Agrees in every shape printed. Only `avoid`: a forced break is left (accepted, round 2). |
| 18 | `unskipped()` | no element asked for that rule on the next element itself | none of its previous sibling and the last-element chain inside it carries `data-break-after="avoid"` | Agrees (read); with the loop deleted, the table's-own-rule test fails. One exotic shape accepted in round 2. |
| 19 | `afterParsed` | paged.js has written its rules | chef's handler is registered after paged.js's own | Agrees (read by rounds 2 and 3). |

Nothing sits above its source of truth in the lines this branch added, outside the stated
exceptions: rows 1, 2, 11 and 14 are limits of code this branch did not change, row 8's limit under
a `tbody` kept whole and row 17's forced break are recorded in `research/table-engine.md`, and the
forced break also in the stub on the pagedown fork. Round 4 re-derived the 19 rows at `826472d`:
17 held, row 8 did not, and row 14's verdict was incomplete; both are as above now. Row 8's new
stand-in was checked by this session, by print and by mutation (`findings.md`, "Code-check round
4"), and by no reviewer after it.

## The prose, against the code as it stands

Round 3 walked 31 sentences and round 4 the same texts again. What each says of the row step now:

| text | where the step acts | the table with no header row |
|---|---|---|
| `chf_kable.js`, header and section comment | the first thing on its page, as a resumed table is | not said |
| `chf_kable.css` | resumed, or opens its page | not said |
| `?chf_kable` | not said: "it gets the page to itself", which holds once the table has moved | said |
| the vignette's limits | not said, as `?chf_kable` | not said |
| `CLAUDE.md` | only where no table moves | not said |
| `research/table-engine.md`, "A row and its page-mates" | said, with the reason | said |
