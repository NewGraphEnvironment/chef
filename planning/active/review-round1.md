## Checklist read

- code-check-r.md: `R CMD build` ships every top-level directory; `R CMD build` ships the `.git` FILE; `cffr::cff_create()` writes a CRAN DOI; Reproducibility. 132 of 136 headings not read.
- code-check-shell.md: `gh` CLI; `git diff a..b` compares TIPS; `grep -c` prints the count; `gh api` prints an HTTP error's body. 73 of 77 headings not read.
- code-check-spatial.md: none read in full (the diff has no spatial code). 101 headings not read.
- code-check.md: the prose of all 14 H3s under Mechanisms (tables skipped); Documentation Staleness; An assertion that matches an interpolated value; A link to a repo-hosted artifact. 22 of 39 headings not read.
- index, diff and changed files read from file.

## Checked and holding

- The three repointed targets hold what each sentence cites: `CLAUDE.md` to "What chef would supply to print through Typst"; issue 12 to "The book"; issue 36 to `research/table-quarto-typst.md`, whose first bold sentence states the verdict. Every `research/` path in the two live bodies exists.
- Zenodo: concept DOI 10.5281/zenodo.24839797 covers v0.4.0 and v0.4.1, and `doi.org` answers 302 for it.
- A scratch install of HEAD gives the DOI in `citation("chef")` and `toBibtex()`. The flows `v1` recipe, run on a scratch copy with cffr 1.3.0, writes `doi`, `message` and `preferred-citation.doi`, and the file validates.

## Findings

No defect in `CLAUDE.md`, `DESCRIPTION`, `NEWS.md` or the two issue bodies. Two wrong statements in the committed planning prose:

- **[severity: fragile]** planning/active/task_plan.md:14 (same claim at planning/active/review-plan.md:14) : "closed issues #3, #4 and #7 and the PRs that closed them cite the same dead pointer (#7 also cites a heading, "The function names this leads to", ...)". This is false for #7. Its body cites `research/table-engine.md`, "The answer" and "The function names this leads to". It mentions Quarto with Typst only in prose, with no section pointer. Its comments cite neither, and PR #14, which carried #7's work, has no "Quarto with Typst" string. The bodies of #3 and #4 and PRs #5 and #37 do cite the dead section. The line also says "the PR body says so", so the false claim would be copied into a public PR body. Correct it to: #3, #4 and PRs #5 and #37 cite the same dead pointer; #7 cites a different one, the missing heading "The function names this leads to".
  - **Rule:** none

- **[severity: fragile]** planning/active/findings.md:40-41 : two statements do not match the record.
  - Line 40 says #36 cites the section in its "closing paragraph". It is in "Why it matters to chef"; the body ends with "Before sending each" and "Done when". `review-plan.md` finding 4 caught this and `task_plan.md` was corrected, but this line was not.
  - Line 41 says "No file outside `planning/archive/` points at the missing section". `CLAUDE.md` did at that time, as line 38 of the same file records. It should read "No other file".
  - **Rule:** none
