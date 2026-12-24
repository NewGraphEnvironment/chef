# Findings — Backlog move 15: chf_lt() icons in a self-contained page (#113)

## Issue context

**If we do it:** a `chf_lt()` table in a self-contained R Markdown or bookdown page shows its filter and download icons. **If we never do:** each icon is a small grey square in those pages, offline and online, unless a report encodes lt's icons itself.

Section 19 of `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 15, and places it nowhere in `planning/backlog.md`.

## Batch 19: chf_lt() icons in a self-contained page

**Why here:** lt 1.0 writes its control icons into the table's inline stylesheet as unencoded SVG data URLs, and what `knit_print()` returns for a `chf_lt()` table carries that stylesheet: five such URLs, whatever the table's controls. In a page rendered with `self_contained: true`, pandoc's embedding step reads the `<svg>` tags as HTML and rewrites their quotes, so each URL stops parsing. lt writes that stylesheet only with the first interactive lt table a knit prints, which a `chf_lt()` table is and a bare `lt::lt()` table is not, so one change to the string `knit_print.chf_lt()` returns covers the page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` table.

**Touches:** `R/chf_lt.R` (percent-encode `<`, `>`, `#`, `%`, and the quotes as `'`, in each SVG data URL of the returned output that still holds a raw `<`, leaving a URL lt has already encoded alone, and keeping its class and `knit_meta`, which `regmatches<-` would drop), `tests/testthat/test-chf_lt.R`, `research/table-functions.md` (where `chf_lt()`'s `knit_print()` is recorded), `NEWS.md` (a new development heading, since the file opens with the 0.4.3 release, and a bullet under it).

**Done when:** the issue's reprex, rendered self-contained and not, draws each icon it shows in both pages, checked in a browser by loading that icon's computed URL as an image, since a computed `url(...)` reads the same whether its SVG loads or not; and a test that starts from a fresh knit, restoring knitr's options as the existing render tests do, shows the returned output holds lt's five icon URLs, none of them unencoded, and keeps its class and `knit_meta`.

**Decided at the gate:** (a) chef rewrites the icon URLs in its own knit output: self-contained pages show the icons from chef's next release, and the rewrite can be dropped once lt ships encoded icons; or (b) chef changes nothing: self-contained pages, the installed Get started vignette among them, show grey squares until an lt release fixes it. Either way the finding is kept as an `upstream-draft` issue on our side, since there is no fork of lt; posting a report to lt is the owner's word.

| issue | title |
|---|---|
| #111 | chf_lt(): icons are grey squares in a self-contained page |





## Probes, 2026-12-23 (lt 1.0, knitr 1.52, rmarkdown 2.32, pandoc 3.9.0.2, headless Chrome)

- `knit_print()` of a `chf_lt()` table returns one string (class `knit_asis`, `html`; attributes
  `lang`, `knit_meta`). Its first `<style>` block holds five
  `url("data:image/svg+xml,<svg xmlns=\"…` URLs, all from lt's `www/lt-interactive.css`. lt's
  scripts write no icon URL of their own.
- The reprex rendered self-contained: the browser computes no `url()` for any icon (0 found).
  Not self-contained: download, funnel and search icons compute and load.
- With the URLs encoded in `knit_print()`'s return, all three load in both renders. Tried with `'`
  and with `%22` for the quotes; both work.
- With `%22`, each of the five decodes to exactly the SVG in lt's stylesheet and parses as XML.
  lt's five hold no raw `%`, `#` or `'` today.
- `bookdown::html_document2` mangles all five. `bookdown::gitbook` with its defaults leaves them
  unmangled, so the split web book shows its icons today.
- A bare `lt::lt()` table printed first: the `chf_lt()` output still carries all five. An
  `lt::lt_interactive()` table printed first: the `chf_lt()` output carries none.
- `htmltools::tagList()` of a `chf_lt()` table does not knit_print at all (it errors), so it is no
  other route to a page.
- lt's GitHub head is one commit past its 1.0 release (2026-12-19), a version bump to 1.0.1 that
  touches only `DESCRIPTION` and `NEWS.md`.

## Build, 2026-12-23 (same versions)

- Gate: the owner answered (a) in #113, 2026-12-24 UTC. Members re-check for batch 19: `FREE #111`.
- The plan's two-table test expected the second table's output to hold `lt-wrap`. It does not, before
  or after the change: lt's script builds the wrapper in the browser. The test asserts the table's
  spec (`data-chf-freeze`) and not `NA` instead.
- The unrolled pattern's limit is the number of escapes, not the length: it matched 1e7 plain
  characters and 1e5 escaped quotes, and overflowed at 5e5 escaped quotes. A possessive form of it
  overflowed on 2e6 plain characters. lt's five icons hold 6 to 18 each, so the plan's form stays. The
  test uses 2e6 characters and 1e4 quotes, on which the alternation form overflows.
- Branch renders, icons loaded as images in headless Chrome: the reprex self-contained and not,
  `bookdown::html_document2`, `bookdown::gitbook` and `vignettes/chef.Rmd` load the download, funnel
  and search icons; none broken.
- A `cache = TRUE` chunk rendered with the installed 0.4.3 and again from the branch computes no icon
  URL: the cached output is replayed, as NEWS says.
- lt alone, self-contained: 6 icon elements and 0 computed `url()`s (6 when not self-contained).
  Kept as an `upstream-draft` issue on our side; nothing posted to lt.
- The broken search icon is not a grey square, as #111 and the plan had it: installed 0.4.3,
  self-contained, draws the download and funnel buttons as grey squares and leaves the search box
  with no icon (computed `background-image: none`; screenshot of the open filter read by eye).
