# Code-check round 5 (#53): the fix after the PR opened

Diff reviewed: `git diff 25fbd79..HEAD -- . ':(exclude)planning'` (HEAD 9000b4f): `vignettes/chef.Rmd`
drops `pkgdown: as_is: true` and widens the interim caption rule to `table.dataTable > caption`;
`.github/workflows/pkgdown.yaml` puts the feature branch back in the push trigger (accepted, not flagged).
The archive README added in 9f45a75 was read against the code as the prompt asks.

## Checklist read

- `code-check.md`: read the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and
  "Documentation Staleness". 23 other headings not read.
- `code-check-r.md`: read "Moving prose into a code chunk hides it from tools that scan the document",
  "A duplicate knitr chunk label fails the build, and reading the diff will not find it", and
  "`kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`".
  127 not read (no other heading names a tool or shape this diff uses).
- `code-check-shell.md`: 0 read, 73 not read (the diff has no shell).
- `code-check-spatial.md`: 0 read, 96 not read (nothing spatial).

## Probes (in a detached worktree of 9000b4f, since removed; and against the served site)

1. **The CSS selector matches DT's markup at the moment it matters.** DataTables 1.13.6 (DT 0.34.0)
   reads each caption's computed `caption-side` once, at init (`this._captionSide = $(this).css("caption-side")`),
   and with `scrollX` moves a `top` caption into the scroll-head clone, a `bottom` one into a scroll-foot
   it creates. `l.addClass(p.sTable)` (the `dataTable` class) sits at byte 6121 of the minified file, before
   the caption read at 8014, so the rule already matches when the side is read. No DT stylesheet sets
   `caption-side`, so only Bootstrap 5's `caption { caption-side: bottom }` competes, at lower specificity.
2. **On the served article** (deploy commit names 9000b4f; headless Chrome at 375 px wide): the page links
   `htmlwidgets.js`, `datatables.js` and `jquery.dataTables.min.js`; one `.dataTables_wrapper` draws; DT's
   caption computes `caption-side: top`, sits in `.dataTables_scrollHead` at y=3501, above the first header
   cell at y=3534, on one line from x=12 to 309 inside the 336 px visible head. The kable caption also
   computes `top`.
3. **On the site the DT caption is DT's own**, as the widened rule assumes: pkgdown's own format sets no
   `bookdown.internal.label`, so `chf_dt()` passes `caption = tags$caption(...)` into the widget JSON
   (seen in the served HTML), and no `(#tab:` prefix is written.
4. **The vignette still builds through `bookdown::html_vignette2`**: `rmarkdown::render("vignettes/chef.Rmd")`
   after `load_all()` finished and printed Table 1, Table 2, Figure 1 and Figure 2, with no unresolved
   `(#tab`. The `\@ref(tab:crossings)` code span stays literal. So the archive README's "the installed
   vignette ... still numbers its captions" holds. Under that format `chf_dt()` writes `chf_caption()`'s
   separate table, which has no `dataTable` class, so the widened rule does not touch it.
5. **Nothing still claims the site numbers captions or depends on `as_is`**: a `git grep` for `as_is`,
   "numbered" and caption/number pairs over the tree outside `R/`, `man/` and `tests/` finds only claims
   about the paged PDF, a bookdown web book, or `research/` measurements. The vignette's "In a bookdown web
   book the caption is numbered" and "in a bookdown knit, it writes a caption bookdown numbers" are about
   bookdown, not the site, and stay true. The archive README states the as_is trade correctly.

## Clean

No issues found.

Notes outside the diff, not findings:
- Issue #44's body still says the article is "built with `bookdown::html_vignette2` so its captions are
  numbered" and lists "the interactive table and its numbered caption". True of the installed vignette, not
  of the site after this fix; worth reconciling at `/gh-pr-merge` 3b.
- Taking the branch back out of the push trigger before merge is recorded in no planning file I found
  (the archive README's "Owed" does not list it). A trigger naming a deleted branch never fires, so leaving
  it in would do no harm beyond stale text in the workflow.
