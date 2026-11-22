# Task: Backlog move 5: captions that read on any page, and the test data's licence line (#63)

**If we do it:** a `chf_kable()` or `chf_dt()` caption prints above its table, on one line, on Bootstrap 5 pages (the pkgdown site, bslib Shiny) and on pages that set no table width. The Get started article drops its interim caption rule, and chef states no licence for the bundled table that the catalogue does not give. **If we never do:** a scrolling `chf_kable()` table's caption sits out of sight at the bottom of its scroll box, a `chf_caption()` caption wraps one word to a line, and `inst/testdata/README.md` keeps claiming the Open Government Licence.

## Context

On Bootstrap 5 pages (the pkgdown site, bslib Shiny), Bootstrap's reboot sets `caption { caption-side: bottom }`. So a scrolling `chf_kable()` table's caption sits at the bottom of its 500 px scroll box, out of sight (#60), and `chf_dt()`'s own DT caption sits under its rows. Separately, `chf_caption()` returns a table with no rows, which is only as wide as its widest word, so on a page that gives tables no width its caption wraps one word to a line (#62). And `inst/testdata/README.md` says the bundled PSCIS table is under the Open Government Licence, but the catalogue says Access Only (#58).

**What exploration changed:** the issues assume `inst/chf_kable/chf_kable.css` "joins every knit". It doesn't. It is attached only by `knitr::knit_meta_add()` inside `chf_kable()` (`R/chf_kable.R:231`, the only call). So a page with only `chf_dt()` or `chf_caption()` never loads it, and neither does any Shiny app. A stylesheet rule would miss #62's own Get started case once the article's interim rule comes out.

## Decided at the gate (owner, 2026-11-22)

1. **Inline styles, not stylesheet rules.** `caption-side: top` goes on each caption tag `chf_kable()` and `chf_dt()` write, and `width: 100%` on `chf_caption()`'s table. This works on every page, Shiny included. Cost: a report's own `caption { caption-side: bottom }` can't move it without `!important`. This replaces #60's suggested `:where()` rule.
2. **chef puts DT's own caption on top too**, when `chf_dt(caption_text =)` is used outside a bookdown knit. A caption the caller passes as DT's `caption` in `...` is left alone.
3. #58 was decided 2026-11-21 (keep the table, no NOTICE). The same licence claim also sits in three source files that #58 doesn't name. They get the same edit, since the repo goes public.

## Phase 1: Captions on any page (#60, #62)

- [x] Tests first (they fail until the code lands):
  - `test-chf_caption.R`: the returned `<table>` carries `style="width: 100%;"`. The exact-HTML expectations change to match.
  - `test-chf_kable.R`: in web and paged output, every `<caption` carries `caption-side: top`. This holds next to kableExtra's `font-size: initial !important` style on the web, after the paged rewrite removes that style, and on a caption of several pieces. A LaTeX kable is unchanged. The existing test at ~line 1510, which checks that the web keeps kableExtra's caption style, is updated to match.
  - `test-chf_dt.R`: outside a knit, `w$x$caption` carries `caption-side: top`. In a bookdown knit, the prepended `chf_caption()` carries the width. A caller's own `caption =` is untouched.
  - **One render test on a Bootstrap 5 page** (`test-chf_kable.R`). The page is `rmarkdown::html_document(theme = list(version = 5))` with a scrolling 120-row `chf_kable()`, a `chf_dt(caption_text =)` and a `chf_caption(label =)`. Chrome prints it, then the PDF text is read back:
    - the kable caption is printed (a caption at the bottom of the box is clipped out of the print);
    - the DT caption comes before its header text;
    - the `chf_caption()` caption is on one line.
- [x] `tests/testthat/helper-render.R`: move the Chrome print block out of `render_chf_kable()` into a shared `print_pdf()`, so the new test reuses the TMPDIR and MAC_CHROMIUM_TMPDIR handling (#16, #32). Add a `render_bs5_page()`. The skip needs `bslib`.
- [x] `R/chf_caption.R`: `htmltools::tags$table(style = "width: 100%;", ...)`. The roxygen says why.
- [x] `R/chf_kable.R`: a helper adds `caption-side: top;` to every `<caption>` tag of an HTML kable, merging it into any style already there. It runs after `chf_kable_paged_type()` (whose regex matches kableExtra's exact style string) and before `scroll_box()`. The roxygen names it among the defaults.
- [x] `R/chf_dt.R`: `htmltools::tags$caption(style = "caption-side: top;", htmltools::HTML(caption_text))`, and the roxygen.
- [x] `vignettes/chef.Rmd`: remove the interim `caption-side: top` css chunk (the comment naming chef#60).
- [x] `DESCRIPTION`: add `bslib` to Suggests. Then `devtools::document()`.

## Phase 2: Test data licence line (#58)

- [x] `inst/testdata/README.md`: drop "Contains information licensed under the Open Government Licence – British Columbia." The source line stays.
- [x] The same claim in `data-raw/testdata_pscis.R:4`, `research/table-engine/make_table.R:4` and `research/table-engine.md:113`: keep the layer name, drop the licence words.

## Owed at the end (reported, done after merge)

- [ ] Close #60, #62, #58 and #63 by hand after the merge. Closing keywords do nothing on `scaffold`.

## Validation

- [ ] Tests pass (`devtools::test()`, which sets NOT_CRAN, so the render tests run)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

**How each change is proved:**
- **Restore the bug:** revert each of the three inline styles in turn in a scratch worktree, and confirm the Bootstrap 5 render test fails for each.
- **The web book still numbers the caption:** the existing gitbook tests check that the `chf_caption()` and `chf_dt()` captions are numbered and both cross-references resolve.
- **The paged PDF is unchanged:** the existing paged print tests pass, and so do the caption-size tests from #46.
- **The site:** `pkgdown::build_article("chef")` locally. Its captions sit above their tables and read on one line at phone width, and a phone-viewable copy is offered before the merge.
- **Package checks:** `lintr::lint_package()` adds no lint per file (compared with a worktree of `origin/scaffold`), and `pkgdown::check_pkgdown()` passes.
- **Issue bodies:** #60's and #62's Fix sections, and #63's "Decide at the gate", are edited to record the decisions.

