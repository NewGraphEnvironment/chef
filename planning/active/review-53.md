# Plan review for #53 (Plan agent, spawned 2026-11-21T08:00Z, returned after Phases 1-3 had landed)

Each finding below was probed before it was folded in or declined.

| finding | verdict | action |
|---|---|---|
| B1 pkgdown replaces `html_vignette2` unless `pkgdown: as_is: true`, so the site numbers nothing | **Confirmed**: in a scratch `build_site()`, `chef.html` had 0 "Table N:" | Added `as_is: true`; the rebuild shows Tables 1-2 and Figures 1-2. Phase 5's site check now includes the numbering |
| B2 PSCIS is "Access Only" in the catalogue, and the site publishes all 120 rows | **Confirmed** (`package_search`); filed #58 | Owner, 2026-11-21: keep PSCIS, no NOTICE. The article no longer claims OGL |
| O1 fixes after the phone review never reach the site before the merge | Agreed | `/code-check branch` runs before the push; the trigger comes out last; the post-merge `scaffold` deploy is the check of the final text |
| O2 settle what goes public before the first push | Agreed | B2 and A3 settled before Phase 5 |
| G1 the README's `chf_kable()` example sits in an empty 500 px scroll box | Agreed | A few rows with `scroll = FALSE` |
| G2 README: caption and alt text, what a run needs, a pin line and NEWS link, data, citation, check badge | Partly | Caption, alt text, needs (Chrome and pagedown >= 0.21 for the paged PDF), pin line, NEWS link and a data line taken. No check badge: main has no runs. No Citation section: there is no `CITATION.cff` yet (CLAUDE.md) |
| G3 the missing-row check matches substrings | **Confirmed** | Uses the helper's word-level `ids_missing()` |
| G4 writing.md wants `citation()` and a References list | Declined | Linked at first mention, as the approved plan says; chef has no `inst/CITATION` yet |
| G5 the Pages call lacks its source | Agreed | The full form, as in `dev/dev.R` |
| G6 favicons are not committed | Declined | `build_favicons()` sends the logo to an outside service. CI builds them in its own checkout, and local builds here run in a scratch copy |
| G7 `.Rbuildignore` lacks `^doc$` and `^Meta$` | Agreed | Added, with `^README\.Rmd$` |
| G8 article: "first column frozen" is wrong (the default is 3); two images under one caption; two chunk labels for one table; unchecked 2 pages, 9 and 11; "every row whole" | **Confirmed** | Fixed. The captions were already split. One chunk with if/else teaches the switch. `stopifnot()` checks the figure count and the 9 and 11 font sizes |
| A1 `workflow_dispatch` detail | Agreed, conclusion unchanged | — |
| A2 github.io redirects to www | **Confirmed** (`curl -I` on cd: 301) | `url:`, DESCRIPTION and CLAUDE.md use https://www.newgraphenvironment.com/chef/, as drift does |
| A3 site links into the private repo 404 for readers until the flip | Accepted | Within the gate decision (text written as if public); named in the PR |
| A4 the dirty-tree check ignores untracked files | Minor, kept | — |
| AC2 the README order follows readme.md, not #44's list | Noted for the PR | — |

Found while probing B1: under Bootstrap 5 the kable's caption prints below the table, out of sight in the scroll box. Filed #60; the article sets `caption-side: top` until chef's stylesheet does.
