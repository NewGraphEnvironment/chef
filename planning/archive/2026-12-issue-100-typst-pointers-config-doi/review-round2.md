## Checklist read

- code-check-r.md: `R CMD build` ships every top-level directory; `cffr::cff_create()` writes a CRAN DOI; Reproducibility. The other headings not read (index read).
- code-check-shell.md: `gh` CLI; `git diff a..b` compares TIPS; `grep -c` prints the count; `gh api` prints an HTTP error's body. The other headings not read.
- code-check-spatial.md: none (no spatial code in the diff).
- code-check.md: the prose of all 14 H3s under Mechanisms (tables skipped); Documentation Staleness; An assertion that matches an interpolated value; A link to a repo-hosted artifact. The other headings not read.
- index, diff and changed files read from file.

## Checked and holding

- `CLAUDE.md`: both new targets exist, and the quoted heading is a `##` heading in `research/table-quarto-typst.md`.
- Issue 12 and 36 bodies (read live): every `research/` path exists and every heading quoted after one is in that file.
- Zenodo (read live): concept DOI 10.5281/zenodo.24839797 covers v0.4.0 and v0.4.1, and `doi.org` answers 302. The flows `v1` citation recipe writes `doi` from `Config/DOI`, and the caller triggers on a `DESCRIPTION` push to `main`.

## Findings

No defect in `CLAUDE.md`, `DESCRIPTION`, `NEWS.md` or the two issue bodies. One wrong statement in the committed planning prose:

- **[severity: fragile]** planning/active/task_plan.md:14 (same claim at planning/active/review-plan.md:14, finding 5's annotation) : this is the claim rounds before this one already corrected (earlier-round items 1 and 2), and it is still incomplete. It says the closed records citing the same dead pointer are issues #3 and #4 and PRs #5 and #37. Closed issue #13 cites it too: its body, section "On Typst (#4, 2026-11-18)", ends "(`research/table-engine.md`, "Quarto with Typst")". The line also says "the PR body says so", so the short list would be copied into the public PR body. The second half is incomplete in the same way: "closed issue #7 cites a different missing heading" is true of #7, but closed issues #6, #8 and #9 (and a comment on #1) cite that same missing heading, "The function names this leads to". Found by searching every issue and PR body and every issue and review comment in the repo for both heading strings. Fix: name #3, #4, #13 and PRs #5 and #37 for the Typst pointer, and #6 to #9 for the other heading (or do not enumerate the second set in the PR body).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
