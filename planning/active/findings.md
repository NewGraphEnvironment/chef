# Findings — chf_output(): read whether the knit is the paged PDF, the web book or Shiny (#6)

## Issue context

## What

`chf_output()` returns `"paged"`, `"web"` or `"shiny"`, read from the knit itself. It replaces the reports' `gitbook_on` switch and the script that rewrites it in `index.Rmd`.

## Behaviour

- `"paged"` when pagedown's Lua filters are in knitr's pandoc arguments: under `pagedown::html_paged` they are, under `bookdown::gitbook` they are not. `knitr::pandoc_to()` reads `html` for both, so it cannot tell them apart.
- `"shiny"` when `shiny::isRunning()`.
- `"web"` otherwise.

Chunk headers then use `eval = chef::chf_output() == "paged"` in place of `eval = identical(gitbook_on, FALSE)`, and `eval = chef::chf_output() != "paged"` in place of `eval = gitbook_on`.

## Why first

`chf_kable()` (#7) needs it for its scroll default and its type size, and `chf_dt()` and `chf_caption()` are web-only.

## Done when

- [ ] `R/chf_output.R` with a runnable example, and `tests/testthat/test-chf_output.R`
- [ ] Tests render a one-chapter book both ways through `bookdown::render_book`, as `research/table-engine/probe_output.R` does, and read `"paged"` and `"web"`. The detection leans on how pagedown passes its filters, not on a documented API, so this test is the guard on each pagedown release.
- [ ] `shiny` in `Suggests`

Background: `research/table-engine.md`, "What the reports already do" and "The function names this leads to" (the names were agreed 2026-11-13).


## Detection: pagedown documents `is.paged.js` (2026-11-13)

The issue and `research/table-engine.md` called the detection undocumented. It is not:
pagedown 0.21 NEWS, "Use `isTRUE(knitr::opts_knit$get("is.paged.js"))` to detect it", and
`pagedown:::html_format()` sets `fmt$knitr$opts_knit[["is.paged.js"]] = TRUE` whenever
`.pagedjs`. `rmarkdown::render()` applies a format's `opts_knit` before knitting and
restores `opts_knit` on exit, so the option is set inside the knit only. The Lua filters the
plan first keyed on are added by `html_paged()` but not by `html_resume()`.

## Mutation harness

A mutant of an exported function must replace the binding in both the namespace and the
attached `package:chef` environment under `load_all()`: tests calling `chf_output()` directly
go through `package:chef`, while a rendered chunk's `chef::chf_output()` goes through the
namespace. Replacing only the namespace copy made a mutation look caught by one test alone.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `check_pkgdown()` aborts "url is missing" | `url: ~` is deliberate while private; no `reference:` section, so no missing-topic error is possible |
