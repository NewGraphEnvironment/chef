# Findings — Backlog move 6: how paged.js lays a table out across a page (#70)

## Issue context

**If we do it:** chef's paged.js handler is checked against the two page-layout faults still open: a row that prints taller beside its page-mates than alone, and a table after a page-opening heading that prints its caption and first rows twice. Each is fixed in chef or, if the fault is pagedown's, reported upstream from our fork. **If we never do:** a row a few lines short of a page can still hang `chrome_print()` with no warning, and a table straight after a chapter's heading can print twice, after a blank page.

Backlog move 6 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR into `scaffold`.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 6, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` folds it into another move.

## Batch 7: How paged.js lays a table out across a page (#66, #38)

**Why together:** both are faults in how paged.js places a `chf_kable()` table on a page, seen only in a print, and both need the same instrument: a probe that prints a book through chef's handler and reads each row's page and height back from the laid-out pages (`research/table-engine/probe_browser_fit.R` and `probe_caption_low.R` already do half of it), plus print tests through the tests' render helper. #66 is a bound the handler must learn; #38 may not be chef's at all.

**Touches:** `inst/chf_kable/chf_kable.js`, `inst/chf_kable/chf_kable.css`, `tests/testthat/test-chf_kable.R`, `tests/testthat/helper-render.R`, `research/table-engine/`, `research/table-engine.md`

**Decide at the gate:**
- #66: which bound the handler measures a row against. Measuring inside the whole table caught the hang and marked rows that print whole (row 119 of the plain test table), so it was declined at move 3. Candidates: the rows that can share the row's page, laid out together; or each column's widest unbroken run among the following rows only.
- #38: whether it needs chef's stylesheet or happens with a plain `knitr::kable()` table too. If the latter, it is pagedown's: fix it on our pagedown fork and draft the upstream report there, as #34's was (one draft is already open in the fork, about a first row that misses its page).

| issue | title |
|---|---|
| #66 | chf_kable(): a row that prints taller beside a later row's long word than alone can still hang the paged PDF |
| #38 | chf_kable(): a table right after a heading that opens a page prints its caption or first rows twice |
