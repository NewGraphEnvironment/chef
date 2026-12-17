# Plan review for #86 (Plan agent, 2026-12-15, read-only; claims probed before folding)

Blockers raised: 0
Owner forks: 0

Findings, with verdicts (the review read the issues, code and research; it built nothing):

- **Gap, Phase 1 tests (confirmed by reading `tests/testthat/test-chf_caption.R`):** lines 1-21 pin the old default; line 38 (`tip_text` replaces the default) and line 84 (`tip_text = NA` errors) both rely on `tip_flag = TRUE` by default, and validation runs only under `if (tip_flag)`. Folded: the three tests are named and rewritten in Phase 1.
- **Gap, the new `tip_text` lost the old string's leading space and bold (confirmed, `R/chf_caption.R:96` joins with `paste0`).** Folded: the exact string is in "Decided at the gate", and a test asserts the joined caption.
- **Assumption, the tip is true only for default freezing (confirmed, `R/chf_lt.R:44`).** Folded: said in the roxygen and the gate decision; the wording is the owner's to adjust, blocking nothing.
- **Scope, both options of #81 at once; `chf_lt()` already passes `tip_flag = FALSE` (`R/chf_lt.R:151`); "reaches reports" is a forecast because #17's forwarder does not exist.** Folded: stated, and Phase 4 edits #81's and #17's bodies in this PR rather than after merge.
- **Gap, Phase 3's word lever (confirmed in `research_check.sh`: lines starting `|` are skipped, so the results table counts for nothing).** Folded: prose candidates only, a per-section awk recipe, a target of about 2,900, and no `#N` in a heading.
- **Acceptance, the as_is probe could not fail where it matters (confirmed: its only control failed criterion 1).** Folded: a script-less control that must fail criteria 2-4, an expected caption count of two (the third `sites` chunk sits inside a markdown fence), selectors named from `probe_lt_web.R` and `probe_lt_gaps.R`, "match the control, not three columns" (11 sticky cells is one column), the probe script and CSV as new checkboxes, and the vignette edited in the real tree and reverted if the verdict is "drop".
- **Scope, the navbar/table-of-contents rule goes past the backlog gate.** Kept as a safeguard, marked as one: the exploratory build kept both.
- **Hygiene.** No private repo name or foreign issue number in the plan files; the helper-tree path in the member re-check is the skill's own and `$T` is now explained. `$T` appears once.
- **Ordering and citations:** Phase 2 after Phase 1's code, Phase 3 last, both right. "The web engine after DT" is cited by name only from `research/table-functions.md:3`; the grep now also looks for `table-engine#`.

## Files the plan names

R/chf_caption.R
R/chf_lt.R
man/chf_caption.Rd
tests/testthat/test-chf_caption.R
vignettes/chef.Rmd
_pkgdown.yml
CLAUDE.md
NEWS.md
README.md
research/table-engine.md
research/table-functions.md
research/README.md
research/table-engine/probe_pkgdown_as_is.R
research/table-engine/results_pkgdown_as_is.csv
research/table-engine/probe_lt_web.R
research/table-engine/probe_lt_gaps.R
planning/backlog.md
