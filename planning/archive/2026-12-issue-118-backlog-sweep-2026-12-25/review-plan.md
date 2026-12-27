# Plan review: backlog sweep 2026-12-25 (#118)

Blockers raised: 1
Owner forks: 0

A `Plan` reviewer read the plan, the findings, the current backlog file, the previous sweep's archive, #115 and #116, the code each batch names, pkgdown 2.2.0's stylesheet and lt's development version on GitHub (2026-12-25). Each finding was probed before folding or declining.

## Blocker

1. **The claim that `chf-frozen` comes only with `cols_freeze_left` above 0 is false.** Probed: `R/chf_lt.R` 171-173 calls `chf_lt_freeze(x, cols_freeze_left)` for every table ("Every table is chef's script's, frozen columns or none"); `inst/chf_lt/chf_lt.js` 96 reads "k may be 0"; `tests/testthat/test-chf_lt.R` 54-55 sets `data-chf-freeze` to `0L` with nothing frozen. Confirmed and folded: the report, the umbrella's Touches, `findings.md`'s measurement, the draft `**Verified:**` line and section 20 now say chef's script adds the class to every `chf_lt()` table in a knit, so the issue's selector misses only a page without chef's script; "with and without frozen columns" stays, explained by the frozen columns sticking to whichever box scrolls.

No backticked path is missing: every one exists.

## Gap

1. **`man/chf_lt.Rd` missing from both batches' Touches.** Probed: move 15's merge edited `man/chf_lt.Rd` (a code-check round commit) though batch 19 did not list it; batch 21's option (a) changes the roxygen. Confirmed and folded into both batches.
2. **`tests/testthat/helper-render.R` missing from batch 20.** Probed: `render_bs5_page()` renders plain Bootstrap 5 through bslib, with no `main table` rule. Confirmed and folded: batch 20 lists the helper and says the helper or the test adds pkgdown's rule.

## Ordering

None.

## Assumption

1. **"lt's GitHub head (1.1)".** Probed: lt's head `DESCRIPTION` reads `Version: 1.0.3`; only its NEWS heading says 1.1. Folded: "lt's development version (1.0.3, its NEWS headed 1.1)".
2. **"its NEWS names exports only".** Its 1.1 section also has a footnote-markers item. Folded: "names the exports, not the filters".
3. **"tested with lt's download tests".** Folded: the plan now quotes the pull request's own words, or says it changes lt's export script.
4. **A closed lt issue reported the tags in exports.** Folded: the plan says the export half was reported and fixed upstream, without its number, so the owner can weigh a filter report.
5. **"a knowledge-base article that met both, now closed".** It is the issue that closed. Folded.

## Scope

None. The reviewer found the grouping (one move, two batches), the model (`opus`), the `headless` cells, the Sweep line (`4/5 placed`) and the public text sound, and no closure warranted.

## Acceptance

1. **Batch 21's gate was not answerable by the owner.** Folded: it now says what readers see under (a) until lt changes, that (b) also leaves the CSV to lt's next release, that (b)'s script reaches into lt's filters and an lt update can break it, and that either can be changed later. Kept as the move plan's gate, not an open decision of this sweep: it decides how move 16 is built, not where #115 sits.
2. **Batch 20's article check could not be run before the merge.** Folded: a local `pkgdown::build_article()` or the PR's pkgdown build.
3. **Batch 20's "with and without frozen columns"** stays, explained by the sticking box rather than the false class claim (Blocker 1).

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
R/chf_lt.R
man/chf_lt.Rd
inst/chf_lt/chf_lt.css
inst/chf_lt/chf_lt.js
tests/testthat/test-chf_lt.R
tests/testthat/helper-render.R
research/table-functions.md
NEWS.md
DESCRIPTION
vignettes/chef.Rmd
```
