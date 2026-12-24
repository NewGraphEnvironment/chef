## Outcome

`chf_lt()`'s control icons now draw in a self-contained page (#111). lt writes them into its
stylesheet as unencoded SVG, which pandoc's embedding step rewrites; `chf_lt()`'s `knit_print()`
now percent-encodes those URLs (`chf_lt_icons()` in `R/chf_lt.R`), keeping the output's class and
`knit_meta`, and the rewrite can go once lt ships them encoded. The design and its limits are in
[`research/table-functions.md`](../../../research/table-functions.md), "Icons in a self-contained
page". An upstream draft is kept on our side, and nothing was posted to lt.

Two things turned out otherwise than planned. The broken search icon is not a grey square, as the
issue had it: the search box just has no icon. And the output of a document's second table holds
no `lt-wrap`, since lt builds that box in the browser.

## Measurement

- Before the change, the issue's reprex rendered self-contained computed no icon URL in headless
  Chrome. From the branch, every icon it draws loads as an image: the reprex self-contained and
  not, `bookdown::html_document2`, `bookdown::gitbook` and the Get started vignette.
- A chunk cached with chef 0.4.3 and rendered again from the branch computes no icon URL, so the
  `NEWS.md` bullet says to clear it.
- The regular expression that finds the URLs: the unrolled form matched 10 million plain
  characters and 100,000 escaped quotes, and overflowed at 500,000 quotes. The alternation form
  overflows at 1 million characters, and a possessive unrolled form at 2 million. lt's five icons
  hold 6 to 18 quotes each, so the unrolled form stays.
- Suite: 198 tests, 0 failed, 0 errors, 1 skipped. `lintr::lint_package()`: no lints on the branch
  or on `main`.
- Code check: 4 rounds, ending clean. No code defect was found. Rounds 1 to 3 each caught a claim
  in the branch's own text that was wider than what had been measured.

Closed by: the pull request for branch 113-backlog-move-15-chf-lt-icons-in-a-self-c
