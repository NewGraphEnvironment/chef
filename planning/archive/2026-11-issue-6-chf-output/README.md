## Outcome

Added `chf_output()`, chef's first function: `"paged"` when pagedown's `is.paged.js` knit
option is set, `"shiny"` when shiny is loaded and running, `"web"` otherwise. During a
knit with a pagedown older than 0.21 loaded it stops rather than answer, because such a
pagedown sets no option and a paged render would otherwise read as the web book. The plan
first keyed on pagedown's Lua filters in knitr's pandoc arguments; the plan review found
that pagedown 0.21 documents `is.paged.js` for exactly this, and that `html_resume` adds no
Lua filters, so detection moved to the option (issue body and
[`research/table-engine.md`](../../../research/table-engine.md) revised). Code-check round 1
found the silent "web" under old pagedown; round 3 found that the tests for that fix mocked
the very reader the stop depends on, and missed the no-pagedown arm. The branch was cut
from `scaffold`, the repo's integration branch, since `main` holds only the initial commit.

## Measurement

- 14 tests (15 expectations), 0 skipped, including three `bookdown::render_book` renders
  (pagedown 0.24, bookdown 0.47, knitr 1.52, rmarkdown 2.32).
- Mutation table over all 10 conditions in `R/chf_output.R`: each turns at least one test
  red (`review-enumeration.md`, `mutate_all.R`). A first run read M1 and M2 as uncaught; the
  harness had mutated the roxygen text, not the code.
- Round 2's reviewer installed pagedown 0.20 into a scratch library: `html_paged` stops in
  both `new_session` modes, `gitbook` reads web.
- `R CMD check --as-cran`: 0 errors, 0 warnings; NOTEs only for the clock and the
  pre-existing `(development version)` NEWS heading.

Closed by: PR into `scaffold` for #6
