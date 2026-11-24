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
| 8 | `onOverflow`, the order | paged.js's own break would restart the table or end the layout, so acting is right whatever put the row off the page | `kept()` runs only after `moved()` has returned nothing | Agrees by construction: `moved()` returns nothing, with a table at the overflow's start and no row staying, only for a table resumed from an earlier page or with nothing printing before it. There paged.js breaks at the source tbody's start (a restart) or at the break the page began at (the end). Final run: with `kept()` put before `moved()`, the kept-whole test fails under both rules. **This row replaces the third measure**: no reason is read from the row's box any more. |
| 9 | `kept()` | the rows after the first start the next page | the range restarts before the second body row | Agrees: each id once in every print where the step acted. |
| 10 | `moved()` | the table is resumed from an earlier page | `data-split-from` on the table tag | Agrees (read by round 3). |
| 11 | `moved()` | this element is kept with the table by its own rule | the previous sibling carries `data-break-after="avoid"` | Agrees for a heading. Differs for a caption piece; lines not changed here. |
| 12 | `moved()` | what moves is the first content of its parent | `contentBefore(up, start)` is false | Agrees for a heading that opens its section; row 14's limits apply. |
| 13 | `moved()`, new | the headings that would move with the table open the page, and the table does not | nothing prints before `start`, and something prints before the table | Agrees: the headings-open test, and with the branch removed that test prints no caption. |
| 14 | `contentBefore()` | something prints before this element | a non-blank text node or an image-like element precedes it | Differs both ways, unchanged code: a box that prints with no text reads as nothing, and text inside `display: none` reads as something. Its new use (row 13) then leaves the table where it is, the outcome before this branch. |
| 15 | `after()` | the element paged.js's `elementAfter()` returns | the next sibling, or that of the nearest ancestor with one | Agrees (read against paged.js by rounds 2 and 3); with the climb cut, the closes-its-section test fails. |
| 16 | `unskipped()` | paged.js set this table aside | `data-undisplayed` on the tag | Agrees: paged.js's own mark. |
| 17 | `unskipped()` | the rule on the next element skipped this table | the first element not set aside after the table carries `data-previous-break-after="avoid"` | Agrees in every shape printed. Only `avoid`: a forced break is left (accepted, round 2). |
| 18 | `unskipped()` | no element asked for that rule on the next element itself | none of its previous sibling and the last-element chain inside it carries `data-break-after="avoid"` | Agrees (read); with the loop deleted, the table's-own-rule test fails. One exotic shape accepted in round 2. |
| 19 | `afterParsed` | paged.js has written its rules | chef's handler is registered after paged.js's own | Agrees (read by rounds 2 and 3). |

Nothing sits above its source of truth in the lines this branch added, outside the stated
exceptions: rows 1, 2, 11 and 14 are limits of code this branch did not change, and row 17's
forced break is recorded in `research/table-engine.md` and the stub on the pagedown fork.

## The prose, against the code as it stands

Round 3 walked 31 sentences. Those it marked wider than the code said the row "keeps the page to
itself, whole", or described the third measure. Each now says where the step acts (a table resumed
from an earlier page, or one that opens its page) and that a table with no header row breaks its
row across two pages: `chf_kable.js` (header and section comment), `chf_kable.css`, `?chf_kable`,
the vignette's limits, `CLAUDE.md` and `research/table-engine.md`, "A row and its page-mates".
