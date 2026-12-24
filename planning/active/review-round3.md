## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). The headings under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs` were read from the index only.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: index headings and first sentences only, no full section.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `planning/active/findings.md:46`: "lt's GitHub head is still its 1.0 release (2026-12-19)" is not so. The head is `9067a5c`, "start the next version" (`DESCRIPTION` 1.0.1), one commit after the release commit `5b2ce67` (tag `v1.0`). Both carry the same commit time, 2026-12-19T17:14:31Z, so the date matches the release while the commit does not. The conclusion it supports still holds: `9067a5c` touches only `DESCRIPTION` and `NEWS.md`, so no icon fix has landed. Say that lt's head is one version-bump commit past 1.0 and changes no code.
  - **Rule:** code-check.md "A proxy is not the property"

## The mechanism behind rounds 1 and 2

A description already to hand (an estimate, the issue's text, a matching date) was written down as a measurement, and what held for one member or one field was taken to hold for the rest: one escape count for five icons, one appearance for three icons, one commit time for "which commit is the head". The finding above is the only further instance I found that was not already recorded or fixed.

### Every factual claim the branch wrote, by place

Measured on a clone: lt 1.0, knitr 1.52, rmarkdown 2.32, bookdown 0.48, pandoc 3.9.0.2, headless Chrome, chef installed from the branch and from d663f92, each icon loaded as an image.

| place | claim | verdict |
|---|---|---|
| `NEWS.md` | `html_document`, `html_document2`, the installed Get started vignette now draw filter, search and download icons | supported: all load from the branch, none from the base (vignette: 1 download, 11 funnel, 11 search) |
| `NEWS.md` | before, filter and download were grey squares, the search box had no icon (round 2 rewording) | supported: screenshot and computed styles |
| `NEWS.md` | a cached chunk replays the old output | supported: base cache read back by the branch draws no icon |
| roxygen, `man/chf_lt.Rd` | stylesheet written once a document with the first interactive lt table; `lt_interactive()` first leaves icons broken | supported: lt's `knit_print.lt_tbl` source; all icons broken in that page from the branch; output holds 0 URLs |
| comment above `chf_lt_icons()` | unencoded SVG; pandoc rewrites the quotes; grey square for a button, nothing in a search box (round 2 rewording) | supported: quotes become `"\&quot;…"` in the page; column-menu button also goes grey with `hide = TRUE` |
| comment above `chf_lt_icons()` | a URL with no raw `<` is already encoded | supported for lt's five and the branch's output |
| comment in `chf_lt_icons()` | the alternation form overflows ICU's stack; stringi stops on an empty replacement; `%22` reads back as lt's SVG | supported: all three run |
| research, icons bullet | five URLs in `www/lt-interactive.css`; affects `html_document`, `html_document2`, vignette, plain `lt_interactive()`; gitbook defaults unaffected | supported |
| research, icons bullet | encoding rules, the limits, `cat(format(x))` bypass, cache replay, bare `lt::lt()` does not write the stylesheet | supported (bypass read from the code) |
| research, `Verified:` line | icons verified 2026-12-23 (#111) | supported |
| task_plan, intro | pandoc rewrites quotes; grey squares and no search icon (round 2 rewording) | supported |
| task_plan, mechanism | `%22` not `'`; `lt_css(x, path)` exists; a declaration rule travels in the JSON spec and pandoc leaves it alone; class, `lang`, `knit_meta` kept | supported: a declaration URL with raw `<` computes intact in a self-contained page |
| task_plan, mechanism | a hand-written SVG URL "often" mixes raw `<` with `%23` | design judgement, unmeasured; nothing rests on the frequency |
| task_plan, checked test item (2) | the second table "still holds `lt-wrap`" | not so (measured: it does not); already recorded in `findings.md`, not raised |
| task_plan, other checked items | tests, browser check, renders, draft issue, lint | supported: browser and knit tests fail on the base `R/chf_lt.R`; the `upstream-draft` issue is open; 0 lints |
| findings, Probes | one string, class and attributes; five URLs in the first `<style>` block; none in scripts | supported |
| findings, Probes | broken self-contained computes no icon URL; `'` and `%22` both load; no raw `%`, `#`, `'` in lt's five | supported (`'` re-run on the rendered page) |
| findings, Probes | bare table first keeps five, `lt_interactive()` first leaves none; `tagList()` errors | supported |
| findings, Probes | lt's GitHub head is its 1.0 release | **not supported** (finding above) |
| findings, Build | gate answer in #113; second output has no `lt-wrap`; pattern limits; 6 to 18 quotes each (round 1 correction) | supported: counts are 18, 18, 14, 6, 14 |
| findings, Build | branch renders load the icons; cache replay; search icon missing rather than grey | supported |
| findings, Build | lt alone: 6 icon elements, 0 computed URLs | zero URLs supported; the count of 6 not re-run (its input table is not recorded) |
| findings, Build | "Members re-check for batch 19: FREE" | not re-run |
| progress | no plan file moved; tests failed then passed; 198 tests, 1 skipped; lint 0 on main and branch | tests fail on base, 198 tests, 0 failed, 0 errors, 1 skipped and branch lint 0 confirmed; main's lint and the file-move check not re-run |

## Code

No defect found in `chf_lt_icons()`, its call in `knit_print.chf_lt()`, or the test and helper changes.
Added lines searched for home paths, host names and private repository names: none found.
