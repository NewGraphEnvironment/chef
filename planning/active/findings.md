# Findings: chf_kable(): a table starting low on a page loses its caption when the first row moves to the next page (#34)

## Issue context

If we do this, a chf_kable() table that starts low on a page keeps its numbered caption in the paged PDF; if we never do, such a table prints without "Table N:" while cross-references still name it.

## What

`.chf-kable tr { break-inside: avoid; }` (#7) keeps the first row whole. When the table starts low on a page and its first row does not fit the space left below the caption and header, the row moves whole to the next page. The caption and header stay behind in a table fragment with no body row, and pagedown's `hideEmptyTables()` (its `hooks.js`) hides that fragment; `repeatTHead()` gives the next page a header with no caption. The PDF has no "Table 1.1:" anywhere, though the cross-references still print "Table 1.1".

Found in the #13 code review (round 4): a table after 8 to 10 paragraphs of prose, row 1's comment 1,050 characters (about 0.6 of a page, below #13's split threshold). The same print on `scaffold` before #13 also lost the caption, so this predates #13. #13 handles only a first row too tall for a whole page, which breaks in place and keeps the caption.

## Options

- Keep the caption with the first row: e.g. a rule that lets the first row break when needed (`break-inside: auto` on the first row only), measured for lost cells as #13's probes were.
- Start the whole table on a new page when its first row will not fit below the caption (needs where the table starts on its page, which chef cannot know when it writes the HTML).
- Ask pagedown not to hide a fragment that holds a caption.

## Errors Encountered

| Error | Resolution |
|-------|------------|
