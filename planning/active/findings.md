# Findings — Backlog move 1: the pkgdown site, a Get started article and the README (#53)

## Issue context

**If we do it:** chef's reference pages and a Get started article are on a site that can be read from a phone as each PR merges into `scaffold`, and the README shows one table served to the paged PDF and the web. **If we never do:** chef is learned one help page at a time from a local build, and `pkgdown::check_pkgdown()` keeps failing on a missing URL after every export.

Backlog move 1 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR into `scaffold`.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 1, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` folds it into another move.

## Batch 1: Published docs (#43, #44)

**Why together:** #44's article is reviewed where it is published, on the site #43 builds, and both edit `_pkgdown.yml` (the reference index and the articles menu) and `DESCRIPTION` (`URL`, `VignetteBuilder`, Suggests). One build-and-deploy chain is checked once.

**Touches:** `_pkgdown.yml`, `DESCRIPTION`, `.github/workflows/`, `vignettes/`, `README.Rmd`, `README.md`, `data-raw/`, `man/figures/`, `dev/dev.R`, `CLAUDE.md`

**Decide at the gate:**
- The site serves at a public, unlisted URL from its first deploy while the repo is still private (#43). chef's text is already written as if public; the deploy must keep `CLAUDE.md` out (`rm -f CLAUDE.md` before the build, `clean: true`).
- #44's paged-PDF PNGs show the type scale of #46: build them once PR #52 has merged into `scaffold`, or rebuild them then.

| issue | title |
|---|---|
| #43 | pkgdown site: build and deploy from scaffold while chef is in development |
| #44 | A vignette and README: one table served to the paged PDF, the web book and Shiny |

## #43: pkgdown site: build and deploy from scaffold while chef is in development

**If we do this:** chef's reference pages and articles are on a site that can be followed from a phone as each PR merges into `scaffold`, and `pkgdown::check_pkgdown()` passes after every new export. **If we never do:** the docs are read only from a local build, and the check run after each new export fails on a missing URL.

## What

- `_pkgdown.yml`: `url: https://newgraphenvironment.github.io/chef/`, and a reference index that groups the five functions (the print table, the interactive table, captions, output and type size).
- `DESCRIPTION`: `URL` names the repository and the site. Today `check_pkgdown()` stops with `url is missing`, and then on the missing site URL in `DESCRIPTION`.
- `.github/workflows/pkgdown.yaml`: a caller of `NewGraphEnvironment/flows/.github/workflows/r-pkgdown.yaml@v1`, triggered on pushes to `main` and to `scaffold` until the first release. `scaffold` is where work merges, and `main` holds only the initial commit until then. flows deploys on any event except a pull request, so the push trigger alone decides where it deploys from.
- GitHub Pages serves the `gh-pages` branch.
- `CLAUDE.md`'s pkgdown paragraph and `dev/dev.R` step 3 say the site deploys while chef is in development, instead of waiting for the repository to go public.

## To confirm at the plan gate

- The site serves at a public, unlisted URL from the first deploy, while the repository is still private. chef's text is already written as if public.

## Done when

- [ ] `pkgdown::check_pkgdown()` passes locally.
- [ ] A push to `scaffold` deploys: the `gh-pages` deploy commit names that SHA, and the site URL answers 200.
- [ ] The served site has no `CLAUDE` page, no copy of `CLAUDE.md`, and no `search.json` entry from it.


## #44: A vignette and README: one table served to the paged PDF, the web book and Shiny

**If we do this:** someone new to chef sees, on one page, one table definition printed in the paged PDF and shown interactively on the web, and can copy the chunks into a report. **If we never do:** chef is learned one help page at a time, and the reason it exists (one definition, every output) is never shown. The README stays one line.

## The vignette

A Get started article, `vignettes/chef.Rmd`, built with `bookdown::html_vignette2` so its captions are numbered, on the bundled PSCIS crossings (`inst/testdata/pscis_assessments.csv`):

1. What chef does and why, in two or three sentences.
2. `chf_kable()` on the crossings, run live: the table as the web book shows it.
3. The same chunk in the paged PDF, shown as committed PNGs of the rendered pages: the caption number, rows kept whole, no scroll box.
4. `chf_dt()` with `chf_caption()`, run live: the interactive table and its numbered caption.
5. How a report switches by output with `chf_output()` and `chf_font()`, and a Shiny snippet that doesn't run (`eval = FALSE`).
6. Limits, last, one sentence each on what chef does, linking `?chf_kable`:
   - the List of Tables lists no chef table (#12);
   - a table too wide for the text block warns and breaks its words;
   - a row too tall for a page starts a new page and splits there;
   - the fit assumes Helvetica, a 1.3 line height and a letter page, and `chef.width_paged` and `chef.height_paged` reset the page;
   - a `cache = TRUE` chunk read back from the cache brings no stylesheet or script.

## How the PDF figure is made

`data-raw/vignette_paged.R` renders a small book through `pagedown::chrome_print()`, converts its pages to PNG with `pdftools`, and checks that the PDF text holds every row's id before writing anything. The PNGs carry the commit and date they were built at, and the vignette prints them.

## The README

Opening (what chef is, and why), the hex sticker (`man/figures/logo.png`), the figure from the same script, installation, a short example with its output, and a link to the article.

## Done when

- [ ] `vignettes/chef.Rmd` builds under `R CMD check`: `VignetteBuilder: knitr`, with `bookdown` and `rmarkdown` in Suggests.
- [ ] Every number the prose quotes is checked by a `stopifnot()` in the chunk that computes it.
- [ ] The paged PNGs come from the committed script, which fails if a row is missing from the PDF.
- [ ] The README follows the order above, and its figure is made by the committed script.
- [ ] The rendered article has been reviewed on a phone before merge, on the site from #43.

## Order

After #43, so the article is reviewed where it is published. It touches nothing in `R/`. If the type scale for the paged PDF changes before this merges, the PNGs are rebuilt from the script.

