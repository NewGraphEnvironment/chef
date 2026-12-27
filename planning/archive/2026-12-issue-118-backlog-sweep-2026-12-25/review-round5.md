# Code-check round 5: #118 backlog pass, round 4's fixes (commit 4253362)

## Checklist read

- `code-check.md`: the prose of every H3 under `## Mechanisms` (table rows skipped), read closely for "A guard that fails toward pass" ("Before you believe a result"), "A guard's scope, escape hatches, and remedies" (compression both ways, termination by enumeration) and "One fact derived twice".
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: headings in the index only; the change is planning text and an issue body, so none applies.
- The diff, `planning/backlog.md` (the `## Order` rows 20 and 21, sections 20 and 21), `planning/active/task_plan.md` (head, "Decided at the gate", the umbrella section and its draft), `progress.md`, `review-round4.md` (sources, table and findings), #120's live body, #115 and #116, `R/chf_lt.R`, `DESCRIPTION`, `.github/workflows/pkgdown.yaml`.

Index, diff and changed files read from file.

## Sources checked (HEAD 4253362, origin/main 336852f, 2026-12-27)

- #120's live body equals the scratch copy byte for byte. Its two batch sections' prose lines and both Touches lines equal sections 20 and 21 of `planning/backlog.md` byte for byte; both Done-whens are present; the why-here lines equal the `## Order` rows 20 and 21; `**Waits on:** no other move` matches the Moves row and both Order rows (`—`).
- `R/chf_lt.R`: documents `lt::lt_html()` (lines 31, 93, 129), passes `filter = "auto"` and `download = list(formats = "csv")` and touches neither; nothing in its documentation names the filter or CSV reading the HTML source. `DESCRIPTION`: `lt (>= 1.0)`. lt on CRAN: 1.0 (crandb, read now). No fork of lt in the organisation (404). `pkgdown.yaml`: runs on `pull_request`, and flows deploys on every event but a pull request.
- #115 and #116 bodies as quoted in section 20 and 21.

## The head of #120, under each gate option

- "can open a column's filter on a pkgdown page however few rows are left": batch 20, no gate, its Done-when covers no row left, wide and narrow, frozen and not. Holds under (a) and (b).
- "settled by the gate in batch 21: either chef's script makes its filter's checklist and expression filter read the words it shows [(b)], or `chf_lt()`'s documentation names what lt's filters still read from the source [(a)]": matches section 21's gate and Done-when for each option. Holds.
- "its CSV reads as text once lt's next release reaches CRAN and chef requires it, under either choice": true. lt's export fix is on lt's development version only; CRAN holds 1.0; section 21 raises chef's floor only once that release is on CRAN. Section 21 says "from lt's next release" without "and chef requires it"; the head's added condition is sufficient, not contrary, and section 21's Touches carries the floor raise, so a plan reading it is pointed at what the section already says. Held.
- "If we never do": the filter box is cut off on a pkgdown page (#116, true while nothing changes chef's stylesheet); a column shown as HTML lists and matches its tags in the filter (true today; lt's pending change is to its export script, not its filters); chef's documentation says nothing of it (checked in `R/chf_lt.R`). It no longer claims the CSV carries tags, which lt's next release changes with no chef work. Says only what holds if move 16 is never built. Held.

## task_plan.md

- "After the Plan review" bullet: "(since code-check round 3, a local build after installing the branch alone: the PR's pkgdown job publishes no page)" matches section 20 and #120's batch 20. Held.
- The umbrella paragraph's round 4 sentence: the head's If-we-do-it line (the one line holding both halves) was reworded on #120, and its stated reason holds. The draft body below it keeps the old line, which the paragraph names as history. Held.

## Findings

- **[severity: fragile]** planning/active/progress.md:101 — the round 4 counts are wrong. It says "174 sentences ... 140 held, 32 not claims, 3 false". `review-round4.md`'s table has 174 numbered rows: 149 held (143 plain, 3 "changed by round 2", 3 "changed by rounds 2 and 3"), 22 "not a claim", 3 false (rows 53, 54, 117). The written counts also add to 175, not 174. The 3-false and 2-findings figures are right. Fix: "149 held, 22 not claims, 3 false".
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/active/review-round4.md:18 against :120 — the private-text line says the branch's added lines were searched for tooling script file names, among other kinds, and none were found. Row 97 of the same file's table (line 120) writes a soul script's file name in a code span. It is not the backlog parser, and the repo's archives already name such scripts, so this is not a new leak class. But the record says the search came back empty when its own file holds a hit, so a later session would take that search as a negative result that was never checked. Fix: reword row 97 to describe the script ("soul's coordinator gate"), which makes line 18 true.
  - **Rule:** code-check.md "A guard that fails toward pass" ("Before you believe a result")

## Private text

Round 4's added lines and #120's live body were searched for home paths, user and login names, machine and host names, port and tunnel forms, local env files, private repository names and `owner/repo#N` references, and `.sh`/`.py` file names. The only hit is the script file name in finding 2.
