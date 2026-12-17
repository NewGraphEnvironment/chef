## Checklist read

- code-check.md: the prose (table rows skipped) of the Mechanisms H3s "One fact derived twice" (read to its end), "A proxy is not the property", "A guard's scope, escape hatches, and remedies" (headed, first part) and "Documentation Staleness". Not read in full: the other Mechanisms H3s and every "Rules that stand alone" and "Security" heading (about 40 headings; none matches the diff's subject).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index only. No heading covers `rlang::warn(.frequency=)`, `do.call` over `...` or `lt::lt_html`, so they were run, not read.
- Run, not read, this round (chef 0.4.0, lt 0.5.32, rlang 1.3.0, knitr 1.52, scratch library): both `fpr_143.md` and both `staticimports_23.md` code blocks, extracted from the live bodies by script (the five live bodies are byte-identical to `issues4/` snapshots, diffed); `scan2_y.R` and `scan_cap_z.R` as written, then copies that classify every counted line by fence, `eval` flag and file content (`md5sum`); a headless-Chrome load of the forwarded `escape = FALSE` table; `pak::pkg_deps()` on a copy of fpr's `origin/main` DESCRIPTION with `Imports: chef` and `Remotes: NewGraphEnvironment/chef` added to the existing `Remotes:` field; `gh` for every issue and PR number cited, and for the visibility of every repo name that appears in a changed file; fpr `origin/main` (1722f95) `R/fpr_kable.R`, `R/tables.R`, `R/fpr_table_cv_summary_memo.R`, `inst/staticexports/fpr_kable.R`, DESCRIPTION; staticimports `origin/ng` (19cd73c) `ng_reporting.R`, DESCRIPTION, `tests/testthat/helper-exports.R`; chef `R/chf_caption.R`, `chf_font.R`, `chf_output.R`, `chf_kable.R`, `chf_lt.R`.
- Not done: no document rendered (no bookdown, no gitbook, no paged build), nothing timed, no edit to the repo, the library or the filed issues. The CSV download of an `lt_html` column, the three bookdown renders and the once-per-chapter count were not re-run: they need a render. The snapshot of the changed files (`changed`) was compared with the tree for `task_plan.md` and `research/table-functions.md` (identical); the diff already holds `review-round3.md`, so it is the current HEAD.
- origin/main has moved since the last merge (PR #95, `planning/backlog.md` and an archive directory only; no overlap with a file this branch changes). Merge it before the PR (`git merge origin/main`).

## Enumeration

### (a) Versions, states and chef defaults

Source of truth: `git tag` (v0.1.0 ... v0.4.0), `gh release list` (v0.4.0 Latest, 2026-12-17T15:06:04Z), `gh api` for each PR and issue, `git show <ref>:DESCRIPTION`, `R/` in the tree. `v0.4.0` is c3961ef and is an ancestor of HEAD; 9b00b56 is 0.3.1; 09c1789 is 0.4.0. `R/chf_caption.R`: `tip_flag = FALSE`, `tip_text = NULL`, `tip_flag = TRUE` alone stops. `R/chf_font.R`: 9 paged, 11 web. `R/chf_kable.R`: `scroll = NULL`, `font = chf_font()`. chef `Remotes: yihui/lt`, `lt (>= 0.5.32)`; yihui/lt DESCRIPTION 0.5.32; CRAN holds lt 0.5 (so "until lt 0.6 is on CRAN" holds).

| member | source of truth | verdict |
|---|---|---|
| fpr_143.md:5 "checked against 0.3.1, and again on 0.4.0" | tags, findings.md:66 | consistent |
| fpr_143.md:31 type size 11 web, 9 paged | `chf_font()`; run: web 11px, paged 9px | consistent |
| fpr_143.md:32 `scroll` NULL default; `scroll = TRUE` in print: message, ignored | run under `is.paged.js = TRUE`: message printed, no box | consistent |
| fpr_143.md:53 pak resolved chef 0.4.0 and lt 0.5.32, "checked 2026-12-17" | re-run today: chef 0.4.0 github, lt 0.5.32 github | consistent |
| fpr_143.md:57 memos knit with `pagedown::html_letter`, a paged.js format | `html_letter()` sets `is.paged.js` (round 3); the memo's output format itself comes from a report, not derivable here | consistent, not derivable |
| fpr_143.md:78, chef_15.md:12 "fpr#71 now tracked in chef#12" | `gh`: chef#12 open, its body says so | consistent |
| chef_15.md:14, chef_17.md:28 "against 0.3.1, re-run on 0.4.0" | findings.md:66 | consistent |
| chef_17.md:19, staticimports_23.md:84 "since chef 0.4.0 ... no tip" | `R/chf_caption.R`; run: `my_tab_caption("C")` prints no tip, `tip_text` only gives `tip_flag = TRUE`, `tip_flag = TRUE` alone stops with the quoted message | consistent |
| chef_17.md:33 "`chf_caption()` (#9) is merged" | #9 closed 2026-11-15 | consistent |
| staticimports_23.md:7 "re-run against 0.4.0 the same day" (forwarders, browser check, CSV, gitbook and paged renders, once-per-chapter warning) | forwarders and browser check re-run now (2 anchors, escaped by default 0); the renders and the CSV not re-run | behaviours hold; render and CSV parts not re-derivable here (round 3 reached the same limit) |
| findings.md:5, task_plan.md:3 "v0.3.1 when drafted, 0.4.0 since 2026-12-17" | tags | consistent |
| findings.md:13, :62, :66, task_plan.md decision 9 (PR #93 merged 15:03, released 15:06 UTC) | `gh`: #93 merged 15:03:27Z, v0.4.0 15:06:04Z | consistent |
| findings.md:6 "public since move 9" | #85 closed 2026-12-03T06:37:12Z | consistent |
| review-plan.md:14 tip default | now says "a PR that merged after the park changed" | consistent (round 3's fix) |
| research/table-functions.md:36 tip bullet | `R/chf_caption.R` | consistent |
| chef_15.md:5, chef_17.md:5, chef_56.md:3 "waits for chef to go public" / "waits on chef going public ... Then run `/planning-init`" | chef public since 2026-12-03; the same bodies tick "chef is public" | present tense no longer true; finding 3 |
| findings.md:67 "92 ... 39 ... 73" | superseded in the same file at :70 | consistent as dated history |
| progress.md:10 "probed chef 0.3.1" | heading dates it; findings.md:66 records the re-run | consistent as history |

### (b) Numbers that count something

Source: the two scans re-run unchanged: `scan2_y.R` gives calls 80, files 48, `escape = FALSE` 29, `escape = TRUE` 1, other `escape` 0, `col_align` 0, `page_length` 38, `cols_freeze_left` 67, `font_size` 2, `style_input` 0, `page_length = -1` 0, `caption=` `filter=` `options=` `rownames=` `extensions` `buttons` 0, piped into `DT::` 1; `scan_cap_z.R` gives files 35, `.qmd` 0, calls 72 in 34 files, labelled 72, labels outside ASCII letters, digits, `-` 0. Re-derived by parsing each call with `parse()`: 80 calls, every `escape` is the literal `TRUE` or `FALSE` (29 and 1), 77 calls have no positional argument and 3 have one (the data), so no call passes `col_align` or `page_length` by position. The one `DT::formatRound` pipe was also looked for within 300 characters after every call: only that one.

| member | as written | re-derived | verdict |
|---|---|---|---|
| `my_dt_table(` calls | 80 (staticimports_23.md:46, :56; chef_17.md:12, :15; findings.md:55, :70) | 80 matched lines, 48 files, none outside a fence, none inside a comment | consistent for "lines of code that match"; see boundaries below |
| `escape = FALSE` | 29 | 29 | consistent |
| `escape = TRUE` | 1 | 1 | consistent |
| `cols_freeze_left` / `page_length` / `font_size` | 67 / 38 / 2 | 67 / 38 / 2 | consistent |
| none pass `col_align`, `style_input`, `caption`, `filter`, `options`, `rownames`, `extensions`, `buttons`; none `-1` | 0 each | 0 each (also none by position) | consistent |
| piped into `DT::`, in a package README | 1 | 1, in a `README.Rmd` | consistent |
| "about 14 are not in a report" | about 14 | a guidebook (2), blog posts (5), package READMEs (7) = 14; a proposal repo adds 2 more | consistent ("about") |
| `my_tab_caption(` calls | 72 in 34 files | 72 in 34 files | consistent |
| labels all ASCII letters, digits, `-`; none in a `.qmd` | 0 exceptions, 0 | 0, 0 | consistent |
| every `#N` and `owner/repo#N` in the five bodies | titles and states | `gh`; every bare `#N` in fpr_143.md and staticimports_23.md is that repo's own (script over both bodies); every chef reference is written in full | consistent |
| fpr callers of `fpr_kable()`: memo 1, `R/tables.R` 3 | findings.md:10 | `git grep` on fpr `origin/main`: memo line 27; tables.R lines 244, 289, 316; nothing else outside `docs/` and `NEWS.md` | consistent |
| "fpr imports rlang, not lifecycle"; "#141 suggests `lifecycle::deprecate_warn()`" | fpr_143.md:38 | DESCRIPTION `Imports` has rlang, no lifecycle; fpr#141 body names `lifecycle::deprecate_warn()` | consistent |

Population boundaries the scans cross that the issue text does not state (the scans are line scans over `.Rmd`, `.R` and `.qmd` files; the bodies say "calls, not commented out"):

| boundary | `my_dt_table(` | `my_tab_caption(` | stated in a body? |
|---|---|---|---|
| a call in a chunk with `eval = FALSE` (never runs, the forwarder never sees it) | 5 of 80 (none with `escape = FALSE`) | 4 of 72 | no |
| calls in byte-identical copies of one scripts file shared by four repos (`md5sum`) | 8 of 80, 4 of them `escape = FALSE`; 2 per copy | 8 of 72 | no ("in the repos on one machine" covers it only if each repo's copy is meant) |
| distinct call texts | 26 of 80 | 3 of 72 | no |
| only `.Rmd`, `.R`, `.qmd` are searched (no `.md`, no `.Rmd.orig`) | yes | yes | partly ("calls") |
| directories excluded: `renv`, `.git`, `_book`, `docs`, `planning`, `research`, `hold`, chef's checkouts, one duplicate worktree | a `hold/` file holds 1 call, a `planning/` archive of another repo 1 call | none checked | findings.md:55 names `renv`, `docs`, `planning`, `research`; the bodies name only chef's checkouts and the worktree |
| definitions, roxygen, markdown fences | none in the 80: every one is inside a fence, none is a definition (`my_dt_table <-` does not match `my_dt_table(`) | same | n/a |
| a commented line inside a multi-line call | 0 (checked on the extracted call text) | n/a | n/a |
| runnable calls only (not `eval = FALSE`) | 75, with `escape = FALSE` 29 | 68 | no |
| runnable, one copy of the shared file | 69, with `escape = FALSE` 26 | not computed | no |

None of these moves a qualitative statement (no `-1`, no `col_align`, no `DT::` pipe other than one, no label outside ASCII letters, digits, `-`). They move the headline counts (80, 29, 72) if read as "calls a report runs".

### (c) Copies of a fact the fixes changed

| fact | copies | verdict |
|---|---|---|
| population label for the scan | staticimports_23.md:46, :86; chef_17.md:12, :18; findings.md:55; task_plan.md:25; progress.md:10, :24 | all say "repos on this machine / one machine that call(s) it", with "reports, package READMEs and blog posts" where it is listed; round 3's fix reached every copy |
| the live-call counts (80/48/29/67/38/2/72/34) | staticimports_23.md:46, :56, :86; chef_17.md:12, :15, :18; findings.md:55, :70; progress.md:24 | all equal the scan output; the older 92/50/39/73/35 survive only in findings.md:67 and :70 as named history |
| `Imports` / `Remotes` instruction | fpr_143.md:42-49; chef_15.md:15; task_plan.md decision 3; staticimports_23.md:94; chef_17.md:27 | all say "add to the existing `Remotes:`"; fpr_143.md shows the whole resulting `Remotes:` field and the `Imports:` line with "the existing entries"; run: that DESCRIPTION resolves chef 0.4.0 and lt 0.5.32 |
| tip default | staticimports_23.md:84; chef_17.md:19; findings.md:13, :62, :66; task_plan.md decision 9; research table-functions.md:36; review-plan.md:14 | consistent |
| closing status: closes fpr#30, refs fpr#129 (only its `fpr_kable()` part), may close fpr#96, fpr#71 is chef#12 | fpr_143.md:75-78; chef_15.md:11-12; chef_56.md:16; findings.md:33; task_plan.md decisions 4, 5, 7; progress.md Phase 2; research table-functions.md:43 | consistent in status; fpr#30, #129, #96, #71 are open and their bodies say what the issue says they say |
| which fpr callers move and what each does with `font` | fpr_143.md:57-62 and :69; findings.md:10, :69; task_plan.md decision 5 | consistent: memo passes its own `font` (11), the three `tables.R` functions get `font_set` today through `fpr_kable()`'s default and keep it through the forwarder's rule |
| `inst/staticexports/fpr_kable.R` | fpr_143.md:74; task_plan.md decision 5; findings.md:70 | consistent; `cmp` against `R/fpr_kable.R` identical; added in fpr commit 50e2c5a "to test staticexport complexities" as the body says; chef_15.md does not name it (not required) |
| the forwarder's warning text | fpr_143.md:36; staticimports_23.md:90; task_plan.md decision 1 | text in the bodies agrees; what the fpr forwarder prints does not: finding 4 |
| pager menu after the move | staticimports_23.md:55; findings.md:49, :54, :56; research table-functions.md:30 | the bodies and findings.md:56 disagree with research:30 and the run: finding 2 |
| research sentence | table-functions.md:43 against fpr_143.md | says the same as the issue; its header does not date it: finding 5 |

### (d) Private-reference scan

Patterns (case-sensitive extended regex unless noted), run per file with `grep -c`, then `-o` for the hits: local absolute paths (`/Users/`, `/private/`, `/var/folders`, `/tmp/`, `~/Projects`, `Projects/repo`, `/home/`); `scratchpad|scratch `; e-mail `[A-Za-z0-9._-]+@[A-Za-z0-9.-]+\.[a-z]+`; an at-sign mention; host words (`m1`, `m4`, `tailscale`, `ssh`, `tunnel`, `localhost`, `port N`); report-title place names (Wedzin, Neexdzii, Morice, Bulkley, Skeena, Peace, Fraser, Babine, Nechako, Kwa, Vancouver); credential words; person names; skill and convention words (`agent-operations`, `soul`, `goat`, `coordinator`, `planning-init`, `planning-archive`, `gh-pr-`, `backlog-sweep`, `code-check`, `compact-prep`, `SRED`, `CLAUDE.md`, `umbrella`, `comms/`); repo-name stems; and every directory name under the local checkout root matched as a whole word (260 names, `grep -F -w`) against the concatenation of all thirteen files.

| file | local path | scratch word | e-mail | `@` | host | place | credential | person | conventions | repo stems | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| fpr_143.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | clean |
| staticimports_23.md | 0 | 0 | 0 | 1 (`\@ref`) | 0 | 0 | 0 | 0 | 0 | 1 (`ng_reporting.R`) | clean |
| chef_15.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | clean |
| chef_17.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 (`ng_reporting.R`) | clean |
| chef_56.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 (Chang, in `wch/staticimports`) | 2 (`/planning-init`, `/backlog-sweep`, chef's own issue) | 0 | accepted (chef's own workflow words in chef's own issue) |
| research/table-functions.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | clean |
| task_plan.md | 0 | 2 (a scratch library, a scratch branch) | 0 | 2 (`\@ref`) | 0 | 0 | 0 | 0 | 2 (`/gh-pr-merge`, `/planning-archive`) | 1 (`ng_reporting.R`) | clean: generic words |
| findings.md | 0 | 4 (generic) | 0 | 1 (`\@ref`) | 0 | 0 | 0 | 1 (Winston Chang, public package author) | 1 (`/code-check`) | 2 (`ng_reporting.R`) | clean |
| progress.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 (`/gh-pr-merge`, `/code-check`, `/planning-archive`, `/gh-pr-push`) | 1 (`ng_reporting.R`) | clean |
| review-plan.md | 0 | 0 | 0 | 1 (`\@ref`) | 0 | 0 | 0 | 0 | 0 | 0 | clean |
| review-round1.md | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | headings | 0 | clean |
| review-round2.md | 0 | 3 (generic) | 0 | 1 (`\@ref`) | 0 | 1 ("Vancouver time") | 0 | 0 | headings | 2 names of public repos | clean (visibility of every repo name checked with `gh`: all three are public) |
| review-round3.md | 0 | 4 (generic) | 0 | 0 | 1 (the word "tunnel", in a pattern list) | 0 | 2 (the word "credential", in a pattern list) | 0 | headings | see finding 6 | one hit: finding 6 |

Whole-word match of the 260 local directory names against the thirteen files: hits only for `chef`, `fpr`, `staticimports`, `fwapgr`, `new_graphiti`, `stac_floodplains_bc`, `water-temp-bc` and four ordinary English words (`breaks`, `fresh`, `hold`, `link`). `gh repo view` visibility: `new_graphiti`, `stac_floodplains_bc`, `water-temp-bc`, `fwapgr` public. The two private repo kinds described in round 2 and round 3 ("a proposal template", "the report template repo") are named by kind only. No e-mail address, home-directory path, account name or credential value in any file or body.

### (e) The code blocks run on chef 0.4.0 (scratch library: chef 0.4.0, lt 0.5.32)

`fpr_kable()` forwarder (fpr_143.md, extracted block):

| sentence | run result | verdict |
|---|---|---|
| "takes `fpr_kable()`'s arguments by name and in order" | `names(formals(fpr_kable))` identical to `names(formals(chef::chf_kable))`; defaults differ only in `scroll` (TRUE against NULL) and `font` | holds |
| "warns once per session" (`rlang::warn(.frequency = "once")`) | 1 warning on the first call, 0 on the second; `conditionCall` is NULL | holds |
| "returns the table `chf_kable()` returns for the same arguments" | `identical(as.character(...))` TRUE for a named mix with `col_width_min`, `digits` and `format.args` (`1,234.6` present) and TRUE for a fully positional call | holds |
| "`font` passed when given or a global `font_set` exists; otherwise `chf_font()`" | no `font_set`: 11px, no error; `font_set = 14` in the global env: 14px; `font = 10` given: 10px; the old default raises `object 'font_set' not found` | holds |
| "`scroll` ... a scroll box on the web and none in paged print; `TRUE` in print prints a message and is ignored" | web: unset box, `FALSE` no box, `TRUE` box; paged: font 9px, no box, `TRUE` prints "no scroll box ... scroll = TRUE is ignored there", `FALSE` prints nothing | holds |
| "a caller's `scroll` stops with `formal argument "scroll" matched by multiple actual arguments`" | reproduced with `scroll = FALSE, ...`; a `scroll` formal passed on does not error | holds |
| "`fpr_table_bcfp_html()`'s pipe: 18px type and the footnotes are in the written file" | `chf_kable() |> kable_styling(font_size = 18) |> add_footnote() |> write_file()`: 18px, both notes and the footnote text present | holds |
| "`booktabs = TRUE` ... harmless" | passes through `...` to `chf_kable()` without error | holds |
| the text of the warning, "`call = NULL`" | the printed message has a second sentence: "This warning is displayed once per session." (added by rlang) | text differs from the quoted one: finding 4 |
| "`pak::pkg_deps()` ... resolved chef 0.4.0 ... lt 0.5.32" | run today on fpr's `origin/main` DESCRIPTION edited as the body says | holds |

`my_dt_table()` and `my_tab_caption()` forwarders (staticimports_23.md, extracted blocks):

| sentence | run result | verdict |
|---|---|---|
| "argument order differs; `chf_lt()`'s second argument is `caption_text`" | `dat, cols_freeze_left, page_length, col_align, font_size, style_input, ...` against `dat, caption_text, cols_freeze_left, page_length, col_align, font_size, ...` | holds |
| warns once via `nge.forwarded.my_dt_table` | 1 on the first call, 0 on the second | holds |
| `escape = FALSE` marks text columns; `escape = TRUE` dropped; a vector `escape` stops with the forwarder's message | `html_cols` is `a f` (character and factor); `TRUE` gives none; `c(1, 2)` stops with the quoted message | holds |
| headless Chrome: link column and factor column drew as links and italics | 2 anchors and 1 `<i>` (my one factor level with markup) with `escape = FALSE`; 0 and 0 without | holds |
| a table with no text column builds | `escape = FALSE` on a numeric-only frame returns a table, empty `html_cols` | holds |
| `dt-center`, `dt-left`, `dt-right` become `center`, `left`, `right`; another class stops with chef's message | `center`, `left`, `right`; `dt-center dt-nowrap` stops with "`col_align` must be "center", "left" or "right"" | holds |
| `page_length = -1` passes the row count; the pager already offers all rows | pager `2 5 10 25 50 0` for 2 rows; 0-row frame gives `1 5 10 25 50 0` | holds |
| "the pager menu reads the first page length, then 5, 10, 25, 50 and all" | default: `10 5 25 50 0`; `page_length = 25`: `25 5 10 50 0` (the page length is not repeated) | imprecise: finding 2 |
| `font_size` unset takes `chef::chf_font()`, 11px; `options(chef.font_web = 12)` changes it | 11px; 9px when given; 12px with the option | holds |
| `style_input` dropped; stray `filter` stops with chef's error naming it; `caption =` partial-matches `caption_text` | `style_input` accepted; `filter` and `rownames` stop with "`lt::lt()` does not take `filter`" (the message is chef's, `R/chf_lt.R:124`); title "Cap" | holds |
| `chef` check | with `requireNamespace` masked to FALSE both forwarders stop with the install line | holds |
| the return is an lt table | class `chf_lt`, `lt_tbl` | holds |
| `my_tab_caption()` with no tip arguments: no tip; `tip_text` only gives `tip_flag = TRUE`; `tip_flag = FALSE` with `tip_text` gives none; `tip_flag = TRUE` alone stops with chef's error | caption written with the default `my_caption`; `(#tab:tab-x)C NOTE`; `(#tab:tab-x)C`; error "`tip_flag = TRUE` adds `tip_text`, and chef supplies none ..." | holds |
| a label with `_`, `.`, `/` or a non-ASCII letter stops; a Quarto knit stops | all four stop with the label message; `quarto.version` set stops with the Quarto message; `tab-x1` passes | holds |
| "bookdown left those unnumbered or unreferenced, silently" | not re-run (needs a render); consistent with the comment in `R/chf_caption.R` | not re-derived |
| the CSV download holds the cell's HTML, tags included | not re-run (needs the browser's download blob) | not re-derived |
| the DESCRIPTION edit for staticimports (`Suggests: chef`, `Remotes:`) | staticimports `origin/ng` DESCRIPTION has `Suggests:` and no `Remotes:` | holds |

## Findings

- **[severity: fragile]** staticimports_23.md:46, :56, :86; chef_17.md:12, :15, :18; findings.md:55, :70; progress.md:24 — the counts (80 `my_dt_table(` calls, 29 `escape = FALSE`, 72 `my_tab_caption(` calls) are counts of lines of code, not of calls that run, and the bodies state only the comment and checkout exclusions. Round 3 removed commented-out lines; the same scan still counts, by classifying each matched line by its chunk header and by `md5sum`: 5 `my_dt_table(` and 4 `my_tab_caption(` calls inside `eval = FALSE` chunks (none of the 5 has `escape = FALSE`), and 8 of the 80 (4 of the 29) and 8 of the 72 inside four byte-identical copies of one scripts file shared across four repos. Runnable only: 75 calls with 29 `escape = FALSE`, and 68 captions; with one copy of the shared file: 69 calls with 26 `escape = FALSE`. 26 distinct call texts among the 80, 3 among the 72. The scans also search only `.Rmd`, `.R` and `.qmd` files and skip `_book`, `hold` and `.git` directories, which findings.md:55 partly names and the bodies do not. No qualitative statement moves; the stated headline counts are the ones that read as "calls in reports". This is the same mechanism as round 1 and round 3: the count inherits the scan's scope. Either state the scope in the two public bodies ("lines of code in `.Rmd`, `.R` and `.qmd` files outside commented lines, including chunks with `eval = FALSE` and one scripts file copied into four repos") or count what runs.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** staticimports_23.md:55 and findings.md:56 — "the pager menu reads the first page length, then 5, 10, 25, 50 and all". Run on chef 0.4.0 through the forwarder: the default gives `10 5 25 50 all`, and `page_length = 25` gives `25 5 10 50 all`: the page length is not repeated when it is one of 5, 10, 25, 50, so a reader of the sentence expects `10 5 10 25 50 all`. research/table-functions.md:30 states it correctly (`10 5 25 50 ∞`); findings.md:49 and :54 do too. Two copies of one fact disagree.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** chef_15.md:5, chef_17.md:5, chef_56.md:3 — "That issue waits for chef to go public", "It waits on chef going public ... Then run `/planning-init <this issue>`". chef went public on 2026-12-03 (chef#85 closed 2026-12-03T06:37:12Z; "public since move 9" in findings.md:6), and chef_15.md and chef_17.md tick "chef is public" (chef_15.md:19, chef_17.md:32) and lists the filed issue. The present-tense reason and the resume instruction describe the state before the work they record. The "Why" sentences of the same two bodies ("fpr is public, and a public issue ... cannot point to a private repo") are true of the policy and stay.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** fpr_143.md:36 (and staticimports_23.md:90, task_plan.md decision 1) — the body gives "the text" of the fpr forwarder's warning as one sentence and says the same text is used for all three forwarders. Run: `rlang::warn(.frequency = "once")` appends a second sentence to the printed message ("This warning is displayed once per session."), so a report sees a longer text from `fpr_kable()` than from the two staticimports forwarders, which use `warning(call. = FALSE)` and print the quoted sentence alone. The acceptance ("prints one warning naming `chef::chf_kable()`") still holds; the claim of one text does not, as written.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** research/table-functions.md:3 and :43 — the sentence round 3 changed reports the state of fpr#30, fpr#129, fpr#96 and fpr#71 as read on 2026-12-17 for #56, but the header's `Verified` list ends at "the `chf_caption()` tip 2026-12-17 (#86)" and its `Issues` list names neither #15 nor #56, so nothing dates or sources this sentence. Round 3's finding 8 had two parts; the wording was fixed and the date was not. A claim about a live source carries its read date, and the three fpr issues are open and can change.
  - **Rule:** none

- **[severity: fragile]** planning/active/review-round3.md:83 — the list of patterns used includes the name stem of one of the private repos that the same file (line 101) says are named by kind only; `gh repo view` reports that repo private. A pattern list that quotes the stem names the private repo family in a public file, which the by-kind rule for review files does not allow. Reword the pattern list to "the repo-name stems of the local repos" without quoting a stem that belongs only to a private repo (`fish_passage_`, `restoration_`, `stac_*_bc`, `water-temp` and `new_graphiti` are stems of public repos or public repos themselves, so they are not a problem).
  - **Rule:** none

All other members of the enumeration in (a) to (e) agree with their source of truth.

index, diff and changed files read from file
