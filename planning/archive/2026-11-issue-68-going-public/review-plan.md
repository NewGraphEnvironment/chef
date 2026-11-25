# Plan review for #68 (going public), 2026-11-22

Blockers raised: 3
Owner forks: 3

A background reviewer read the plan against the issue, its comment, the files it names and the
conventions it leans on. Each finding was probed before folding. This file goes public at the
flip, so it names nothing private: findings point at files and lines.

## Blockers

- **B1, `/gh-pr-merge` cuts no 0.1.0. Confirmed, folded.** chef was never tagged and its NEWS
  opens with a development header, so the release gate takes its development-NEWS route (one
  NEWS bullet, no bump, tag or release). `origin/main` holds only `README.md`, so a pre-bump on
  `scaffold` falls to the patch path and gives 0.1.1. Phase 4 now merges with `no-release` and
  cuts 0.1.0 by hand on `main`.
- **B2, the release PR's public scan flags three PDFs. Taken as reported, folded as open
  decision 3.** Compressed bytes in three PDFs under `research/table-engine/out/typst/`; the
  PDFs stay untouched.
- **B3, the plan's own files trip the scan. Confirmed, folded.** The first draft named a
  private issue number, the private notes repo and the conventions repo. The plan now
  describes them in words, says so at its top, and Phase 3 runs the scan on the branch.

## Assumptions

- **A1, the tree holds more than seven lines. Confirmed, folded.** Two more archive files carry
  the home directory in a dashed temp path; sixteen lines name the conventions repo. Both in
  Phase 1.
- **A2, a history rewrite cannot clear the PR refs. Confirmed (25 `refs/pull/*`), folded** into
  open decision 1, which still recommends leaving history.

## Gaps

- **G1, the R&D tracking cross-reference. Folded:** exempt, per the public-repo rule.
- **G2, known GitHub-side hits and a host-label source. Folded** into Phase 5; the coordinator's
  in-flight comment is open decision 2.
- **G3, the private artifact link in two progress files. Folded** into Phase 1.
- **G4, `dev/dev.R:11-14`. Folded** into Phase 2.
- **G5, PR review bodies. Folded** into Phase 5.

## Ordering

- **O1, CLAUDE.md's post-release text sits on `scaffold` early. Folded:** worded for both states.
- **O2, `scaffold` deletion. Folded:** deleted after two checks; a mechanism decision.
- **O3, the install line before the release. Folded:** Phases 3 and 4 back to back, before the flip.
- **O4, the `--public-clean` order. Folded** into owed: commit, push, check, then the flip.

## Scope

- **S1, comment edits leave revisions. Folded:** each joins the owner's list.
- **S2, version 0.1.0. Kept**, named in the decisions.
- **S3, the ecosystem row. Agreed**; `readme: true` added to the owner's options.

## Acceptance

- **C1, `--above` flags chef's own name. Folded:** expected until the flip.
- **C2, #68's `--public-clean` box. Folded:** #68 closes after the flip session.
- **C3, "zero current hits" needs its exemptions. Folded:** defined in Phase 5.
- **C4, `CITATION.cff`. Folded:** dropped; the issue does not ask for it.

## Files the plan names

```
CLAUDE.md
.claude/visibility
README.Rmd
README.md
DESCRIPTION
NEWS.md
_pkgdown.yml
.github/workflows/pkgdown.yaml
.github/workflows/R-CMD-check.yaml
dev/dev.R
planning/backlog.md
planning/archive/2026-11-issue-1-table-engine/task_plan.md
planning/archive/2026-11-issue-13-tall-row/review-round2.md
planning/archive/2026-11-issue-13-tall-row/review-round3.md
planning/archive/2026-11-issue-19-dt-filter-outdec/README.md
planning/archive/2026-11-issue-19-dt-filter-outdec/findings.md
planning/archive/2026-11-issue-19-dt-filter-outdec/progress.md
planning/archive/2026-11-issue-19-dt-filter-outdec/task_plan.md
planning/archive/2026-11-issue-33-col-width-min/review-round2.md
planning/archive/2026-11-issue-33-col-width-min/review-round3.md
planning/archive/2026-11-issue-34-caption-low/findings.md
planning/archive/2026-11-issue-34-caption-low/progress.md
planning/archive/2026-11-issue-34-caption-low/review-34.md
planning/archive/2026-11-issue-34-caption-low/task_plan.md
planning/archive/2026-11-issue-53-pkgdown-site-article-readme/review-round3.md
planning/archive/2026-11-issue-54-column-widths/findings.md
planning/archive/2026-11-issue-54-column-widths/progress.md
planning/archive/2026-11-issue-55-browser-fit/progress.md
planning/archive/2026-11-issue-55-browser-fit/review-round2.md
planning/archive/2026-11-issue-63-captions-licence/progress.md
research/table-engine
```
