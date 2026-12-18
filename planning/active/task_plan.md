# Task: Backlog move 12: Typst pointers and Config/DOI (#100)

**If we do it:** each pointer to the Quarto with Typst findings leads to the file that holds them, and `DESCRIPTION` names chef's Zenodo concept DOI, so `citation("chef")`, `CITATION.cff` and anything else that reads `DESCRIPTION` see that each release is archived with a DOI. **If we never do:** three pointers lead to a section that is not there, and anything that decides from `DESCRIPTION` reads chef as a package with no DOI.

Sections 15 and 16 of `planning/backlog.md`: one phase per batch, one PR.

## Decided at the gate

No plan gate in this pane: parked for the coordinator's plan gate. Nothing is left to the owner.

- Decided 2026-12-18 (the sweep's answer): `CLAUDE.md`'s "Names are proposed in that file" is reworded too, pointing at `research/table-functions.md`, where the function names are (in the table-functions file, "The functions as built").
- Decided 2026-12-17 (the owner): chef's release row in the coordinator carries the DOI, so a release cut after `Config/DOI` lands passes the release gate once that row is in. Nothing to build here for that.
- Decided in the plan: the DOI is the **concept** DOI, `10.5281/zenodo.24839797`, which resolves to the latest version. Read 2026-12-18: Zenodo's API lists record 25333097 (v0.4.0, supplement to the repository's `v0.4.0` tag, creator Irvine, Allan) with `conceptdoi` 10.5281/zenodo.24839797, and `https://doi.org/10.5281/zenodo.24839797` answers 302 to that record. The version DOI 10.5281/zenodo.25333097 is not used: it names one release.
- Decided in the plan (review): closed issues #3, #4 and #7 and the PRs that closed them cite the same dead pointer (#7 also cites a heading, "The function names this leads to", that no longer exists in `research/`). They are history and stay as written; the PR body says so. #96 names three pointers, and these are not among them.
- Decided in the plan: `planning/backlog.md` is not edited: `/gh-pr-merge` ticks move 12 on the merge.
- Decided in the plan: `Bump: patch` (a pointer fix and one metadata field; no function changes).

## Phase 1: Batch 15, Typst pointers (#96)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" NewGraphEnvironment/chef 100 <branch> --batch 15` (T from `soul_published_tree`; no `--skip`: no member was settled at the gate)
- [x] `CLAUDE.md`, the engine paragraph (lines 44-46 on `origin/main`): "Names are proposed in that file and settled one issue per function" is reworded in the past tense, because `research/table-functions.md` is the functions "as built" and has no "proposed" (for example "The names were settled one issue per function, in [`research/table-functions.md`](research/table-functions.md)"); "is in the same file, \"Quarto with Typst\"" becomes a pointer to [`research/table-quarto-typst.md`](research/table-quarto-typst.md), "What chef would supply to print through Typst". Rewrap only the sentences changed (from line 44 on; the paragraph is already ragged, so no wider reflow).
- [x] #12's body: its "#4's answer" paragraph cites `research/table-engine.md`, "Quarto with Typst" for the book's empty list of tables. Point it at `research/table-quarto-typst.md`, "The book" (its third bullet, "Its list of tables is empty for Quarto's tables"). Edit the body (`gh issue edit 12 --body-file`), a public body: no private names. Leave its other pointer (`research/table-engine.md`, "Why each engine came out the way it did") as it is: it still resolves.
- [x] #36's body: its "Why it matters to chef" paragraph cites `research/table-engine.md`, "Quarto with Typst" for the verdict that Typst becomes the second print renderer. Point it at `research/table-quarto-typst.md`, whose first bold sentence ("Typst prints the long table at 9 columns as a book, so it becomes chef's second print renderer") states it. Leave its `research/table-engine/probe_juice_cut.R` pointer: it still resolves.
- [x] Prove it, in both directions, checks that can fail: `grep -c 'in the same file'` and `grep -c 'Names are proposed in that file'` over `CLAUDE.md` above the soul-conventions marker go from 1 to 0 (an unrelated "in the same file type" sits below it); each new link target in `CLAUDE.md` is a file that exists, and the quoted heading "What chef would supply to print through Typst" is a `##` heading in it. A script reads #12's and #36's bodies from GitHub and checks every `research/...` path they name exists and every `"Heading"` quoted after one is a `##` heading in that file. **Run it before `gh issue edit`** (it must report the two missing "Quarto with Typst" sections; it cannot be re-run on the old bodies afterwards) and after (it reports none).
- [x] Tree grep over the pointer shape, outside `planning/archive/`, `planning/active/` and `planning/backlog.md` (which describe this move and are not pointers): `grep -rn 'table-engine.md.*Quarto with Typst' --include=*.md --include=*.R --include=*.Rmd --include=*.yml .` finds nothing.

## Phase 2: Batch 16, Config/DOI (#99)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" NewGraphEnvironment/chef 100 <branch> --batch 16`
- [ ] `DESCRIPTION`: add `Config/DOI: 10.5281/zenodo.24839797` on the line just before `Config/testthat/edition: 3`. Leave `Version` and `Date` alone: a release rewrites them.
- [ ] `NEWS.md`: open a `# chef (development version)` heading above `# chef 0.4.1` (the release that landed after the park), with one bullet: `citation("chef")` and `CITATION.cff` carry chef's Zenodo concept DOI, which resolves to the latest release. Say it in terms of what a reader gets, not the field.
- [ ] Prove `inst/CITATION` reads it: install the branch into a scratch library (`R CMD INSTALL --library=<tmp> .`) and read `citation("chef", lib.loc = <tmp>)`; its `doi` must be `10.5281/zenodo.24839797`, and `toBibtex()` must print it. Also run the same install from `origin/main` and show `doi` absent, so the check can fail.
- [ ] `read.dcf("DESCRIPTION", "Config/DOI")` returns the DOI with no trailing space (the citation workflow reads it with `read.dcf()`).
- [ ] `CITATION.cff` is not edited: the citation workflow rewrites it from `DESCRIPTION` on the merge. After the merge, check it carries `doi` (owed below).

## Owed at the end (reported, done after merge)

- [ ] After the merge, once the citation workflow has run on `main`, confirm `CITATION.cff` carries `doi: 10.5281/zenodo.24839797` (`git fetch` then read `origin/main`'s file; the workflow's bot commit starts no run of its own).

## Validation

- [ ] Tests pass (`devtools::test()`; no R code changes, so the count is the one on `origin/main`)
- [ ] `/code-check` clean (once over the branch, `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] `R CMD check` passes on the PR (a new `Config/DOI` field is a valid DESCRIPTION field)
- [ ] The PR body carries `Bump: patch` on its own line
