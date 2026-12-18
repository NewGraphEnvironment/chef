## Outcome

`rows_split()`, the test helper that refuses a printed PDF in which a table row split across pages, now sees a split whichever words it moves (#89). It balances characters: from each page boundary to the table's end, the printed text must be one header a page and the rows whose ids come after the boundary, and the first table page must hold exactly its header and rows. The issue's own direction, to count any word above a page's first id that is not a header word, was measured first and would have reported a split on every page, since `chf_kable()` centres its cells and a whole row prints its upper lines above its id. The example table keeps its 120 sites: the rule that had left one out, because the old check could not have seen it split, moved into `data-raw/testdata_fiss.R` as the record of how the table was picked. The paged figures rebuilt byte-identical. Nothing a user of the package sees changed.

## Measurement

macOS, letter pages, the 120-row PSCIS table (13 page boundaries) and the 120-row example table (10):

- Prints with no split row read 0: both long tables, a table starting low on a page, and one of five rows.
- One printed line moved to the next page, at each of 23 boundaries: the old check saw 17, the new one 23. A lone header word or a lone digit added there: 0 and 23.
- A line that skips a page: 3 of 21 and 21 of 21. The first page's last line lost: 0 of 2 and 2 of 2.
- Rows allowed to break: 13 boundaries off on the PSCIS table and 12 on the example table, where the old check counted 9 and 9.
- Text moved across page boundaries at 432 heights on the stored prints: 29 read 0, each a move of whole rows (`review-round4.md`).

Two wrong turns: a one-page test made from the long print's first page read as a split, because `kable()` sets a column's decimals over the whole table, so it prints its own five rows instead; and the plan's reason for folding Unicode first was true only of the prototype (`review-round3.md`).

Not shown by the check: a row cut where it is blank, which moves no text.

## Evidence

`findings.md` holds the prototype and its counts; `review-round*.md` the four review rounds. The PDFs were scratch prints by `render_chf_kable()` and are not kept.

## Owed

- Tick move 11 and batch 14 in `planning/backlog.md` at the merge.
- CI's Linux run is the first with fonts other than macOS's: its result is on the pull request.

Closed by: the pull request for branch 94-backlog-move-11-a-row-split-check-that-s
