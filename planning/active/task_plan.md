# Task: Backlog move 15: chf_lt() icons in a self-contained page (#113)

lt 1.0 writes its control icons into the table's inline stylesheet as unencoded SVG data URLs. In
a page rendered with `self_contained: true`, pandoc's embedding step reads the `<svg>` tags as HTML
and rewrites their quotes, so each URL stops parsing and each icon draws as a grey square. The
move's one member is #111.

## Decided at the gate

Mechanism, decided by the planning session on 2026-12-23. Nobody has approved this plan yet. Phase 1
is written for option (a) of the open decision below.

- **Quotes become `%22`, not `'`** as the issue and the move's body have it. `%22` decodes back to
  the exact SVG lt wrote. `'` would break an SVG that already holds a `'` in an attribute, which an
  icon in a report's own CSS file, added with `lt::lt_css(x, path)`, can.
- **A `%` already followed by two hex digits is left as it is.** A hand-written SVG URL often has
  raw `<` beside `%23` colours; encoding that `%` would change what the browser reads. Every other
  `%` becomes `%25`.
- **The rewrite covers each `url("data:image/svg+xml,…")` written that way, with a raw `<`, in the
  output's stylesheets**, lt's or a CSS file's. A URL with no raw `<` is left alone. A rule given
  as declarations (`lt::lt_css(x, "td" = list(...))`) travels in the table's JSON spec, where
  pandoc leaves it alone, so it needs nothing. Other spellings (`;utf8,`, `url( "`) are not
  matched (review).
- **It assigns into the output (`out[] <- chf_lt_icons(out)`)**, which keeps its class, `lang` and `knit_meta`.
- **Nothing is posted to lt.** The finding is kept as an `upstream-draft` issue in soul.

## Open decisions

1. **Should chef rewrite lt's icon links in its own output, or wait for lt to fix them?** The
   icons are grey squares in a single-file page (`html_document`, `bookdown::html_document2`, the
   installed Get started vignette). The web book as `bookdown::gitbook` renders it by default is
   not affected.
   - (a) Recommended: chef rewrites them. Those pages show the icons from chef's next release.
     Nothing is deleted, and the rewrite can be taken out once lt ships encoded icons.
   - (b) chef changes nothing. Those pages keep grey squares until an lt release fixes it, and the
     move closes with only the draft report kept on our side.
   If not answered: chef rewrites them, as (a).

## Phase 1: batch 19, chf_lt() icons in a self-contained page (#111)

If the owner answers (b): change nothing in `R/`, `tests/`, `man/` or `NEWS.md`. Do the re-check
and file the soul issue, record the finding in `research/table-functions.md` unless the answer
rules that out, and skip the Validation items about code (review).

- [ ] Before building: the backlog's members re-check for batch 19, as /planning-init step 4 gives it
- [ ] Failing tests in `tests/testthat/test-chf_lt.R`, run against the unchanged code first.
      (1) From a fresh knit: `old <- knitr::opts_knit$get()`, defer `restore(old)`, then call
      `knitr::opts_knit$restore()` with no argument, which clears lt's flags left by an earlier
      print (restoring `old` alone does not; review). `knit_print()` of a `chf_lt()` table then
      holds five SVG icon URLs, none with a raw `<`; each decodes (`utils::URLdecode()`) to the SVG
      in lt's own `www/lt-interactive.css` and parses as XML; the output keeps class
      `c("knit_asis", "html")` and its `knit_meta`. After another `restore()`, the same holds when
      a bare `lt::lt()` table printed first.
      (2) Two `chf_lt()` prints in one fresh state: the second carries no stylesheet, and is not
      `NA` and still holds `lt-wrap` (review: a replace with nothing to match returns no string).
      (3) `chf_lt_icons()` on crafted strings, with the exact expected output: one URL holding a
      raw `<`, `\"`, `'`, `%23`, a lowercase `%2f`, a raw `#` and a lone `%`; a second, already
      encoded, with no raw `<` but a raw `#`, unchanged. A URL with no raw `<` is skipped whole, so
      the cases belong in one that has it (review).
- [ ] Failing browser test (chromote, `skip_without_chromote()`): `data.frame(a = 1:30, b = "x")`
      rendered self contained and not. `render_page()` in `tests/testthat/helper-render.R` gains a
      `self_contained` argument passed to `rmarkdown::html_document()`. The icons are on
      `INPUT.lti-search` and `BUTTON.lti-download` (`backgroundImage`) and `BUTTON.lti-funnel`
      (`maskImage`) under `.lt-wrap`. Load each computed URL as an image with
      `b$session$Runtime$evaluate(expr, awaitPromise = TRUE, returnByValue = TRUE)`, since
      `b$js()` does not await, unescaping `\"` first. Assert all three are there before asserting
      they load: in the broken self-contained page the browser computes no icon URL at all, so
      "all of them load" would pass on none.
- [ ] `R/chf_lt.R`: a helper `chf_lt_icons(x)`, string in and string out, called in
      `knit_print.chf_lt()` right after `NextMethod()` as `out[] <- chf_lt_icons(out)`. Find the
      URLs with `stringi::stri_extract_all_regex(x, pattern, omit_no_match = TRUE)`, the pattern
      written in R as
      `'url\\("data:image/svg\\+xml,[^"\\\\]*(?:\\\\.[^"\\\\]*)*"\\)'`,
      and return `x` when none has a raw `<`. Keep this form: the alternation
      `(?:[^"\\]|\\.)*` overflows ICU's stack on a long URL (probed). In each URL with a raw `<`
      encode `%` as above first, then `\"` to `%22`, `<`, `>`, `#`, and put them back with
      `stri_replace_all_fixed(vectorize_all = FALSE)`.
- [ ] Roxygen "Limits" gains a bullet: the icons' stylesheet is written once a document, by the
      first interactive lt table, so if a table made with `lt::lt_interactive()` prints before the
      first `chf_lt()` table, the icons stay grey squares in a self-contained page. Then
      `devtools::document()` (updates `man/chf_lt.Rd`).
- [ ] `research/table-functions.md`, under `chf_lt()`: what pandoc does to the URLs, which outputs
      it affects, the encoding and why `%22`, the limit above, and that the rewrite can go once lt
      ships encoded icons. Say that it lives in `knit_print()` only (`cat(format(x))` bypasses it,
      as it bypasses chef's script), and that a chunk cached under 0.4.3 replays the unencoded
      output until its cache is cleared (review). Update the file's Verified and Issues line.
- [ ] `NEWS.md`: a `# chef (development version)` heading above 0.4.3 and one bullet, which says to
      clear the cache of any cached `chf_lt()` chunk.
- [ ] File the finding as an `upstream-draft` issue in soul (there is no fork of lt): reprex,
      versions (lt 1.0, rmarkdown 2.32, pandoc 3.9.0.2), the file holding the URLs, that it does not
      block, and that Claude Code helped. Post nothing to lt.

## Validation

- [ ] Tests pass (`devtools::test()`)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] The issue's reprex, rendered self-contained and not, draws each icon it shows, checked in
      headless Chrome by loading the computed URL as an image; a screenshot of the self-contained
      page read by eye. The installed chef is also 0.4.3, so run `devtools::load_all()` and then
      `rmarkdown::render(..., envir = new.env())` in the same R session, or install the branch into
      a temporary library: a fresh `chef::chf_lt` renders the old code (review)
- [ ] `bookdown::html_document2` and `vignettes/chef.Rmd` rendered from the branch show the icons,
      and `bookdown::gitbook` still does
- [ ] `lintr::lint_package()` adds no lint, compared per file against `origin/main`
