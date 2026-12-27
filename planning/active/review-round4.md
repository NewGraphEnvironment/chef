# Code-check round 4 (enumeration): #118 backlog pass

## Checklist read

- `code-check.md`: the prose of every H3 under `## Mechanisms` (table rows skipped), with "A guard's scope, escape hatches, and remedies" read closely for its compression and termination paragraphs.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: their headings in the index; none names something this diff uses (the branch changes planning text only), so none was read in full.
- The candidate set (174 numbered items), the diff, `planning/backlog.md`, `planning/active/task_plan.md`, `progress.md`, `findings.md`, the three earlier round files and `review-plan.md`.

Index, diff and changed files read from file.

## Sources checked (HEAD d3dd3ef, origin/main 336852f, 2026-12-27)

- chef at HEAD: `R/chf_lt.R` (lines 31, 160-205, 236-276: every `lt_css()` rule, `chf_lt_freeze()` called for every table, `data-chf-freeze` always set), `inst/chf_lt/chf_lt.css` (no `display` or `overflow`; every rule under `.chf-frozen`), `inst/chf_lt/chf_lt.js` (lines 23, 95-97, 186, 208: k = 0 accepted, class added last), `tests/testthat/helper-render.R` (`render_bs5_page()`: bslib Bootstrap 5, no pkgdown rule), `vignettes/chef.Rmd` (one live `chf_lt()` call, line 97, default `cols_freeze_left = 3`, asserted at line 93; `library(chef)` at line 14), `NEWS.md` (opens `# chef 0.4.4`), `DESCRIPTION` (`lt (>= 1.0)`), `.github/workflows/pkgdown.yaml` and the shared workflow at `v1` (deploy step `if: inputs.deploy && github.event_name != 'pull_request'`; no artifact upload), `.github/workflows/R-CMD-check.yaml` (runs on every pull request, no paths filter).
- pkgdown 2.2.0 installed: `BS5/assets/pkgdown.scss` lines 300-303 `main table { display: block; overflow: auto; }`; `build_article()` renders through `callr::r_safe()` with no `load_all`, so the article's `library(chef)` reads the installed package.
- lt: CRAN 1.0 (`available.packages()`), installed 1.0; GitHub head `DESCRIPTION` 1.0.3, NEWS headed "CHANGES IN lt VERSION 1.1" naming CSV and RTF exports only; lt PR 81 merged 2026-12-24T21:06Z, files `inst/www/lt-export.js` and others, none of them `lt-interactive.js`; lt issue 80 (closed) reports the tags "in CSV as well"; `lt-interactive.js` `addDownload()` calls `LT.plugins.export` (lt-export.js); no commit to `lt-interactive.js` since 2026-12-19; no lt issue or PR on filters over HTML cells. No fork of lt in the organisation (404).
- Issues: #115, #116 (created 2026-12-24T02:52Z, 0 comments, bodies as quoted); #118 (no answers subsection, one in-flight comment); #120 (created 2026-12-27T15:24Z, live body read to scratch); #12, #36 (last updated 2026-12-18). The staticimports forwarder issue (open, public repo) sends `my_dt_table()` to `chf_lt()`. The knowledge-base issue closed 2026-12-24T18:32Z; its article still writes the issue column as plain text, with a comment naming #115.
- The backlog parser at HEAD: `lanes` prints nothing (rc 0); `next` prints `/planning-init #120`; `umbrellacheck 16` with #120's live body on stdin prints nothing (rc 0). The research check prints OK for every research file. Commits: `c07e7ca` is the pass commit with the stated message; the merge `94431a9` brought `.Rbuildignore`, `.gitleaks.toml`, `.pre-commit-config.yaml` and `CLAUDE.md` only. The soul coordinator gate passes a sweep plan only on 0 closures with 0 blockers, 0 forks and no open decisions; the sweep's step 8 removes the git-dir scratch files, so their absence now is expected.
- Private text: the branch's added lines and #120's body were searched for home paths, user names, host and machine names, port and tunnel forms, local env files, private repository references and tooling script file names; none found.

## Table

| n | source checked | verdict |
|---|---|---|
| 1 | open issues on 2026-12-25: #12, #36, #115, #116, #118 | held |
| 2 | #115/#116 0 comments; #12/#36 updated 2026-12-18, before the 2026-12-23 pass | held |
| 3 | pkgdown.scss:300-303; `chf_lt.css`; every `lt_css()` call in `R/chf_lt.R` | held |
| 4 | `R/chf_lt.R:173` `chf_lt_freeze()` for every table; `chf_lt.js:97,208`; `chf_lt.css` selectors | held |
| 5 | `R/chf_lt.R:31`; chef passes `filter = "auto"`, `download = list(formats = "csv")` and alters neither | held |
| 6 | CRAN `lt` 1.0 | held |
| 7 | lt head DESCRIPTION 1.0.3, NEWS 1.1; PR 81 merged 2026-12-24; issue 80 | held |
| 8 | PR 81 files (lt-export.js, not lt-interactive.js); `addDownload()` uses the export plugin; NEWS | held |
| 9 | research check output: all OK | held |
| 10 | staticimports forwarder issue (org search for `chf_lt`) | held |
| 11 | knowledge-base issue closed 2026-12-24; its article's plain issue column and comment naming #115 | held |
| 12 | no open chef PR | held |
| 13 | #118 | held |
| 14 | backlog.md:54; `lanes`, `next` | held |
| 15 | backlog.md:81; section 20 | held |
| 16 | backlog.md:82; section 21's gate | held |
| 17 | heading | not a claim |
| 18 | heading | not a claim |
| 19 | backlog.md:238 | held |
| 20 | backlog.md:240 (plan's file list) | held |
| 21 | #116 body (293 px / 129 px, narrow screen); pkgdown.scss:300 | held |
| 22 | #116 "Proposed solution" | held |
| 23 | #116 "Check the frozen columns after either" | held |
| 24 | `R/chf_lt.R:173`, `chf_lt.js:97,208` | held |
| 25 | `chf_lt.js:23` (class added only by the script) | held |
| 26 | CSS sticky positioning sticks within the nearest scrolling ancestor | held |
| 27 | plan constraint | not a claim |
| 28 | `helper-render.R:191-205` (bslib Bootstrap 5, no pkgdown stylesheet) | held |
| 29 | `NEWS.md:1` | held |
| 30 | `helper-render.R` `local_browser()` / chromote helpers exist; meetable | held |
| 31 | `vignettes/chef.Rmd:93,97`; pkgdown `build_article()` via `callr::r_safe()`; shared workflow deploy skipped on pull_request, no artifact | held (changed by rounds 2 and 3) |
| 32 | decision | not a claim |
| 33 | backlog.md:242 | held |
| 34 | heading | not a claim |
| 35 | heading | not a claim |
| 36 | backlog.md:246 | held |
| 37 | backlog.md:248 (plan's file list) | held |
| 38 | backlog.md:248 | held |
| 39 | #115 body (reprex, checklist, expression filter, CSV `1,<code>a</code>`) | held |
| 40 | #115 "It is lt's own behaviour" | held |
| 41 | lt head 1.0.3, NEWS 1.1, CRAN 1.0; PR 81; issue 80 | held |
| 42 | PR 81 files; `addDownload()` | held |
| 43 | DESCRIPTION `lt (>= 1.0)`; plan constraint | held |
| 44 | no lt fork (404); soul is the conventions repo | held |
| 45 | consequence of (a); #115 | held |
| 46 | lt head carries the CSV fix | held |
| 47 | judgement on (b) | held |
| 48 | judgement | not a claim |
| 49 | `agent-operations.md` §4 | held |
| 50 | #115 reprex; meetable under (a) and (b) | held (changed by round 2) |
| 51 | #115 reprex values `a`, `b` | held |
| 52 | backlog.md:250 | held |
| 53 | sections 20 and 21 (items 43, 44-47) | **false** |
| 54 | section 21 (item 46): lt's next release fixes the CSV with no chef change | **false** (CSV clause) |
| 55 | #120 body | held |
| 56 | backlog.md:24 | held |
| 57 | backlog.md:25 | held |
| 58 | backlog.md:54 waits `—` | held |
| 59 | heading | not a claim |
| 60 | backlog.md:81 | held |
| 61 | same as 20 | held |
| 62 | same as 21 | held |
| 63 | same as 22 | held |
| 64 | same as 23 | held |
| 65 | same as 24 | held |
| 66 | same as 25 | held |
| 67 | same as 26 | held |
| 68 | same as 27 | not a claim |
| 69 | same as 28 | held |
| 70 | same as 29 | held |
| 71 | same as 30 | held |
| 72 | same as 31 | held |
| 73 | same as 32 | not a claim |
| 74 | same as 33 | held |
| 75 | table header | not a claim |
| 76 | #116 title | held |
| 77 | heading | not a claim |
| 78 | backlog.md:82 | held |
| 79 | same as 37 | held |
| 80 | same as 38 | held |
| 81 | same as 39 | held |
| 82 | same as 40 | held |
| 83 | same as 41 | held |
| 84 | same as 42 | held |
| 85 | same as 43 | held |
| 86 | same as 44 | held |
| 87 | same as 45 | held |
| 88 | same as 46 | held |
| 89 | same as 47 | held |
| 90 | same as 48 | not a claim |
| 91 | same as 49 | held |
| 92 | same as 50 | held |
| 93 | same as 51 | held |
| 94 | same as 52 | held |
| 95 | table header | not a claim |
| 96 | #115 title | held |
| 97 | soul's coordinator gate, its sweep branch (0 closures and clean counts) | held |
| 98 | #120 created 2026-12-27T15:24Z | held |
| 99 | record | not a claim |
| 100 | #115/#116 created 2026-12-24; backlog.md:39-53 all ticked | held (changed by round 2) |
| 101 | sections 20, 21 Touches; Done-whens | held |
| 102 | shared Touches: five files | held |
| 103 | backlog.md:242 | held |
| 104 | sections 20, 21 | held |
| 105 | backlog.md:81-82 gate cells | held |
| 106 | archive of the 2026-12-23 sweep, task_plan.md:14 | held |
| 107 | `agent-operations.md` §4 | held |
| 108 | backlog.md:81 | held |
| 109 | backlog-sweep rubric: `opus` the default | held |
| 110 | findings.md measurements; #12/#36 bodies unchanged | held |
| 111 | lt head vs CRAN; lt-interactive.js unchanged | held |
| 112 | backlog diff adds no Singles change | held |
| 113 | record | held |
| 114 | #120 written in all five places | held |
| 115 | `R/chf_lt.R:173`, `chf_lt.js:97`; section 20 | held |
| 116 | sections 20, 21 Touches | held |
| 117 | backlog.md:242 and #120 Batch 20 (local build after installing the branch only; "the PR's pkgdown job publishes no page") | **false** |
| 118 | lt head DESCRIPTION, NEWS; issue 80 | held |
| 119 | backlog.md:250 | held |
| 120 | knowledge-base issue closed; article live | held |
| 121 | #120 title and head vs task_plan.md:71-79 | held (changed by rounds 2 and 3) |
| 122 | #120 body (Waits on after the split sentence); `umbrellacheck 16` clean | held (changed by rounds 2 and 3) |
| 123 | progress.md:96; step 8 removes the git-dir file | held |
| 124 | instruction | not a claim |
| 125 | merge 94431a9; progress.md:96 | held |
| 126 | progress.md:97 | held |
| 127 | #120 filed; review-plan.md present | held (changed by round 2) |
| 128 | backlog.md:54, 81, 82, 238, 246 | held |
| 129 | progress.md:98 | held |
| 130 | no closures | held |
| 131 | commit c07e7ca message | held |
| 132 | no answers file tracked | held |
| 133 | unticked plan step | not a claim |
| 134 | plan step | not a claim |
| 135 | diff touches `planning/` only | held |
| 136 | R-CMD-check.yaml runs on every pull request | held |
| 137 | unticked | not a claim |
| 138 | unticked | not a claim |
| 139 | unticked | not a claim |
| 140 | progress.md:96 (quoted output) | held |
| 141 | progress.md:97 | held |
| 142 | progress.md:98 | held |
| 143 | `lanes` rerun: nothing | held |
| 144 | `next` rerun: `/planning-init #120` | held |
| 145 | branch state | held |
| 146 | `git diff e57c6bd 336852f --stat` | held |
| 147 | the same diff: no plan file | held |
| 148 | #118 body; task_plan.md has no `## Open decisions` | held |
| 149 | findings.md `## Frozen set` | held |
| 150 | record at e57c6bd (#120 not yet filed) | held |
| 151 | backlog diff | held |
| 152 | record | held |
| 153 | record | held |
| 154 | record | held |
| 155 | #120 | held |
| 156 | backlog.md:54, 81, 82, 238, 246 | held |
| 157 | record | held |
| 158 | `lanes` rerun | held |
| 159 | record | held |
| 160 | `next` rerun | held |
| 161 | `umbrellacheck 16` rerun on the live body | held |
| 162 | no closures; no waits | held |
| 163 | review-round1.md `## Clean` | held |
| 164 | review-round2.md: 3 findings; section 21's Done-when equals the draft's (task_plan.md:101) | held |
| 165 | `vignettes/chef.Rmd:97` | held |
| 166 | task_plan.md:13, 120 | held |
| 167 | `umbrellacheck 16` | held |
| 168 | backlog.md:242, 250 | held |
| 169 | review-round3.md: 2 findings | held |
| 170 | backlog.md:242 | held |
| 171 | task_plan.md:69 | held |
| 172 | #120 updated 15:39Z | held |
| 173 | `umbrellacheck 16` | held |
| 174 | process | not a claim |

## Findings

- **[severity: fragile]** #120 body, first paragraph (items 53, 54; the same head is in task_plan.md:76, the report's draft, which is history). "If we do it" promises a reader can "filter or download a column shown as HTML by the words it shows". The batch's own text says otherwise. Under gate (a) chef leaves the filters to lt, and readers still see the tags. Under (b) only the checklist and the expression filter read the text, and "the CSV still waits on lt's next release". Under both, `DESCRIPTION` raises the floor only once that release is on CRAN. So the download half is not delivered by the move under either option, and the filter half only under (b). "If we never do … carries them into the CSV" is the same error the other way: section 21 says the CSV reads as text from lt's next release with no change in chef. `/planning-init #120` reads this head as the move's goal. A plan that takes it at its word either treats (b) as decided or puts the CSV in scope, and both contradict the gate the owner is to decide. No earlier round changed this line. It needs rewording so it holds under both options, for example: the filter box always opens on a pkgdown page; a column shown as HTML is either filtered by its words (b) or documented as a limit (a); the CSV follows lt's next release.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/active/task_plan.md:20, the "After the Plan review" bullet under "Decided at the gate" (item 117). It still says, in the present tense, that "batch 20's article check names a local `pkgdown::build_article()` or the PR's pkgdown build". Round 3 found that offer false, because the shared workflow skips its deploy on a pull request and uploads no artifact. Round 3 replaced it in backlog.md:242 and #120: the check now names only a local build after installing the branch, and says the PR's pkgdown job publishes no page. This copy was not updated. It is the same fact surviving in an unedited copy, the mechanism round 3 named. A later session reading "Decided at the gate" would take the PR's pkgdown build as an accepted check. No earlier round changed this bullet (round 2's and 3's edits to "Decided at the gate" were to the first bullet only). The fix is to reword it, or to add that round 3 dropped the PR's pkgdown build.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
