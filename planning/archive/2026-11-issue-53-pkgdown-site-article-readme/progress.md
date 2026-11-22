# Progress — Backlog move 1: the pkgdown site, a Get started article and the README (#53)

## Session 2026-11-21

- Plan-mode exploration — phases approved by user
- Created branch `53-backlog-move-1-the-pkgdown-site-a-get-st` off origin/scaffold
- Scaffolded PWF baseline from issue #53 with approved phases
- Next: start Phase 1

### Phase 1: the site (#43)

- `_pkgdown.yml` (url, reference index in four groups), `DESCRIPTION` `URL`, `.github/workflows/pkgdown.yaml` (push to main, scaffold and this branch until Phase 5), `CLAUDE.md` and `dev/dev.R` step 3.
- `pkgdown::check_pkgdown()`: no problems. `build_site()` in a scratch copy without `CLAUDE.md`: root pages 404, authors, index, LICENSE, LICENSE-text (all in flows' default `allowed-pages`); no `CLAUDE*` file; 0 matches for "claude" in `search.json`.

### Phase 2: the paged figure (#44)

- `data-raw/vignette_paged.R` committed (fd3dbeb), then run from that clean tree: 120 rows on PDF pages 3-16 of 16, every id in the PDF text, `rows_split()` 0. It wrote `vignettes/figures/paged-1.png` and `paged-2.png` (935 px wide at 110 dpi, about 185 KB each), `man/figures/README-paged.png` and `paged-provenance.dcf`.
- Two runs gave byte-identical PNGs. Read at the published width: the numbered caption, the header repeated on page 2, rows whole, no scroll box.

### Phase 3: the Get started article (#44)

- `vignettes/chef.Rmd` (`bookdown::html_vignette2`). Headings are the reader's questions; the limits are stated as `?chf_kable` defines them now. `stopifnot()` checks the 120 rows, the 13 columns, the provenance's row count and the 14 table pages.
- Dropped `\@ref(tab:)` cross-references from the prose: under pkgdown they print as literal text (`r-packages.md`). Gave each paged page its own figure chunk, because one chunk with two images numbered both under one caption.
- `rmarkdown::render()` after `load_all()`: Tables 1 and 2 and Figures 1 and 2 are numbered, and the provenance sentence names fd3dbeb. The R CMD check build waits for the validation run.
- `VignetteBuilder: knitr`; `.gitignore` gains `inst/doc`, `/doc/`, `/Meta/`.

### Plan review folded in (`review-53.md`)

- `pkgdown: as_is: true`: without it, pkgdown's html_document numbered no caption on the site (measured: 0 "Table N:").
- The site URL is the www domain; github.io answers with a 301.
- Article fixes: three frozen columns, one if/else chunk under one label, `stopifnot()` for 2 figures and font sizes 9 and 11, rows kept whole "across pages", the OGL claim dropped (#58: owner keeps PSCIS, no NOTICE).
- The figure script uses `ids_missing()`. `.Rbuildignore` gains `^doc$`, `^Meta$`, `^README\.Rmd$`.
- Filed #60: under Bootstrap 5 the kable caption prints below the table, out of sight in the scroll box. The article sets `caption-side: top` until chef does.
- Rebuilt the site in scratch: Tables 1-2 and Figures 1-2 numbered, and the caption above the table.

### Phase 4: the README (#44)

- `README.Rmd` knit by `devtools::build_readme()`, in readme.md's order. Name, hex sticker, lifecycle badge (no check badge: main has no runs), tagline. Then an opening; the paged figure with alt text and a caption; installation, with the pin line, NEWS and what the paged PDF needs; a 3-row `chf_kable(scroll = FALSE)` example with its real output; the `chf_output()` switch; Learn more; data; license.
- No Ecosystem block: chef is not a `readme: true` member of the shared ecosystem registry. No Citation section: no `CITATION.cff` yet. The GitHub About text already equals the tagline. The repo homepage is set in Phase 5, once the site answers.

### Validation and code-check

- `devtools::check()` at 4249a9c: 0 errors, 0 warnings, 0 notes. It builds the vignette and runs the tests. lintr: 0 lints in the three new files. `check_pkgdown()`: no problems.
- `/code-check branch`, 4 rounds: r1 2 (the figure script's git guard failed toward pass; the workflow comment), r2 1 (the README installed from `main`), r3 2 (the homepage box ticked but not done; untracked files `load_all()` reads, inside r1's fix), r4 an enumeration of 43 claims about the state of the repo, tools and pages, of which 2 failed (an `.Rprofile` or untracked `data/` getting past the guard; "three frozen columns" unchecked). All fixed, and each guard probed in a worktree.

### Phase 5: deploy and verify

- Pushed e95665d. pkgdown run 44941006106 succeeded, and the `gh-pages` deploy commit reads "Deploying to gh-pages from @ NewGraphEnvironment/chef@e95665d…".
- Turned on Pages from `gh-pages` `/` (public: true). The site serves at https://www.newgraphenvironment.com/chef/.
- Served, followed with `curl -L`: home, the article, the news page and `reference/chf_kable.html` answer 200; `CLAUDE.html` and `CLAUDE.md` answer 404; `search.json` has 0 matches for "claude". The article shows Tables 1-2 and Figures 1-2 numbered, and `articles/figures/paged-1.png` answers 200.
- Repo homepage set to the site URL.
- This branch removed from the push trigger. The merge push to `scaffold` redeploys from `scaffold` (owed).
