# Findings — Backlog move 12: Typst pointers and Config/DOI (#100)

## Issue context

**If we do it:** each pointer to the Quarto with Typst findings leads to the file that holds them, and `DESCRIPTION` names chef's Zenodo concept DOI, so `citation("chef")`, `CITATION.cff` and anything else that reads `DESCRIPTION` see that each release is archived with a DOI. **If we never do:** three pointers lead to a section that is not there, and anything that decides from `DESCRIPTION` reads chef as a package with no DOI.

Sections 15 and 16 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 12, and places it nowhere in `planning/backlog.md`.

## Batch 15: Typst pointers

**Why here:** three pointers name a "Quarto with Typst" section of `research/table-engine.md` whose findings now live in `research/table-quarto-typst.md`. Each is pointed at the part that holds what it cites: `CLAUDE.md` at "What chef would supply to print through Typst", #12 (the book's empty list of tables) at "The book", and #36 (the verdict that Typst becomes the second print renderer) at the file, whose opening states it. The `CLAUDE.md` sentence changes in this move's PR; #12's and #36's bodies are edited on GitHub before it merges, and the build checks both, since the diff does not show them.

**Touches:** `CLAUDE.md`; the bodies of #12 and #36, edited on GitHub.

**Decided at the gate:** nothing left to decide. Decided 2026-12-18: the same `CLAUDE.md` paragraph's "Names are proposed in that file" is reworded too, pointing at `research/table-functions.md`, where the function names are.

| issue | title |
|---|---|
| #96 | Three pointers name a "Quarto with Typst" section of table-engine.md that lives in table-quarto-typst.md |

## Batch 16: Config/DOI

**Why here:** one `DESCRIPTION` field that `inst/CITATION`, the citation workflow and the release gate already read. The concept DOI (the one that resolves to the latest version) comes from chef's Zenodo record.

**Touches:** `DESCRIPTION` (the field just before `Config/testthat/edition`, away from the `Version` and `Date` lines a release rewrites), `NEWS.md` (a bullet under the development heading). `CITATION.cff` is rewritten by the citation workflow on the merge.

**Decided at the gate:** nothing to decide. The owner decided on 2026-12-17 that chef's coordinator release row carries the DOI.

| issue | title |
|---|---|
| #99 | Add the Zenodo concept DOI to DESCRIPTION as Config/DOI |



## Measured at the plan, 2026-12-18

- `CLAUDE.md` lines 44-46 on `origin/main`: "Names are proposed in that file and settled one issue per function. A second print renderer, Quarto with Typst, comes after pagedown (#4); what chef must supply for it, a row taller than a page among them, is in the same file, \"Quarto with Typst\"." "That file" is `research/table-engine.md`, which has no such section (its headings: The answer, What was rendered, Results, Why each engine came out the way it did, lt as the engine, Limits) and links `research/table-quarto-typst.md` from its `**Verified:**` line.
- `research/table-quarto-typst.md` headings: What was rendered, Results, The book, HTML tables and juice, What chef would supply to print through Typst, Limits. "What chef would supply" lists "rows kept whole, with a row taller than a page split before it prints"; "The book" lists "Its list of tables is empty for Quarto's tables"; the opening paragraph states the verdict (Typst becomes chef's second print renderer, built after pagedown).
- #12's body cites the Typst section once ("#4's answer"); #36's once ("Why it matters to chef"). Neither is in the tree: the diff does not show them, so the build reads both from GitHub.
- No file but `CLAUDE.md`, outside `planning/archive/`, points at the missing section (the archive's #3 and #4 records stay as written).
- `research/table-functions.md` is "The chf_ table functions as built"; its `**Issues:**` line lists the per-function issues, so "settled one issue per function" holds there.
- `DESCRIPTION` has no `Config/DOI`; `inst/CITATION` passes `doi = meta$\`Config/DOI\``. The sibling `gq` carries `Config/DOI: 10.5281/zenodo.23524719`. `NEWS.md` opens at `# chef 0.4.0` with no development heading (the release commit consumed it).
- Zenodo's API answered here (the sweep's earlier read got a 403 and used DataCite): `conceptdoi` 10.5281/zenodo.24839797, record 25333097 is v0.4.0, creator Irvine, Allan, related identifier the repository's `v0.4.0` tag (`isSupplementTo`). `doi.org` redirects the concept DOI to that record.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `gh issue view N --json title,state,body,comments -q` with a multi-line template printed nothing | read each field in its own call |
