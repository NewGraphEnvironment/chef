# Task: Backlog move 4: forwarders from fpr and staticimports, once chef is public (#56)

Backlog move 4 in `planning/backlog.md`: a report that still calls `fpr::fpr_kable()`, `my_dt_table()` or `my_tab_caption()` runs through chef unchanged, with a one-time warning naming the new function. Members (batch 4): #15 (`fpr_kable()` to `chf_kable()`) and #17 (`my_dt_table()` to `chf_lt()`, `my_tab_caption()` to `chf_caption()`). chef is public (v0.3.1), so each forwarder's issue can now be filed in fpr and staticimports, which are public and cannot name a private repo. This repo's own paths do not change: the work is two issues filed in other NGE repos, and the one PR here carries the plan's archive and closes #56, #15 and #17.

## Decided at the gate

No pane gate: this plan was drafted by an unattended reviewed park, so the decisions below are mine (mechanism choices) and the next reader may revise them at the resume. The Plan review (`review-plan.md`) changed 1, 2, 3, 4, 6 and 8.

1. **One warning text for all three forwarders**, in the new function's terms, no private reference: `` `fpr_kable()` is moved to `chef::chf_kable()` and will be removed; call that instead. `` (likewise `my_dt_table()` / `chef::chf_lt()`, `my_tab_caption()` / `chef::chf_caption()`). Read fpr's open issue on deprecating forwarders first (Phase 1) and fix the text before either issue is drafted; where it settles a text, use it. Raised with `warning(call. = FALSE)`; the issues say a knit prints it unless the chunk sets `warning = FALSE`.
2. **The once-per-session mechanism is each repo's own.** fpr already imports rlang, so its issue offers `rlang::warn(.frequency = "once")` (per session) and lets that issue choose after reading fpr's deprecating-forwarder issue. staticimports copies code into a report, which cannot assume rlang or lifecycle, so its issue uses a base option, named `nge.forwarded.<function>` (not `chef.`, chef's own option prefix). A book with `new_session: yes` warns once per chapter; the issues say so.
3. **fpr reaches chef by `Imports: chef` and `Remotes: NewGraphEnvironment/chef`.** pak follows a dependency's own `Remotes:` (so `yihui/lt` resolves); `install.packages()` and renv may not, and the issue says so. A dry run, `pak::pkg_deps()` on the fpr branch, is in Phase 1. staticimports copies code, so its forwarders check `requireNamespace("chef", quietly = TRUE)` and stop with the install line (not a raw "no package called chef"); its issue also adds `Suggests: chef` with `Remotes:`, and tests that skip without chef.
4. **`font` and `scroll` are passed only when given.** The `fpr_kable()` forwarder passes `font` when the caller gave it or `exists("font_set", envir = globalenv())`, else leaves `chf_font()`; `scroll` is never passed unless given, since chef's `NULL` default differs from fpr's `TRUE` and a passed `TRUE` triggers chef's no-scroll-box print message. This closes the `fpr_kable()` part of fpr's global-defaults issue only: the fpr PR says "Refs", not "Closes", and notes that decision 4 differs from the `getOption("fpr.font_set", 11)` that issue proposes.
5. **fpr's own callers move to `chef::chf_kable()` in the same fpr PR**, so the warning fires from a report's call and not from fpr's table functions. Four things the issue states (corrected by Phase 1's probes): the memo function passes `booktabs = TRUE`, which chef (and fpr) already pass; `knitr::kable()` takes it in `...`, so the repeat does not error, and the PR drops it as tidying, not as a fix; chef's table is always HTML, and the memo function's report knits to a paged.js HTML format, so it moves; `fpr_table_fish_site()` and `fpr_table_fish_density()` pass `scroll = F, ...`, which does error when a caller gives `scroll` (reproduced; fpr#30), so `scroll` becomes a formal on both and the PR closes fpr#30; and fpr's issue on the knit that truncates at an unclosed Div (fpr#96) is "may close": its reproducing data is not available to probe.
6. **`my_tab_caption()` forwards as #17 states it.** `chf_caption()`'s tag prints an indented `<caption>`, and a real `bookdown::html_document2`, `gitbook` and `pagedown::html_paged` render numbered it and resolved `\@ref(tab:label)` in all three, so the snippet needs no `htmlPreserve()` and no unindent (settled in Phase 1, `findings.md`).
7. **No code change in chef.** A defect found while verifying is filed as its own chef issue naming move 4 and left out of `planning/backlog.md`. The one edit in chef is a research sentence that said the move closes fpr#96 and fpr#129, which the filed issue does not (round 1).
8. **#15 and #17 close with this PR**, once each filed issue exists. Their last "Done when" box ("a report call runs through it unchanged") is edited in each body: filing is ticked, and "runs unchanged" moves into the filed issue's own acceptance, since the forwarder PRs live in the other repos.
9. **Every chef reference in a filed issue is written in full** (`NewGraphEnvironment/chef#N`): a bare `#N` in fpr or staticimports links to that repo's own issue. chef 0.4.0 (released after the park) removed the default tip, so the issues name the version each result came from; they say the forwarder passes only what the caller gave, and name the chef version probed.

## Phase 1: Verify the forwarder contract against chef and the old copies

- [x] Before building: batch 4's members are free to build (`FREE #15`, `FREE #17`, checked 2026-12-17 and again at the resume); on any other answer, build nothing of this batch and write it under `## Open decisions`.
- [x] Read #15, #17, their comments, fpr's two open issues the backlog names (deprecating forwarders; global defaults replaced by `getOption()`) and fpr's open issue on duplicate-argument or `scroll` handling in its fish table functions, as they stand that day; fix decision 1's text.
- [x] Install chef from GitHub into a scratch library (`pak::pak("NewGraphEnvironment/chef")`; the library at the park held an old 0.1.0), record its version, and probe one call each: a `chf_kable()` call written as an `fpr_kable()` call (positional and named, `col_width_min`, `...` to `kable()`, `scroll` unset); `chf_lt()` by the #17 mapping with `escape = FALSE` to `lt::lt_html()` on the character and factor columns (a table with none is the edge), `escape = TRUE` dropped, a vector `escape` stopping clearly, `"dt-center"`, `"dt-left"`, `"dt-right"` and any other class, `page_length = -1`, `caption` (partial match), `style_input` dropped, a stray DT argument stopping, the CSV download of an `lt_html` column (fpr's neighbouring open issue on exported link text, in staticimports); and `chf_caption()` through the snippet with and without `tip_text`.
- [x] A real `bookdown::html_document2` render of the `my_tab_caption()` forwarder: the output carries "Table N:" and `\@ref(tab:label)` resolves; one paged (`pagedown`) render of an `fpr_kable()`-style call through the forwarder; a chunk label holding `_` stops.
- [x] Grep the report repos on this machine for `my_dt_table(` piped into `DT::` (`formatStyle`, `formatRound`), which an lt table breaks, and for `escape = `; list the Excel button and column dragging, gone with `chf_lt()` (NEWS 0.2.0), in the issue.
- [x] `pak::pkg_deps()` on fpr with the `Imports`/`Remotes` change (a scratch branch of the checkout, not pushed), and confirm the memo function's output format.
- [x] Record every result in `findings.md`; a claim in #15 or #17 the probes disprove is corrected in that issue's body, not a comment (the "scroll box that drops rows" gloss of fpr's PDF issue included).

## Phase 2: File the fpr issue (#15)

- [x] File in `NewGraphEnvironment/fpr`: `fpr_kable()` forwards to `chef::chf_kable()`. Body (public, no private reference, no report or repo names from fpr's issues): the warning text and mechanism (decisions 1, 2), `Imports`/`Remotes` (3), `font` and `scroll` (4), the internal callers and their four fixes (5), tests (an option restored by hand: fpr has no withr; a report call runs through unchanged and warns once), and acceptance: a call in a report runs through unchanged. Closes only what Phase 1 showed it closes; "Refs" for the global-defaults issue; fpr's List of Tables issue is a limit of every engine, now chef's `NewGraphEnvironment/chef#12`.
- [x] Tick #15's boxes for chef public and issue filed, reword the last as decision 8, and link the filed issue.

## Phase 3: File the staticimports issue (#17)

- [x] File in `NewGraphEnvironment/staticimports`, against `inst/staticexports/ng_reporting.R`: the Phase 1 mapping (`escape`, `col_align`, `page_length = -1`, `caption`, `style_input`, DT pipes), the verified `my_tab_caption()` snippet, what a report sees (a chunk label holding `_`, `.`, `/` or a non-ASCII letter stops; a Quarto knit stops; the return is an lt table: Shiny moves to `chef::chf_lt_output()` and `lt::render_lt()`; no Excel button or column dragging), the warning text, mechanism and `requireNamespace()` check (decisions 1 to 3), `Suggests: chef` with tests, and acceptance as decision 8.
- [x] Search staticimports' open issues and pull requests for forwarders and `my_dt_table` first (one open issue at the park, on link text in exports).
- [x] Tick #17's boxes for chef public, `chf_caption()` merged and issue filed, reword the last as decision 8, and link the filed issue.

## Phase 4: Close the move in this repo

- [x] Both filed issues are linked in #56's body under the batch; `planning/backlog.md`'s move 4 is left to `/gh-pr-merge` step 9c.
- [x] `NEWS.md` is unchanged: no behaviour of chef changes.

## Validation

- [x] Each filed issue was read back with `gh issue view`: no private repo, host, report or client name, and no bare `#N` (each chef reference in full)
- [x] The Phase 1 probe's results are in `findings.md`, with the chef version they ran against
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
