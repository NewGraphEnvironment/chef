# Progress — Backlog move 4: forwarders from fpr and staticimports, once chef is public (#56)

## Session 2026-12-17

- Explored and drafted the phases; no plan gate in this pane: parked for the plan gate
- Created branch `56-backlog-move-4-forwarders-from-fpr-and-s` off origin/main
- Scaffolded PWF baseline from issue #56 with the drafted phases
- Next: parked 2026-12-17; paste the block under ## Phase 1, 2026-12-17

- Completed: batch members check (`FREE #15`, `FREE #17`); read #15, #17, fpr#141, fpr#129, fpr#96, fpr#30, fpr#71 and staticimports#16; probed chef 0.3.1 from a fresh install (`chf_kable()`, `chf_lt()` mapping, `chf_caption()`); real bookdown (`html_document2`, gitbook, paged) renders; a two-chapter warn-once build; headless Chrome check of `lt_html` cells and the CSV download; scan of the local repos that call `my_dt_table()`; `pak::pkg_deps()` dry run on fpr with chef in `Imports` and `Remotes`
- Corrected the plan: decision 5 (`booktabs` repeats do not error; only `scroll` does) and decision 6 (the indented caption is numbered; no snippet change)
- Findings: `findings.md`, "Phase 1 probes"
- Commits: this one
- Next: Phase 2, file the fpr issue

## Phase 2, 2026-12-17

- Completed: filed [fpr#143](https://github.com/NewGraphEnvironment/fpr/issues/143), `fpr_kable()` forwards to `chef::chf_kable()` (the tested forwarder, the warning and its once-per-session mechanism, `Imports`/`Remotes`, the `font` and `scroll` rules, fpr's own callers, tests; closes fpr#30, refs fpr#129, may close fpr#96, fpr#71 is chef#12); edited #15's body (the wrong gloss of fpr#96 corrected, boxes ticked, the last reworded to decision 8, the filed issue linked)
- Commits: this one
- Next: Phase 3, the staticimports issue

## Phase 3, 2026-12-17

- Completed: searched staticimports' open issues and pull requests (no pull request; the one on link text, #16, is the neighbour, and the filed issue refs it); verified the `my_tab_caption()` forwarder with its warning and `chef` check in a real bookdown render; scanned the local repos for `my_tab_caption()` labels (72 call sites in 34 files, comments left out, after rounds 1 and 3's corrections; all labels ASCII letters, digits and `-`, none in a `.qmd`); filed [staticimports#23](https://github.com/NewGraphEnvironment/staticimports/issues/23) against `inst/staticexports/ng_reporting.R` on the fork's default branch `ng`; edited #17's body (the tip default, the call counts, the dropped DT features, the filed issue linked, the last box reworded to decision 8)
- Commits: this one
- Next: Phase 4

## Phase 4, 2026-12-17

- Completed: both filed issues linked in #56's body under the batch, and its stale gate bullet on fpr#129 corrected; `NEWS.md` unchanged (no chef behaviour changed); `planning/backlog.md` left to `/gh-pr-merge` step 9c
- Validation: both filed issues read back from GitHub: no private repo, host, report or client name; every bare `#N` is that repo's own issue, every chef reference written in full
- Commits: this one
- Next: `/code-check branch`, `/planning-archive`, `/gh-pr-push`

### Resume

Resumed 2026-12-17 from the parked baseline; the parked resume block is spent and removed.
