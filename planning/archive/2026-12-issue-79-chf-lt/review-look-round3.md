# Code check, look change (013b414, 8b73223, f241e43), round 3: the enumeration

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped. Read in full: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; Restore the bug and prove the guard fires; One fact derived twice. Opening paragraphs only: A fix lands in one of two callers that share a harness; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently. Rules that stand alone: none applied; 0 read.
- code-check-r.md: "Shiny serves a dependency's whole `src`" (the dependency now goes on every table; `src` is unchanged) and "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`" (probes used chromote). The rest, about 130 headings, were not read: no index line names a tool or shape this diff uses.
- code-check-shell.md, code-check-spatial.md: no heading names a tool or shape this diff uses; 0 read.

## How the rows were settled

chef was installed at f241e43 (and at 8b73223 for the mutation check) into a scratch library from a detached worktree, which was removed afterwards. Each page was an `html_document` with `chf_lt(read_pscis()[1:40, ])` and one page CSS, read in headless Chrome after `chf-frozen` was set. Hover used CDP `Input.dispatchMouseEvent`. lt's own look came from a page built with `lt::lt() |> lt::lt_interactive()` and no chef.

| page | rows 0 / 1 (frozen cell 0 the same) | header bg / label colour | borders | verdict |
|---|---|---|---|---|
| none (white) | shade `0.96` / white; hover `0.904` on either row | white / dark | `currentColor` at 18% | odd and hover win over the base rule, in that order |
| `tbody tr {rgb(40,40,40)}` | 40 / 40; hover stays 40 | white | light at 18% | the page wins over the shade and the hover |
| `tbody tr:nth-child(odd) {…}` | page / white; hover on row 0 stays the page's | — | — | the page wins |
| `tr:nth-child(even) {…}` | shade / page | — | — | the page wins on even rows; chef shades odd rows |
| `td {rgb(0,128,0)}` | frozen and plain cells green | — | — | a cell colour wins over the inherit rule |
| `td {border-bottom: 3px red}` | — | — | chef's 1px rule | chef wins (the row's "accepted") |
| `lt_style(rows = 1:2, bg =)` | magenta / magenta (inline on `tr`) | — | — | lt's row colour wins |
| `lt_color()` | inline cell colours | — | — | lt's cell colour wins |
| dark body, light text | shades lighter than 34; hover lighter still | 34 / light | light at 18% | the shades follow the page; the header beats lt's `Canvas` |
| `thead {navy; color: white}` | — | white / white | — | chef's (0,3,2) wins over the page's `thead` (0,0,1). lt alone (0,1,1) wins over it the same way, so nothing new |
| dark page, `.lt-table tbody {white; color: black}` | shade / white | **white / rgb(238,238,238)** | — | see the finding below; lt alone gives rgb(18,18,18) / rgb(238,238,238) |
| `cols_freeze_left = 0` | shaded / white; no `.chf-frz` cell | white | ruled | the script runs, as the diff intends |

The specificities in the table were worked by hand from the selectors as emitted. Nesting puts `:scope` (0,1,0) in front of every `lt_css()` rule, and lt.css is unscoped and nested under `.lt-table`. So the cell rule is (0,2,3) against lt's `.lt-table tbody :not(:last-child) :is(td, th)` at (0,2,2), and the header rule is (0,3,2) against lt's `.lt-table thead` at (0,1,1). Both are right.

The bold-label row is wrong on paper: `thead tr:last-child th` is (0,1,3), and (0,2,3) with the scope, not "(0,1,2)+scope". Its claim, that it wins over lt's `.lt-table th` (0,1,1), still holds: the label row reads `font-weight: 700`. `thead tr:last-child` is the label row, since a probe found two header rows with the labels last.

## Findings

- **[severity: bug]** inst/chf_lt/chf_lt.css:44-46 and inst/chf_lt/chf_lt.js:148. chef's header takes the colour of the table's body, not the colour behind the header, so on some pages it can no longer be read. The header rule paints `thead` with `var(--chf-bg)`, and `updateBg()` measures `--chf-bg` from `tbl.tBodies[0]` up. A colour the page gives the body alone therefore lands on the header too. The footer avoids the same thing with its own `--chf-bg-foot`, measured from `tFoot` up. Measured at f241e43:
  - Dark page (`color-scheme: dark`, body rgb(34,34,34) with light text) with `.lt-table tbody { background: white; color: black }`. chef's header reads background `rgb(255, 255, 255)` under labels of `rgb(238, 238, 238)`, about 1.1:1, so the labels are invisible. The footer correctly reads `rgb(34, 34, 34)`. lt alone on the same page gives a header of `rgb(18, 18, 18)` (`Canvas`) under the same light labels, which is readable, and so did chef before 013b414. The header was meant to fix exactly this case, a header bar of the other colour from the page, and here it causes it.
  - White page with `.lt-table tbody { background: rgb(230,240,255) }`, the existing "a colour on the body" sub-test. chef's header reads `rgb(230, 240, 255)`; lt alone gives white. Harmless here, but it shows the header is not "the colour behind the table" that the CSS comment at :39-42 and the enumeration's footnote describe.

  The measurement needs its own source. Measuring from `thead` up would be circular, because chef's own rule paints `thead` opaque. Measuring from the table up (`behind(tbl)`, as a `--chf-bg-head`) skips both the body and the header.
  - **Rule:** none

- **[severity: fragile]** tests/testthat/test-chf_lt.R:137. In `expect_false(any(grepl("nth-child(odd)|:hover", r)))` the pattern is a regex, so `(odd)` is a group: the alternative matches the text `nth-childodd` and can never match a rule. Restoring 8b73223, whose rules carry both shades inside lt's scope, keeps this assertion red only through `:hover`. At 8b73223, `grepl("nth-child(odd)", r)` is FALSE on every rule while the rule `… tr:nth-child(odd) { background-color: … }` is present. So putting back only the odd-row shade in `lt_css()` passes this check. The offline suite has no other check for it. Only the chromote sub-test catches it: the dark-row page added at :539-551 does go red at 8b73223, with rows 0 and 2 reading `color(srgb 0.996667 …)` against the expected `rgb(40, 40, 40)`, and that sub-test skips without Chrome. `fixed = TRUE` cannot take an alternation, so the two literals need separate checks.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

## f241e43 as a fix

- The shades now lose to every page and lt row colour measured above, light and dark, and the hover follows the same order. Round 2's bug is fixed.
- The added absolute checks, put back against their defects:
  - The dark-row check (:539-551) goes red at 8b73223, as measured.
  - "a colour on the table" (row 1 reads `rgb(200, 200, 200)`) and "a colour on the body" (`rgb(230, 240, 255)`) read a frozen cell's inherited row colour. They go red under round 2's `behind(wrap)` mutation, which gives white.
  - The footer check (`rgb(255, 255, 255)`) catches a footer coloured from `--chf-bg`. It cannot catch `behind(wrap)`, which also gives white on this page, but it was not written for that.
  - The odd/hover grep is the finding above.
- No private reference was added to tracked files.

## Does the enumeration stand?

**Completeness: it stands.** No rule or colour is missing. Every rule chef writes that colours or rules a cell has a row:
- in `R/chf_lt.R`: the bold labels, the cell borders and `:first-child`, and the sticky, `left` and z-index rules;
- in `inst/chf_lt/chf_lt.css`: the base `tbody`/`tfoot` row colours, the odd and hover shades, the `thead > tr` inherit, the frozen-cell inherit and the `thead` background;
- in `chf_lt.js`: only `--chf-bg`, `--chf-bg-foot`, `--chf-left-j`, `chf-frz`, `chf-frz-g`, `data-chf-col` and `chf-frozen`, which the footnote covers.

`font-size` and the menus' z-index colour nothing.

**Truth: it stands, with two corrections.**
- Every win and lose claim held in Chrome against lt.css, the page rules listed, `lt_style()` and `lt_color()`, on light and dark pages, and with lt alone (no chef rule applies there).
- The bold row's specificity is misstated: it is (0,1,3), and (0,2,3) with the scope. The outcome does not change.
- The header row is accurate as written ("`var(--chf-bg)`"), but the design it records carries the bug above: `--chf-bg` is the body's colour, not the colour behind the header.

The enumeration closes the review except for that one row's measurement.

index, diff and changed files read from file
