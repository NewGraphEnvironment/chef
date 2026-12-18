# Code check round 2, branch 98-backlog-sweep-2026-12-17

## Checklist read

- code-check.md: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and "Documentation Staleness". Not read: the other 13 under `## Rules that stand alone`, 6 under Security, 5 under Spreadsheets and PDFs.
- code-check-r.md: none read (no R in the diff); 136 headings not read.
- code-check-shell.md: none read (the only shell is the resume block's plain git commands); 77 headings not read.
- code-check-spatial.md: none read (no spatial code); 101 headings not read.
- index, diff and changed files read from file

## Clean
No issues found.

## Checked and holding

- Round 1's fix (1ac43ad), `planning/backlog.md` section 15 against #100's batch 15: both give the same three targets. Each target holds what its pointer cites in `research/table-quarto-typst.md`: "What chef would supply to print through Typst" lists the row taller than a page that `CLAUDE.md` names; "The book" has the titled, empty list, the `quarto-float-tbl` kind, the raw `#outline` and the `lot:` version note that #12 cites; the opening states the verdict #36 cites.
- Round 1's other fix: the resume block carries the two placeholders, and no added line in the branch holds a home-directory path, host, port or local env file.
- Parser: `list` reads 12 moves, with move 12 open, lane C, sonnet; `lanes` prints `FREE 11 12`; `next` names #94; `free` lists #94 and #100; `unplaced` over the 10 open issues prints only #98. On a copy, `tick` for #100 changed the move 12 row and the carry lines of sections 15 and 16, nothing else.
- #100's batches, Touches and decisions agree with `planning/backlog.md`; the answer on #98 (author OWNER) is option a as parked at d171e2a.
- #96's premise: `research/table-engine.md` has no Typst section and no "propos" text; `CLAUDE.md`, #12 and #36 each cite the missing section once. `research/table-functions.md` lists the functions by name.
- #99's premise: `DESCRIPTION` has no `Config/DOI`; `inst/CITATION` and the shared citation workflow at `v1` read it. wet (public) carries it just before `Config/testthat/edition`. The workflow runs on a `DESCRIPTION` change on `main`.
- `NEWS.md` has no development heading now; the last branch to need one added `# chef (development version)` itself, so batch 16's line can be followed as written.
- `private_refs.sh` over the branch: 0 added. `origin/main` is still at afe1a55 after a fetch.

Not re-checked: chef's Zenodo record and lt's CRAN version (round 1 read both).
