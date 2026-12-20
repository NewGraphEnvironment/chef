# Plan review of #105 (backlog sweep 2026-12-19)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, the draft append, the six open issues and the code they name, on 2026-12-19 (spawned 18:10 UTC). It ran `backlog_moves.sh` `lanes`, `list`, `next` and `unplaced` on the draft from stdin, writing nothing: `FREE 13 14`, next `/planning-init #9013`, unplaced only #105. Each finding, with the verdict after a probe:

1. Gap: batch 17 also makes `research/table-functions.md:43` stale ("from `Remotes: yihui/lt` until lt 0.6 is on CRAN, #80"). Confirmed by reading the line; added to section 17's Touches line and the move 13 umbrella.
2. Assumption, wrong: staticimports' forwarder issue carries the same "chef installs lt from GitHub until lt 0.6 is on CRAN" sentence as fpr's, not only a version note. Confirmed (line 96 of its body); both bodies are named, and the "stays true" clause is gone.
3. Gap: "edited once this merges" belonged to no step. Folded: both bodies are edited on GitHub before the PR merges, worded true on both sides of it, and the build checks both, as section 15 did.
4. Assumption / Ordering: the shared check workflow installs from Posit Package Manager, which still served lt 0.5. Confirmed at 18:15 UTC (source and Ubuntu noble both `Version: 0.5`). Folded: the build waits for the package manager to list lt 1.0 before pushing. `xfun (>= 0.63)` stays, said so.
5. Acceptance: the install line had no proof; `NEWS.md` opens with `# chef 0.4.2`; `CITATION.cff` is rewritten on the merge. Folded: `pak::pkg_deps()` on the branch, a development heading, the citation note.
6. Gap: `probe_typst_columns.R:39-41` cuts `check_outputs.R` at the first `^pdfs <- sort` line. Confirmed; written into section 18 as a constraint (that line stays), in prose, since the build does not edit that file. `checks_quarto.csv` named beside `checks.csv`.
7. Gap: under a merge by key the six kableExtra rows are added by default, and `write_row()` keys on a configuration, not on `file`. Folded: the gate says its default and that it can be undone; the `file` key is unique in both files (166 and 129 rows), and the wording now says `write_row()` keeps rows it did not write.
8. Acceptance: neither fix had a proof. Folded: a fresh-worktree run keeps the 98 and 13 web rows (counts confirmed), in row order, reporting changed values; one subset run of the probe; the no-conclusion claim covers the two sibling results files, which carry `again` too (42 rows each, 2 FALSE, confirmed).
9. Scope: the two moves and the batch grouping stand; batch 18's "why here" named a topic. Folded: it names the shared cost.
10. Closures and placement: none missed; #36's three fork drafts still open, #12 still waits on a design choice. Declined nothing.
11. Build phases: workable; the stand-ins appear in exactly six places; `prwaits` and `unwait` are no-ops. Nothing to fold.

## Files the plan names

planning/backlog.md
planning/active/findings.md
DESCRIPTION
NEWS.md
README.md
R/chf_lt.R
research/table-functions.md
research/table-engine/check_outputs.R
research/table-engine/probe_caption_low.R
research/table-engine/probe_typst_columns.R
research/table-engine/run_engines.R
research/table-engine/checks.csv
research/table-engine/checks_quarto.csv
research/table-engine/results_caption_low.csv
tests/testthat/helper-render.R
