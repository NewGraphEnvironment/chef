# Plan review of the backlog sweep for #98

Blockers raised: 1
Owner forks: 1

Run 2026-12-17 by a Plan agent, synchronously before the baseline, briefed as `/backlog-sweep` step 7 asks: each batch's Touches against every file its members' bodies name, each closure against its issue's asks (there are none). Each finding was probed before it was folded or declined.

## Blocker

- **The plan exists only locally: untracked, unpushed, no Resume block, no `review-plan.md`.** Declined as a finding about the plan: the review ran before the baseline commit by design (a `park review`), and the commit, the Resume block, this file and the push follow it.

## Gap

- **Batch 15's target is the file, not its section.** Probed: `research/table-quarto-typst.md` line 74 is "What chef would supply to print through Typst", which is what `CLAUDE.md`'s sentence describes. Folded: the report, section 15 and the umbrella name the heading.
- **`CLAUDE.md`'s "Names are proposed in that file" is a second dead pointer in the same paragraph.** Probed: `research/table-engine.md` holds no "propos" text; the function names are in `research/table-functions.md`. A scope fork, so not decided here: open decision 1 in `task_plan.md`, batch 15's gate.

## Assumption

- **"No other file in the tree points at the missing section" is false.** Probed: `planning/archive/2026-11-issue-3-quarto-typst/README.md:11` cites it. Folded: reworded to "outside `planning/archive/`, which stays as written".
- Premises confirmed by the review: `inst/CITATION` reads `Config/DOI`; the citation workflow runs on a `DESCRIPTION` change on `main`; #12 and #36 each cite the section once; the conventions repo's allowlist row for chef is `release+doi`, and its release rule waits on nothing here.

## Ordering

- **A release commit rewrites `DESCRIPTION`'s `Version` and `Date`, beside which batch 16 could add its field.** Probed: wet carries `Config/DOI` just before `Config/testthat/edition`. Folded: section 16 and the umbrella say where the field goes.
- **The sweep's PR appends beside the lines move 11's tick edits.** Folded: Phase 1 merges `origin/main` before step 5 and again before `/gh-pr-push` (a merge, not the rebase the review named: the branch's notes cite its commit SHAs).

## Scope

- **`NEWS.md` in batch 16's Touches; precedent is mixed.** Declined: the package convention puts a bullet under the development heading on the branch and leaves the version to the merge; the Touches line now says so.
- Singles re-checked by the review (#12, #36, #78, #80): none closes or moves. Agreed.

## Acceptance

- **"Carried in move 12's PR" overclaims for the two issue-body edits, which happen on GitHub.** Folded: Order row 15, section 15, the report and the umbrella say the bodies are edited on GitHub before the PR merges, and that the build checks both.
- The umbrella draft agrees with the appended sections; the #900 stand-in is replaced at step 7.

Public fitness: nothing to fix (the review's read; step 6's scan over the plan files also printed `SCAN: clean`).

## Files the plan names

planning/backlog.md
planning/active/findings.md
CLAUDE.md
DESCRIPTION
NEWS.md
inst/CITATION
CITATION.cff
research/table-engine.md
research/table-quarto-typst.md
research/table-functions.md
