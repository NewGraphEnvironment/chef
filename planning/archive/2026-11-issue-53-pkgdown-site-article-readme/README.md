## Outcome

Backlog move 1 (#53) built and deployed chef's pkgdown site and wrote its Get started article and README (#43, #44). The site deploys from pushes to `scaffold` and `main` through flows' `r-pkgdown.yaml@v1`. Pages serves `gh-pages`, publicly and unlisted while the repo is private, at https://www.newgraphenvironment.com/chef/; github.io answers with a 301 to the organisation's domain. `vignettes/chef.Rmd` shows the bundled PSCIS crossings through `chf_kable()` live, in the paged PDF as committed PNGs, and through `chf_dt()` live, with the output switch, Shiny, and limits as `?chf_kable` defines them.

The PNGs come from `data-raw/vignette_paged.R`. It sources the print tests' render helper, refuses to write unless every row id prints and no row splits, and refuses a tree or session whose state no commit records.

What was learned:
- pkgdown renders a vignette through its own html_document and drops bookdown's numbering unless the vignette sets `pkgdown: as_is: true`. But `as_is` also drops every htmlwidget's scripts (its article template emits `header-includes` only when not `as_is`; upstream closed this as won't-fix, `r-lib/pkgdown` 2035), so the site's `chf_dt()` table drew nothing, seen on the owner's phone after the first deploy. The owner chose a live DT with unnumbered captions on the site, so `as_is` came out. The installed vignette, built by R CMD check through `html_vignette2`, still numbers its captions.
- Under Bootstrap 5 a kable's caption prints below its table, out of sight in the scroll box (#60; the article sets `caption-side: top` until chef does, for DT's caption too). `chf_caption()`'s empty one-cell table squeezes its caption to one word a line on such pages (#62).
- The catalogue lists PSCIS as "Access Only" (#58; the owner keeps the table, with no NOTICE).

## Measurement

- `devtools::check()`: 0 errors, 0 warnings, 0 notes. lintr: 0 lints in the new files.
- The paged figure: 120 rows on PDF pages 3-16 of 16, no id missing, `rows_split()` 0. The PNGs were byte-identical across two runs.
- On the site with pkgdown's own format: 0 numbered captions. With `as_is`: Tables 1-2 and Figures 1-2, but the page linked no htmlwidget or DataTables script, so DT drew nothing. Without `as_is` again: 2 widget scripts linked and DT draws.
- Served site after the branch deploy (e95665d, run 44941006106): home, article, news and reference pages answer 200; `CLAUDE.html` and `CLAUDE.md` answer 404; `search.json` has 0 matches for "claude".
- Code-check: 4 rounds, ended by an enumeration of 43 claims about the state of the repo, tools and pages (`review-verdict.md`).

## Owed

- The merge push to `scaffold` deploys: the `gh-pages` deploy commit names the merge SHA, the site answers 200, and no `CLAUDE` page is served
- Close #43, #44 and #53 by hand (closing keywords do nothing on `scaffold`)

Closed by: the PR from `53-backlog-move-1-the-pkgdown-site-a-get-st` into `scaffold`

## After the PR opened

The owner's phone review of the deployed article found the DT table missing and its fallback caption one word wide. Cause: `pkgdown: as_is: true` (above). Fixed in 9000b4f by dropping `as_is` (the owner's choice: a live DT, unnumbered captions on the site) and putting DT's caption on top. The branch went back into the deploy trigger for that one redeploy and came out again in the next commit. Review round 5 on the fix (`review-round5.md`) was clean; it loaded the served page at 375 px and found the table drawn with its caption on top. Filed an issue in our conventions: the R package convention never recorded an earlier decision that pkgdown sites carry no caption numbers.
