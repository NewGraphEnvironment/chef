# Plan review of #113, 2026-12-23

Blockers raised: 0
Owner forks: 1

The one owner fork is the rewrite-or-wait choice under `## Open decisions` in `task_plan.md`. The
planning session wrote it before the review, which agreed it is the owner's and found no other.

## Findings and verdicts

1. Gap: a replace with nothing to match returns no string, so every table after the first could
   vanish. **Folded** (probed: stringi errors on an empty replacement): the helper returns its input,
   and a two-table test is added.
2. Gap: an alternation regex overflows ICU's stack on a long URL. **Folded, with another pattern**:
   the suggested possessive form overflowed too (probed at 1e6 characters). The plan's unrolled form
   passed at 2e6 characters and 1e4 escaped quotes a URL.
3. Gap: restoring the saved knitr options does not start fresh. **Folded** (probed: 0 URLs after a
   leak, 5 after `restore()` with no argument).
4. Assumption: a declaration rule from `lt_css()` is not in a stylesheet. **Folded** (probed: it
   travels JSON-escaped). That pandoc breaks other URL spellings was not probed here.
5. Acceptance: the crafted-string cases passed vacuously in a URL with no raw `<`. **Folded.**
6. Gap: the browser test left the builder guessing. **Folded** (`render_page()` takes no
   `self_contained`, and `b$js()` does not await: both read in the helper).
7. Acceptance: the installed chef has the branch's version number, so a fresh render shows the old
   code. **Folded.**
8. Gap: a cached chunk replays the old output. **Folded** into the research note and NEWS; not
   probed.
9. Assumption: `cat(format(x))` bypasses the rewrite. **Folded** into the research note (probed:
   five unencoded URLs).
10. Gap: Phase 1 said nothing for answer (b). **Folded.**

## Files the plan names

R/chf_lt.R
man/chf_lt.Rd
tests/testthat/test-chf_lt.R
tests/testthat/helper-render.R
research/table-functions.md
NEWS.md
vignettes/chef.Rmd
planning/backlog.md
