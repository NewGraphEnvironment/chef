# Task: Backlog move 1: the pkgdown site, a Get started article and the README (#53)

**If we do it:** chef's reference pages and a Get started article are on a site that can be read from a phone as each PR merges into `scaffold`, and the README shows one table served to the paged PDF and the web. **If we never do:** chef is learned one help page at a time from a local build, and `pkgdown::check_pkgdown()` keeps failing on a missing URL after every export.

Branch `53-backlog-move-1-the-pkgdown-site-a-get-st` from `origin/scaffold` (da1cda5); one PR into `scaffold`.

## Context

chef has five exported functions and no published docs. `pkgdown::check_pkgdown()` stops on `url is missing`, the README is one line, and nothing shows the reason chef exists: one table definition, served to every output. This move builds and deploys the site from `scaffold`, and writes a Get started article and a README that show one PSCIS table in the paged PDF and on the web.

What the exploration found:
- `_pkgdown.yml` holds only `url: ~` and bootstrap 5. `DESCRIPTION` has one `URL`, no `VignetteBuilder`, and already lists `bookdown`, `rmarkdown`, `pdftools`, `pagedown` and `shiny` in Suggests. There is no `vignettes/` and no `README.Rmd`.
- The shared `templates/pkgdown.yaml` calls `flows/r-pkgdown.yaml@v1`. That workflow already runs `rm -f CLAUDE.md`, deploys with `clean: true`, refuses root pages outside `allowed-pages`, and deploys on any event except a pull request.
- The repo is private and has no Pages site and no `gh-pages` branch. Another private repo of ours serves Pages from `gh-pages`, so the plan allows it.
- PR #52 has merged, so `scaffold` carries #46's type scale and the paged PNGs can be built now. The issue's second gate item is settled.
- `tests/testthat/helper-render.R` already holds the paged render recipe: `render_chf_kable()` (a letter page, 30 mm margins, `chrome_print()` with chef's temp-dir handling), `output_text()` and `rows_split()`. The figure script sources it instead of copying it.
- #44's limit "the fit assumes … a 1.3 line height" is now stated differently in `?chf_kable`: since #46 the 1.3 line height and the 9 pt caption are chef's own. #51 (Bootstrap padding) is a further limit. The article states the limits as the code now defines them.
- `check_pkg_stale.sh` flags no package that chef uses.

## Decided at the gate (owner approved the plan, 2026-11-21)

1. **The site is public and unlisted from its first deploy, while the repo is private** (#43's confirm item). `CLAUDE.md` is kept out by flows' `rm -f CLAUDE.md` and `clean: true`, and the result is checked on the served site.
2. **The article is reviewed on the real site before the merge.** The workflow's push trigger names this branch for the life of the PR, so the branch deploys and Pages can be turned on before the merge. The last commit removes the branch from the trigger, and the merge push to `scaffold` redeploys from `scaffold`. (`workflow_dispatch` cannot do this: it runs only from the default branch, `main`.)
3. **One PR, not split.** The two issues touch the same `_pkgdown.yml` and `DESCRIPTION` and one deploy chain, about 12 files in all.
4. PR #52 has merged, so the PNGs are built once, now.

## Phase 1: The site (#43)

- [x] `_pkgdown.yml`: `url: https://www.newgraphenvironment.com/chef/` (github.io redirects there, review A2), and a reference index in groups: the print table (`chf_kable`), the interactive table (`chf_dt`), captions (`chf_caption`), output and type size (`chf_output`, `chf_font`)
- [x] `DESCRIPTION` `URL`: the repository and the site
- [x] `.github/workflows/pkgdown.yaml` from the shared template. Triggers: push to `main`, `scaffold` and (until Phase 5's last commit) this branch; `pull_request`; `workflow_dispatch`. The header says why `scaffold` is a trigger until the first release.
- [x] `CLAUDE.md`'s pkgdown paragraph and `dev/dev.R` step 3: the site deploys while chef is in development
- [x] Verify: `pkgdown::check_pkgdown()` passes. `pkgdown::build_site()` runs in a temp copy of the repo with `CLAUDE.md` removed, which also keeps favicons out of the source tree. The built `docs/` holds no `CLAUDE*` and no `CLAUDE` text in `search.json`.

## Phase 2: The paged figure (#44)

- [x] `data-raw/vignette_paged.R`: `pkgload::load_all()` on the source tree, then source `tests/testthat/helper-render.R` and print the PSCIS table through `render_chf_kable(fmt = "paged")`. Before writing anything it stops if any row id is missing from the PDF text (`output_text()`), or if `rows_split()` is not 0. It then writes the first pages as PNGs with `pdftools::pdf_convert()` to `vignettes/figures/`, page 1 again as `man/figures/README-paged.png`, and a provenance file (commit sha, UTC date, chef version) that the article prints. It refuses a dirty tree, so the sha names what was built.
- [x] Verify: run it, read each PNG at its published width (about 700 px), and keep the files small

## Phase 3: The Get started article (#44)

- [x] `vignettes/chef.Rmd`, `bookdown::html_vignette2`, on `inst/testdata/pscis_assessments.csv`, with headings as the reader's questions. In order: what chef does and why; `chf_kable()` run live (the web book); the same chunk in the paged PDF (Phase 2's PNGs and provenance); `chf_dt()` with `chf_caption()` run live; switching by output with `chf_output()` and `chf_font()`, and a Shiny snippet (`eval = FALSE`); limits last, one sentence each, as `?chf_kable` defines them now (List of Tables #12; a table too wide warns and breaks words; a row too tall starts a page and splits; the estimate assumes Helvetica, chef's 1.3 line height and 9 pt caption, and a letter page with 30 mm margins, reset by `chef.width_paged` / `chef.height_paged`; Bootstrap padding #51; `cache = TRUE` brings no stylesheet or script)
- [x] A `stopifnot()` for every number the prose quotes (120 crossings, 13 columns, and so on) in the chunk that computes it; kableExtra, DT, pagedown and bookdown linked at first mention
- [x] `DESCRIPTION`: `VignetteBuilder: knitr` (bookdown and rmarkdown are already in Suggests); `.gitignore` covers `inst/doc`, `doc`, `Meta`
- [x] Verify: `devtools::build_vignettes()` / `R CMD check` builds it; the rendered HTML shows numbered captions and both tables

## Phase 4: The README (#44)

- [x] `README.Rmd` → `README.md` (`devtools::build_readme()`, `always_allow_html: true`), in `readme.md`'s order: name, hex sticker (`man/figures/logo.png`), lifecycle badge (experimental), tagline; an opening on what chef is and why; the paged figure from Phase 2; installation (`pak::pak("NewGraphEnvironment/chef@scaffold")` until the first release, code-check round 2), saying functions change as chef is built; a short `chf_kable()` example with its real output; Learn more, linking the article; License
- [x] The tagline, the `DESCRIPTION` Title/Description and the GitHub About text say the same thing (the homepage moves to Phase 5, once the site answers)
- [x] `.Rbuildignore`: `^README\.Rmd$`

## Phase 5: Deploy and verify, then the PR

- [x] Push the branch. The branch's push run deploys to `gh-pages`; turn on Pages from `gh-pages` `/` (`gh api -X POST repos/NewGraphEnvironment/chef/pages -f "source[branch]=gh-pages" -f "source[path]=/"`)
- [x] `/code-check branch` runs before this push (review O1)
- [x] Verify on the served site (https://www.newgraphenvironment.com/chef/, followed with `curl -L`): the deploy commit names the pushed SHA; the article shows Tables 1-2 and Figures 1-2 numbered; the site URL and the article answer 200; there is no `CLAUDE.html`, no `CLAUDE.md` and no `search.json` entry from it
- [x] Set the repo homepage to the site URL (`gh repo edit --homepage https://www.newgraphenvironment.com/chef/`) once it answers 200
- [x] The article link goes in the report for the owner's phone review before the merge
- [x] Last commit: remove this branch from the push trigger

## Decided during the run

- 2026-11-21, owner: keep the PSCIS table in the article, README and figures, with no NOTICE (#58).
- Review folded in: `planning/active/review-53.md`.

## Owed at the end (reported, done after merge)

- [ ] The merge push to `scaffold` deploys: the `gh-pages` deploy commit names the merge SHA, the site answers 200, and no `CLAUDE` page is served
- [ ] Close #43, #44 and #53 by hand (closing keywords do nothing on `scaffold`)

## Validation

- [x] Tests pass (`devtools::test()`)
- [x] `devtools::check()`: no errors or warnings; any note is explained
- [x] `lintr::lint_package()` adds no lints
- [x] `pkgdown::check_pkgdown()` passes
- [x] `/code-check branch` clean: 4 rounds, ended by enumeration (43 claims, 2 fixed); `review-verdict.md`
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

