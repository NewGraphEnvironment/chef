## Checklist read

- code-check.md: the prose (table rows skipped) of the Mechanisms H3s "A proxy is not the property" (first part), "One fact derived twice" (first part), "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" (headed, not read in full) and "Documentation Staleness". Not read in full: the other Mechanisms H3s and every other "Rules that stand alone" and "Security" heading (about 40 headings; none matches the diff's subject).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index only; no heading applies, and the R subjects (`rlang::warn(.frequency=)`, `do.call` over `...`, `lt::lt_html`, `knitr::opts_knit`) were run in rounds 1 and 2 and re-checked here only where a claim could be tested without rendering.
- Run, not read, in this round: `scan2_x.R` and `scan_cap_x.R` unchanged (both reproduce 92 / 50 / 39 / 1 / 67 / 39 / 2 / 1 and 73 / 35 / 0), then a copy of each that skips a line whose text before the match starts with `#` (the finding below); `pagedown::html_letter()$knitr$opts_knit` (`is.paged.js` TRUE); `chf_output()` and `chf_kable(scroll = TRUE)` under `is.paged.js = TRUE` on chef 0.4.0 (scratch library); the five live issue bodies against the snapshots (identical); `gh` for every issue and PR number cited (state, title, merge time of #93, release time of v0.4.0); fpr `origin/main` `R/fpr_kable.R`, `R/tables.R`, `R/fpr_table_cv_summary_memo.R`, `inst/staticexports/`, DESCRIPTION; staticimports `origin/ng` `ng_reporting.R`, DESCRIPTION.
- Not done: no document rendered, nothing timed, no edit to the repo, the library or the filed issues.

## Enumeration

### (a) Versions, states and chef defaults (source: git tags and `git show <ref>:DESCRIPTION`; `gh`; `R/` at 3bdbfde, origin/main has not moved)

Source of truth: `v0.4.0` is c3961ef, DESCRIPTION 0.4.0 there and at 09c1789; 9b00b56 is 0.3.1. PR 93 merged 2026-12-17T15:03:27Z, release v0.4.0 published 15:06:04Z. `R/chf_caption.R`: `tip_flag = FALSE`, `tip_text = NULL`, `tip_flag = TRUE` alone stops with the quoted message. `R/chf_font.R`: 9 paged, 11 otherwise. `R/chf_kable.R`: `scroll = NULL`, `font = chf_font()`. `R/chf_lt.R`: argument order `dat, caption_text, cols_freeze_left, page_length, col_align, font_size`.

| member | verdict |
|---|---|
| fpr_143.md:5 "Checked against chef 0.3.1, and again on 0.4.0" | consistent |
| fpr_143.md:31 type size 11 web / 9 paged | consistent (`chf_font()`) |
| fpr_143.md:32 `scroll` default NULL; `scroll = TRUE` in print prints a message and is ignored | consistent; re-ran under `is.paged.js` on 0.4.0 |
| fpr_143.md:51 pak resolved chef 0.4.0 and lt 0.5.32 (checked 2026-12-17) | consistent, date-qualified |
| fpr_143.md:57 memos knit with `pagedown::html_letter`, a paged.js format | consistent (`html_letter()` sets `is.paged.js`); not derivable from fpr, comes from a report |
| fpr_143.md:75, chef_15.md:12 #71 "now tracked in chef#12" | consistent (chef#12 open, its body says so) |
| chef_15.md:14, chef_17.md:28 "checked against 0.3.1 and re-run on 0.4.0" | consistent |
| chef_17.md:19 "chef 0.4.0 (#93, for #81 and #86) adds no tip by default and supplies no tip text" | consistent (#93 closes #86, #81, #82, #84) |
| chef_17.md:33 "`chf_caption()` (#9) is merged" | consistent (#9 closed) |
| chef_17.md:11, staticimports_23.md:45 `chf_lt()` argument order | consistent |
| chef_17.md:17, staticimports_23.md:49 `chf_lt()` takes `chf_font()`, 11px on the web, `options(chef.font_web = )` | consistent |
| staticimports_23.md:7 "run against 0.3.1 and re-run against 0.4.0 the same day (forwarders, browser check, gitbook and paged renders, once-per-chapter warning)" | the behaviours hold; the record cannot show it: the newest file in the probe directories for the browser check, the CSV blob and the paged build is older than the 0.4.0 install in the scratch library (08:15), and round 2 re-ran the browser check, one gitbook render and the warn-once count itself. The paged path I re-checked without rendering (above). Not a finding; cannot re-derive from artifacts |
| staticimports_23.md:82 captions numbered in `html_document2`, `gitbook`, `html_paged` | undated as to chef version; the 0.4.0 evidence on disk is one `html_document2` render and one two-chapter gitbook render. Same limit as the row above |
| staticimports_23.md:84 "Since chef 0.4.0 that is no tip" | consistent |
| findings.md:5, task_plan.md:3 "v0.3.1 when drafted, 0.4.0 since 2026-12-17" | consistent (round 2's fix landed in both) |
| findings.md:13, :62, :66, task_plan.md decision 9 PR #93 merged / released | consistent |
| findings.md:27, :42, :66 "0.3.1 at 9b00b56", "0.4.0 (09c1789)" | consistent |
| findings.md:6 "public since move 9" | consistent (backlog row 9 is #85, go public, done) |
| research/table-functions.md:43 and the tip bullet | consistent with `R/chf_caption.R` (not changed by this branch except line 43) |
| review-plan.md:14 "the issues do not assert chef's tip default, which an open PR changes" | stale on both counts: PR 93 merged, and the filed issues now assert the 0.4.0 default. See finding 3 |
| progress.md:10 "probed chef 0.3.1" (Phase 1 entry) | historical and dated by its heading; no later line says it was re-run (findings.md:66 does) |
| chef_56.md:3 "Then run `/planning-init`", "waits on chef going public" | instruction left in a body whose work is done; not wrong as history |

### (b) Numbers that count something

Source: the two scans, re-run, then re-run on live lines only (a line starting with `#` before the match is skipped).

| member | as written | scan as written | scan on live lines | verdict |
|---|---|---|---|---|
| `my_dt_table(` calls | 92 (staticimports_23.md:46, :56; chef_17.md:12, :15; findings.md:55, :67) | 92 | **80** | disagrees: 12 matches are commented-out lines |
| files with a call | 50 (findings.md:55, :67) | 50 | **48** | disagrees |
| `escape = FALSE` | 39 (staticimports_23.md:46, chef_17.md:12, findings.md:55, :67) | 39 | **29** | disagrees: 10 of the 39 are commented-out lines |
| `escape = TRUE` | 1 | 1 | 1 | consistent |
| `cols_freeze_left` | 67 | 67 | 67 | consistent |
| `page_length` | 39 | 39 | **38** | disagrees (one commented-out call) |
| `font_size` | 2 | 2 | 2 | consistent |
| none pass `col_align`, `style_input`, `caption`, `filter`, `options`, `rownames`, `extensions`, `buttons` | 0 each | 0 | 0 | consistent |
| `page_length = -1` | none | 0 | 0 | consistent |
| piped into `DT::` | 1, in a package README | 1 | 1 | consistent |
| "about 14 are not in a report" | about 14 | 14 | 14 | consistent (the 12 commented lines are all in reports) |
| `my_tab_caption(` calls | 73 (staticimports_23.md:86, chef_17.md:18, findings.md:67, progress.md:24) | 73 | **72** | disagrees: one of the 73 is a commented-out line |
| files with a caption call | 35 | 35 | **34** | disagrees (that file holds only the commented line) |
| labels outside ASCII letters, digits, `-` | 0 | 0 | 0 | consistent |
| `.qmd` files among caption calls | 0 | 0 | 0 | consistent |
| "the earlier 104, 44, 72, 41, 79 and 46 are replaced" (findings.md:67) | n/a | n/a | n/a | consistent as a statement about round 1; now incomplete |
| fpr_kable callers: memo 1, tables.R 3 (findings.md:11) | 1 + 3 | 1 + 3 | n/a | consistent (`R/tables.R` lines 244, 289, 316; memo line 27) |
| "fpr#141 ... fpr imports rlang, not lifecycle" | n/a | n/a | n/a | consistent (DESCRIPTION; fpr#141 body names `lifecycle::deprecate_warn()`) |
| "one warning in each of two chapters", "pager 5 10 25 50 All" (old copy) | n/a | n/a | n/a | consistent with round 2's run and the old `lengthMenu` |
| every `#N` / `owner/repo#N` cited (20) | titles and states | `gh` | `gh` | consistent |
| "pak resolved ... in one `Remotes:` line" | n/a | n/a | n/a | not re-derived (dry run in an earlier round) |

### (c) Copies of a fact the fixes changed

| fact | copies | verdict |
|---|---|---|
| population label for the scan | staticimports_23.md:46 and :86 "repos on one machine that call it (reports, package READMEs and blog posts)"; chef_17.md:12; findings.md:55 (opens "Report repos on this machine", then qualifies); task_plan.md Phase 1 box "repos on this machine that call them (reports, package READMEs and posts)"; progress.md:10 "local report repos"; progress.md:24 "the local report repos" | progress.md:10 and :24 and the opening words of findings.md:55 still carry the label round 2 corrected elsewhere. Finding 4 |
| `Imports` / `Remotes` instruction | fpr_143.md:42-49 and chef_15.md:15, task_plan.md decision 3 (existing `Remotes:`); staticimports_23.md:94-98 (a report's `Remotes:` shown as a new field) | the fix reached fpr and chef, not staticimports. 19 of the 19 report-style repos with a DESCRIPTION here already have `Remotes:`. Finding 2 |
| tip default | staticimports_23.md:84, chef_17.md:19, findings.md:13/:62/:66, task_plan.md decision 9, research tip bullet, review-plan.md:14 | all say 0.4.0 except review-plan.md:14. Finding 3 |
| fpr#30 closes, fpr#129 refs, fpr#96 may close, #71 to chef#12 | fpr_143.md:72-75, chef_15.md:11-12, chef_56.md:16, findings.md:33, task_plan.md decisions 4 and 5, progress.md Phase 2, research/table-functions.md:43 | consistent in status. The research sentence's parenthetical "chef's `chf_font()` in place of `font_set`" is the one place that does not say the forwarder still reads a global `font_set` (finding 6) |
| which fpr callers move | fpr_143.md:55-60 (memo, fish site, fish density, bcfp via `...`), findings.md:11 and :69, task_plan.md decision 5 | decision 5 lists memo and the two fish functions and says "four things the issue states" but omits the type-size rule and `fpr_table_bcfp()`; fpr_143.md:59 says "each of these functions" gets `font` from `font_set` today, which the memo function does not (it passes its own `font = 11`). Finding 5 |
| what a caller's `font` does | fpr_143.md:31 (forwarder), :59 (internal callers), :67 (test list: density, site, bcfp), findings.md:69, task_plan.md decision 4 | forwarder rule consistent in all; internal-callers rule in two of the four places |
| the tip rule `tip_text` only gives `tip_flag = TRUE` | chef_17.md:19 and snippet, staticimports_23.md:84 and snippet | consistent |
| Imports line shown beside the Remotes block | fpr_143.md:45 shows `Imports: chef` as a new line; fpr's `Imports:` is an existing 34-entry field | see finding 2 |
| `inst/staticexports/fpr_kable.R` | in fpr, byte-identical to `R/fpr_kable.R`; named in no body, no plan file | finding 7 |

### (d) Private-reference scan

Patterns used (extended regex, case sensitive, run per file with `grep -c`, then `-o` for the hits): local absolute paths (a user home directory, the local checkout root, the session scratch and temp roots), person and account names, email addresses, the names of private repos and of the convention and skill names they carry (including `planning-init`, `gh-pr-`, `backlog-sweep`, `code-check`, `agent-operations`, `<workflow>`, `PWF`), host and tunnel words, credential words, report-title place names (14), and the repo-name stems of the local report repos (`fish_passage_`, `_reporting`, `restoration_`, `stac_*_bc`, `water-temp`, `new_graphiti`, `proposal_`).

| file | lines hit | what the hits are | verdict |
|---|---|---|---|
| fpr_143.md | 0 | n/a | clean |
| chef_15.md | 0 | n/a | clean |
| staticimports_23.md | 1 | `ng_reporting.R`, a public staticimports file | clean |
| chef_17.md | 1 | the same file name | clean |
| chef_56.md | 2 | `/planning-init`, `/backlog-sweep`, `planning/backlog.md`: chef's own workflow in chef's own issue | public repo's own text; accepted as chef's CLAUDE.md names the same skills |
| research/table-functions.md | 0 | n/a | clean |
| review-plan.md | 0 | n/a | clean |
| task_plan.md | 4 | `PWF`, `/gh-pr-merge`, `client` (in "no private repo, host, report or client name"), `ng_reporting.R` | clean |
| findings.md | 5 | `scratchpad` (generic word, no path), `/code-check`, `ng_reporting.R`, the local checkout root once (line 55) | one hit: finding 6 |
| progress.md | 6 | `PWF`, skill names, `<workflow>` (line 5), `client` | one hit: finding 6 (line 5) |
| review-round1.md | 10 | `code-check` in headings, the local checkout root once (line 10), `<workflow>` once (line 22) | finding 6 |
| review-round2.md | 9 | `code-check`, the local checkout root once (line 12), the names of three public repos (line 12), `<workflow>` (line 10), `client` | finding 6; the three repo names are public (visibility checked with `gh`), the two private templates are described but not named |
| the five live issue bodies | see above | no path, person, host, private repo or place name | clean |

Hit counts are by line. No email address, home-directory path, account name or credential word in any file. The two repo types described in round 2's text as "a proposal template" and "the report template repo" are private; they are not named.

## Findings

- **[severity: bug]** staticimports_23.md:46, :56, :86; chef_17.md:12, :15, :18; findings.md:55, :67; progress.md:24 — every count that rests on the two scans counts lines that are comments, and the five filed public bodies and three plan lines state the larger numbers as calls. Both scans match the text `my_dt_table(` / `my_tab_caption(` and parse a call from it, with no check that the line is code. 12 of the 92 `my_dt_table(` matches sit on lines whose first non-blank character is `#`: ten are `escape = FALSE` calls in a scripts file that five report repos share (two lines each), one is `page_length = 5`, one is a bare `my_dt_table()`. 1 of the 73 `my_tab_caption(` matches is `# my_tab_caption()`. Re-run on live lines only: 80 calls in 48 files (29 `escape = FALSE`, 1 `escape = TRUE`, 67 `cols_freeze_left`, 38 `page_length`, 2 `font_size`, 1 piped into `DT::`, none of the other arguments; "about 14 not in a report" unchanged), and 72 `my_tab_caption(` calls in 34 files (labels all ASCII letters, digits and `-`, none in a `.qmd`). Wrong in the filed text: "39 of the 92", "one of the 92" (the one stays; the denominator moves), "73". The qualitative statements hold, but these are the same kind of number rounds 1 and 2 corrected, and the scan "counted chef's worktrees" and "counted a second worktree" repeat as "counts commented-out lines". A commented call is also evidence about nothing the issue claims (the forwarder never sees it). Both filed issues need an edit, and findings.md:67 needs the new line beside the old.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** staticimports_23.md:94-98 (and chef_17.md:27, which says "a `Remotes:` pin") — the block `Remotes: NewGraphEnvironment/chef` is given as what "the report's `DESCRIPTION`" gets. Round 2 found this for fpr (a second `Remotes:` field) and the fix reached fpr_143.md:42-49, chef_15.md:15 and task_plan.md decision 3, not this copy. Measured: every one of the 19 report-style repos on this machine that has a DESCRIPTION already has a `Remotes:` field, so a report that follows the block gets a duplicate field. The staticimports DESCRIPTION has no `Remotes:` today, so that half of line 100 is right. Separately, fpr_143.md:45 shows `Imports: chef` as a line of its own beside a `Remotes:` block that shows the whole resulting field; fpr's `Imports:` is an existing multi-line field, so the two lines are presented differently and the first reads as a new field.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/active/review-plan.md:14 — "the issues do not assert chef's tip default, which an open PR changes (decision 9)". PR 93 merged at 15:03:27Z and chef 0.4.0 was released; the filed issues now state the 0.4.0 tip default (staticimports_23.md:84, chef_17.md:19), which is what decision 9 became. review-plan.md has a "Corrections after Phase 1" section that corrects two other lines of this file and not this one, so the review file still contradicts the plan and the bodies it reviews. The plan's own statement of the tip default (task_plan.md decision 9) is correct.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** progress.md:10 and :24, findings.md:55 (opening words) — "local report repos" and "Report repos on this machine" still label the scan population that round 2 corrected to "repos on this machine that call them (reports, package READMEs and blog posts)" in the issue bodies and task_plan.md. progress.md is the file a reader opens to learn what was scanned; it still says reports, and findings.md:55 corrects itself two clauses later but its first words are the old label. The population is the same one the filed bodies describe, so three places name it two ways.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** fpr_143.md:59 and task_plan.md decision 5 — fpr_143.md:59 says "each of these functions gets `font` today from `fpr_kable()`'s `font = font_set` default", under a list that starts with `fpr_table_cv_summary_memo()`. That function passes `font = font` with its own default of 11, so it never reads `font_set`; only the fish site, fish density and `fpr_table_bcfp()` calls do (the test list at :67 names exactly those three). Round 2 checked this correctly in its own run and the issue does not say it. task_plan.md decision 5 says "four things the issue states" and lists the memo `booktabs`, the HTML point, the `scroll` formal and fpr#96, which are not the issue's four bullets (the issue's are memo, `scroll`, type size, `fpr_table_bcfp()`), and omits the type-size rule that round 1 added to the issue and findings.md:69. A reader of the plan alone would not learn that the internal callers keep `font_set`.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** findings.md:55, review-round1.md:10, review-round2.md:12, progress.md:5, review-round1.md:22, review-round2.md:10 — the committed public text names the local checkout root path (findings.md:55, review-round1.md:10, review-round2.md:12), and refers to a private workflow (progress.md:5 as "a session-flow phrase", review-round1.md:22 and review-round2.md:10 as a "session" block). Neither is a private repo's file or script, but both are on the list of local-path and private-convention references this branch's rule keeps out; round 1 removed the other instances and these were left. The three repo names in review-round2.md:12 are public repos and fine.
  - **Rule:** none

- **[severity: fragile]** fpr_143.md (whole body) and chef_15.md:13 — fpr has a second copy of the function it makes a forwarder: `inst/staticexports/fpr_kable.R`, byte-identical to `R/fpr_kable.R` (checked with a diff against `origin/main`), the file fpr's `staticimports` setup exposes for copying into other code. The issue's acceptance ("a call to `fpr_kable()` in a report runs through unchanged, prints one warning") covers the exported function; a report or package that copied the static export keeps the old body and never warns. Neither body, the plan nor the findings names the file, so the plan cannot say whether it is in or out of the PR. Four older report repos on this machine also define their own `fpr_kable` in a functions file (another copy the issue cannot reach, not for the issue to fix).
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** research/table-functions.md:43 — the sentence this branch changed says the move "refs fpr#129 (only its `fpr_kable()` part, and chef's `chf_font()` in place of `font_set`)". The filed fpr issue says the forwarder reads a global `font_set` when one exists and leaves `chf_font()` otherwise, and says so as a difference from what fpr#129 proposes; "in place of" reads as `font_set` no longer being read. The file's header date (2026-12-01, with later dates for the tip) does not date this sentence's reads of fpr's issues (2026-12-17), though the planning convention is that a claim about a live source carries its read date.
  - **Rule:** none

index, diff and changed files read from file
