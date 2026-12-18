# Code check round 3, branch 98-backlog-sweep-2026-12-17

## Checklist read

- code-check.md: the prose of all 14 headings under `## Mechanisms` (table rows skipped), "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present". Not read: the other 23 headings (Rules that stand alone, Security, Spreadsheets and PDFs).
- code-check-r.md: none read (no R in the diff); 136 headings not read.
- code-check-shell.md: none read (the only shell is the resume block's plain git commands); 77 headings not read.
- code-check-spatial.md: none read (no spatial code); 101 headings not read.
- index, diff and changed files read from file

## Clean
No issues found.

## The mechanism behind round 1's findings

1. **Several sources folded into one instruction.** Three pointers, each citing something different, were given one target that had been checked against one of them. The rule is code-check.md "A guard's scope, escape hatches, and remedies": run a compressed claim against each source, not against itself.
2. **Generated text copied into a public file.** The resume block came from a template that fills in a local path.

## Every instruction a build would follow, against its target

Each is in `planning/backlog.md` sections 15 and 16 and in #100, which agree.

| instruction | what the target holds | verdict |
|---|---|---|
| `CLAUDE.md` to "What chef would supply to print through Typst" (1ac43ad) | the heading exists; it lists what chef must supply, the row taller than a page among them | holds |
| #12 to "The book" (1ac43ad) | the heading exists; titled but empty list, kind `quarto-float-tbl`, the raw `#outline`, and `lot:` ignored before 1.11 for a single Typst document | holds |
| #36 to the file, whose opening states the verdict (1ac43ad) | the first sentence after the header says Typst becomes chef's second print renderer | holds |
| "Names are proposed in that file" to `research/table-functions.md` | `research/table-engine.md` proposes no names; `table-functions.md`, "The functions as built", lists each function | holds |
| three pointers, and no others | one each in `CLAUDE.md`, #12 and #36; none elsewhere outside `planning/` | holds |
| `Config/DOI` just before `Config/testthat/edition` | that field exists, away from `Version` and `Date`; a public sibling package carries it there as a bare DOI | holds |
| the concept DOI read from chef's Zenodo record | the record exists: DataCite lists a concept DOI with v0.3.1 and v0.4.0 as its versions. Zenodo's own API answered 403 here, so this was read from DataCite | holds |
| `NEWS.md` bullet under the development heading | no such heading now (top is `# chef 0.4.0`); #81's commit added `# chef (development version)` with its bullet, so the build does the same | holds |
| nothing else changes in this repo | `inst/CITATION` evaluated with the field added prints the DOI; the shared citation workflow at `v1` writes `doi` from it, on a `DESCRIPTION` push to `main` | holds |

For the second mechanism: no added line in the branch diff holds a home-directory path, port, local host or local env file.

## Also checked

- Parser: `list` reads 12 moves and each Moves and Order row has 7 cells; `lanes` prints `FREE 11 12`; `next` names #94; `free` lists #94 and #100; `unplaced` over the 10 open issues prints only #98. On a copy, `tick 100` changed the move 12 row and the carry lines of sections 15 and 16, nothing else.
- #100 differs from the draft in `task_plan.md` only in batch 15's targets and the decision line, as intended.
- Singles: #12, #36, #78 and #80 have no comment or body edit since the last pass; lt on CRAN is 0.5. `origin/main` is still at afe1a55 after a fetch.
