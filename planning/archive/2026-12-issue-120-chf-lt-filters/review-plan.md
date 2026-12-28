# Plan review for #120

Blockers raised: 0
Owner forks: 1

One Plan reviewer read the draft against the issue, its members, the code and lt's source, 2026-12-27. It ran no browser; the claims marked "probed" were run in Chrome before folding.

1. Gap: set the height while any box is open, even one that fits. Folded; probed, a box stays whole when every choice is unticked from inside it.
2. Gap: giving the height back on `pointerdown` swallows a click below the table. Folded; probed and confirmed, the link moved 235 px and the click missed.
3. Gap: clearing `min-height` before measuring can move the page's scroll position; keep the scrollbar's height in the sum. Folded.
4. Gap: act in the `MutationObserver` on opening, and in `requestAnimationFrame` on a box's resize. Folded; the resize half raised no error when probed, kept as the spec allows one.
5. Gap: one property for the sideways shift. Folded.
6. Acceptance: the frozen cases can pass with nothing frozen, or with 10 px of scroll at 700 px. Folded as premise checks in each case.
7. Acceptance: the rule raising the frozen header cell was unmeasured and absent from the proof list. Folded; probed, 21 to 25 of 25 points.
8. Assumption: `:has()` is safe, as lt's stylesheets use it. Folded; the fallback is dropped.
9. Gap: the open decision left out that the recipe removes the typed filter, and suits only a column with few values. Folded into the open decision, for the owner. The reviewer's "no practical help" for many values is softened to what happens: a long checklist, or a typed filter that matches tags.
10. Gap: the recipe needs `"auto"` beside the named column. Folded, with a test that another column keeps its filter.
11. Acceptance: Phase 2's test contradicted itself. Folded: the reading of lt goes to research, the permanent test covers the recipe.
12. Ordering: the lt floor follow-up had no home once the PR closes #115. Folded: an issue of its own, filed in Phase 2; the owed section is dropped.
13. Scope: lt's column menu was included but untested. Kept, with a test. NEWS says the page moves down while a box is open. Folded.
14. Gap: limits to document (a page without chef's script, a table nested in a row's detail). Folded, each checked before it is written.

## Files the plan names

inst/chf_lt/chf_lt.css
inst/chf_lt/chf_lt.js
R/chf_lt.R
man/chf_lt.Rd
tests/testthat/test-chf_lt.R
tests/testthat/helper-render.R
research/table-functions.md
vignettes/chef.Rmd
DESCRIPTION
NEWS.md
CLAUDE.md
planning/backlog.md
