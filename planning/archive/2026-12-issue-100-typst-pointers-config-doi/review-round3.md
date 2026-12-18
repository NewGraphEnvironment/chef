## Checklist read

- code-check-r.md: `R CMD build` ships every top-level directory; `cffr::cff_create()` writes a CRAN DOI; Reproducibility. The other headings not read (index read).
- code-check-shell.md: `gh` CLI; `git diff a..b` compares TIPS; `grep -c` prints the count; `gh api` prints an HTTP error's body. The other headings not read.
- code-check-spatial.md: none (no spatial code in the diff).
- code-check.md: the prose of all 14 H3s under Mechanisms (tables skipped); Documentation Staleness; An assertion that matches an interpolated value; A link to a repo-hosted artifact. The other headings not read.
- index, diff and changed files read from file.

## Clean

No issues found.

## Mechanism behind rounds 1 and 2

A sentence about a population was written from the set already in hand (what the plan and its review had met), and each correction re-checked the members named rather than listing the population. Checking that every named member is true cannot show that none is missing, so round 2 found the list still short. The round 1 `findings.md` errors are the other half: a correction made in one copy of a fact (`task_plan.md`, from the plan review) left the plan-time copy elsewhere. Cutting the list closes the first. For the rest, this round listed the population (all 101 issues and PRs and 62 issue comments; PR review comments are none; `git grep` over `origin/main`) and compared each copy.

## Where it reaches

| place and claim | verdict | how checked |
|---|---|---|
| task_plan.md and findings.md frame, #100: three pointers name the missing section | holds | scan of every body and comment: the only open records carrying the old pointer were #12 and #36 (now #96 and #100 only describe it); in the tree, `CLAUDE.md` |
| task_plan.md decision: closed records are history, and #96's three include none of them | holds | scan hits in closed records (#3, #4, #13 bodies; #5, #37; comments on #1, #3, #4; #6 to #9 for the other heading) are none of `CLAUDE.md`, #12, #36; the sentence names no list |
| review-plan.md finding 5 and its annotation; progress.md on rounds 1 and 2 | holds | the finding's list is marked as not holding; progress.md matches both round files |
| findings.md: no file but `CLAUDE.md` outside `planning/archive/` points at the section; the archive's #3 and #4 records stay | holds (this is a list too) | `git grep` and a scan across line breaks: archive pointers to the missing section are in the #3 and #4 folders only; other hits describe the move or cite a different heading |
| findings.md: #12 and #36 each cite it once, at the named places | holds | GraphQL edit history of both bodies: one old pointer each, replaced, no other change of substance |
| findings.md: `CLAUDE.md` lines 44-46; headings of both research files; verdict, list-of-tables line, "rows kept whole" bullet | holds | read at 87723ae and at HEAD |
| findings.md and task_plan.md: #36's pointer and the verdict's place | holds | "opening paragraph", "first bold sentence" and "whose opening states it" all name line 5 |
| findings.md: table-functions.md lists the per-function issues | holds | its Issues line; titles of #6 to #9 |
| findings.md: no `Config/DOI`, no development heading at plan time; `inst/CITATION`; gq's DOI | holds | `git show 87723ae:`, the file, `gh api` on gq |
| findings.md and task_plan.md: record 25333097, v0.4.0, creator, related identifier, concept DOI; the sweep's 403 | holds | Zenodo API; `doi.org` chain; the #98 archive's review-round3.md |
| review-plan.md findings 3 and 8 | holds | lines 63-66; no `proposed` or `settled` in either file |
| progress.md: what moved on main | holds | `git diff --stat 87723ae origin/main`; the one other file moved is not a plan file |
| progress.md and task_plan.md: the two old sentences count 1 then 0; an unrelated "in the same file type" below | holds | `grep -c` at 87723ae and HEAD above the marker |
| progress.md: `citation("chef")` none from origin/main, the DOI from this branch; `toBibtex()`; `read.dcf()` | holds | scratch installs of both |
| progress.md: recipe writes `doi`, `message`, `preferred-citation`, validates | holds | flows `v1` recipe on a scratch copy, cffr 1.3.0 |
| progress.md: Zenodo now resolves to v0.4.1 | holds | `doi.org` chain ends at the newer record |
| progress.md and task_plan.md: 1017 expectations, 0 failed, 0 errors, 1 skipped, 13 warnings | holds | `devtools::test()` with `NOT_CRAN=true` on a copy of HEAD: same five numbers |
| NEWS.md bullet; DESCRIPTION field | holds | install and recipe above; the citation workflow triggers on a `DESCRIPTION` push to `main` |
| CLAUDE.md two sentences | holds | both targets exist and the quoted heading is a `##` heading |
| issues 12 and 36, live bodies | holds | new targets hold what each sentence cites |

One note, not a finding: the tree grep in Phase 1's last box also returns nothing outside the excluded folders on `origin/main`, so it could not have failed on the `CLAUDE.md` pointer. The `grep -c` pair in the box above it can, and the wider scan here agrees with the result.

Not re-run this round: the `members_check.sh` boxes.
