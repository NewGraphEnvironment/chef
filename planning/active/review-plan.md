# Plan review for #100

Blockers raised: 0
Owner forks: 0

Reviewer: a Plan subagent, spawned 2026-12-18T15:11:43Z, read the plan against the issue, its comments and the files it names. Each finding was probed before it was folded or declined.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Gap | The `CLAUDE.md` "before" grep could not fail: no line names `table-engine.md` next to "Quarto with Typst", before or after the edit | folded: replaced by `grep -c` counts of the two sentences going 1 to 0, and checks that each new target and quoted heading exists |
| 2 | Gap | The final tree grep matched the plan's own files and `planning/backlog.md` (7 lines), so it never reached zero | folded: narrowed to the pointer shape and excluded `planning/active/` and `planning/backlog.md` |
| 3 | Gap | The list-of-tables line is the third bullet of "The book", not the first | folded; probed, `research/table-quarto-typst.md` lines 63-66 |
| 4 | Gap | #36's pointer is in "Why it matters to chef", not the closing paragraph, and the verdict is the file's first bold sentence (line 5), not its opening paragraph | folded; probed |
| 5 | Scope | Closed #3, #4 and #7 and their PRs cite the same dead pointer (#7 a heading that no longer exists) | folded as a decision: history, left as written, said in the PR body. Corrected at the build (code-check round 1): the same pointer is in #3, #4, #5 and #37; #7 cites only the other missing heading, and #14 neither |
| 6 | Gap | `progress.md`'s last line named a `### Resume` block not yet written | folded: the line says the park appends it; the block is appended at step 10 |
| 7 | Gap | "Reflow the paragraph" conflicts with "change nothing else": the paragraph is already ragged | folded: rewrap the changed sentences only |
| 8 | Gap | "Names are proposed in that file" would be false at `research/table-functions.md`, which is "as built" with no "proposed" | folded: reworded in the past tense; probed, no hit for `proposed` or `settled` in either file |
| 9 | Ordering | The pre-edit script run must come before `gh issue edit` | folded: stated in the checkbox |
| 10 | Scope | `planning/backlog.md` is ticked by the merge, not edited | folded as a decision |
| 11 | Assumption | Concept DOI, `inst/CITATION`, the citation workflow, the `Config/DOI` placement and the NEWS heading form all hold | no change; the reviewer ran the equivalent `inst/CITATION` read with and without the field |
| 12 | Gap (owner) | Concept DOI only, or also the version DOI | declined as an owner fork: a mechanism the plan decides (the concept DOI follows the latest release, which the owner's wording in #99 asks for) |

## Files the plan names

CLAUDE.md
DESCRIPTION
NEWS.md
inst/CITATION
research/table-quarto-typst.md
research/table-functions.md
research/table-engine.md
planning/backlog.md
.github/workflows/update-citation-cff.yaml
