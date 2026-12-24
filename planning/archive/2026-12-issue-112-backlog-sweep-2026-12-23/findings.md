# Findings — Backlog sweep 2026-12-23 (#112)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

Comments: one, the dispatch claim. Nothing the owner said on an earlier report is open: the last sweep's plan took its answers in.

## Frozen set

#12
#36
#111
#112

## Measurements (2026-12-23, against `origin/main` at 469304e)

- Step 0: `NewGraphEnvironment/chef` is public; `planning/backlog.md` exists, moves 1 to 14 all ticked.
- Step 1: the research check flags no file. 4 open issues; unplaced: #111 and the sweep's own #112.
- #111 (filed 2026-12-22, no comments): installed lt 1.0, chef 0.4.3, pandoc 3.9.0.2 (the versions the issue names). `knitr::knit_print(chef::chf_lt(data.frame(a = 1:30, b = "x")))` returns class `knit_asis html`, its string holding five `data:image/svg+xml,<svg` URLs (counted with a fixed match); the only HTML dependency in its `knit_meta` is chef's `chf_lt` (`chf_lt.css`). lt's installed `www/lt-interactive.css` holds unencoded SVG URLs, `www/lt.css` none. `knit_print.chf_lt()` is `R/chf_lt.R` lines 180-201; it already rebuilds the output with `structure(..., class = class(out))` and reattaches `knit_meta`, the attributes the issue says to keep. lt writes its stylesheet only with the first lt table a knit prints: a second `knit_print()` in the same session holds 0 SVG URLs (first 5, second 0). After the Plan review: `research/table-functions.md` records what `chf_lt()`'s `knit_print()` writes; `NEWS.md` opens with `# chef 0.4.3`, no development heading; there is no fork of lt in the organisation; a self-contained render of the reprex carries the quote rewrite the issue describes (`xmlns="\&quot;http://...\&quot;"`).
- lt upstream: GitHub head `9067a5c` "start the next version" (2026-12-19), unchanged since the CRAN release; no issue or pull request in lt, open or closed, matching svg, icon, self-contained, pandoc or data:image on this subject.
- #12, #36: no activity since the last pass (last updated 2026-12-18, move 12's body edits; no comments).
- Other repos: open issues and PRs in fpr and staticimports for `chf_lt` or `self_contained`, and across the organisation for `chf_lt`: the staticimports forwarder issue (`my_dt_table()` to `chf_lt()`), and one issue in another repo on article tables built through chef; neither changes `R/chf_lt.R` or waits on #111. No chef track.
- Step 4: frozen 4; `lanes` over the draft with `BACKLOG_ROOT` set to the worktree, as step 4 runs it, prints nothing, exit 0 (one open move; without `BACKLOG_ROOT` a draft under the git dir reads `UNKNOWN 15: not repo paths`); `unplaced` over the draft prints only #112 (exempt); `next` over the draft names `/planning-init #9015`; the draft and the umbrella body pass `public_leak_scan` with the repo's own name masked.

## Draft of the append

The changes the build makes to `planning/backlog.md`, as lines added to `origin/main` at 469304e (no line removed). The `**Verified:**` block goes after the 2026-12-19 one (just before "How to use this file:"), the Moves row after move 14's, the `## Order` row after row 18, the section just before `## Singles`. #9015 is a stand-in for the umbrella step 7 files.

```diff
+**Verified:** 2026-12-23 against 4 open issues · **Produced by:** a read of the open issue the file did not place (#111) and its comments, and the singles' activity since the last pass (none) · #111's premise read on `origin/main` with lt 1.0: what `knit_print()` returns for a `chf_lt()` table carries lt's stylesheet inline, holding five unencoded `data:image/svg+xml,<svg` icon URLs, so a change to that output reaches them · lt's GitHub head unchanged since its 1.0 release, and no lt issue or pull request, open or closed, on its icons in a self-contained page · the research check: no file flagged · open issues and pull requests searched in the fpr and staticimports repos and across the organisation for `chf_lt`: the staticimports forwarder issue sends `my_dt_table()` to `chf_lt()`, so reports rendered self-contained meet the grey icons through it too; nothing in flight edits `R/chf_lt.R` · the sweep's own issue, #112
+
+| - [ ] 15 | #9015 | 19: chf_lt() icons in a self-contained page (1 issue) | open: start here | A | — | sonnet |
+| 19 | #9015 | chf_lt() icons in a self-contained page: #111 | 1 | chef rewrites lt's icon URLs in its own output now (dropped once lt ships them encoded), or changes nothing and self-contained pages keep grey squares until an lt release; posting a report to lt is the owner's word | — | one change to the string `knit_print.chf_lt()` returns, proved by one self-contained render |
+### 19. chf_lt() icons in a self-contained page
+
+- [ ] Carried by move 15, #9015
+
+**Touches:** `R/chf_lt.R`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md`
+
+#111: lt writes its control icons into the table's inline stylesheet as unencoded SVG data URLs (`mask:url("data:image/svg+xml,<svg ...>")`). In a page rendered with `self_contained: true`, pandoc's embedding step reads the `<svg>` tags as HTML and rewrites their quotes, so the URL no longer parses and each icon draws as a grey square; `bookdown::html_document2` does the same, and so does lt without chef. The issue's direction: percent-encode those URLs (`<`, `>`, `#`, `%`, and the quotes as `'`) in what `knit_print.chf_lt()` returns, keeping the output's class and `knit_meta`, which `regmatches<-` would drop, and recording the rewrite in `research/table-functions.md` beside what it says of `chf_lt()`'s `knit_print()`. lt writes the stylesheet only with the first lt table a knit prints, so the rewrite covers a page whose first lt table is a `chf_lt()` one. Proof: the issue's reprex rendered self-contained and not, with each page read back in a browser (the filter button's computed `mask-image` is a `url(...)`), and a test from a fresh knit that the returned output holds the five icon URLs encoded and none unencoded. `NEWS.md` opens with the 0.4.3 release, so the bullet goes under a new development heading. Gate: chef rewrites the icon URLs in its own output now, dropped once lt ships them encoded, or changes nothing, leaving grey squares in self-contained pages until an lt release fixes it; the finding is kept as an `upstream-draft` issue in the conventions repo either way, as there is no fork of lt, and posting it to lt is the owner's word. Members: #111.
+
```

## Correction (code-check round 2, 2026-12-23)

The measurement above (first print 5, second 0) printed two `chf_lt()` tables, both interactive, so it could not tell "the first lt table" from "the first interactive lt table". Re-measured with lt 1.0 and chef 0.4.3, each case a fresh knit: a bare `lt::lt()` table printed first holds 0 icon URLs and the `chf_lt()` table after it 5; an `lt::lt_interactive()` table printed first holds the 5 and the `chf_lt()` table after it 0. lt writes `lt-interactive.css`, the stylesheet holding the icons, with the first interactive lt table a knit prints, whole whatever that table's controls. Batch 19's section, #113's body and this plan's copy of it now say the rewrite covers a page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` one.

## Correction (code-check round 3, 2026-12-23)

The Done-when's browser check, the filter button's computed `mask-image` being a `url(...)`, passes on an icon that does not draw: in headless Chrome a div masked with a data URL whose SVG root is misspelt computes `mask-image: url("data:image/svg+xml,%3Csvgx ...")`, while loading that same URL as an `Image()` fails. The check also read one of the five icons; three of them are `background` images, not masks. Batch 19's section, #113's Done-when and this plan's copy now ask that each of the five icons' computed URL load as an image with a non-zero `naturalWidth`, and that the test decode each encoded URL back to lt's original SVG.

## Correction (code-check round 4, 2026-12-23)

Round 3's Done-when was short of its source again, so it was cut back to what is verified rather than reworded a third time. It named five icon elements, while the issue's reprex draws only some of lt's five icon rules (round 4 measured it drawing no disabled funnel and, with `chf_lt()`'s single download format, no menu button); and it asked that each encoded URL decode back to lt's original SVG, which the prescribed quoting (`'` for `"`) cannot do. It now asks that each icon the reprex draws load as an image, and that a fresh-knit test find lt's five icon URLs with none unencoded. Gate option (a) no longer says the rewrite does nothing once lt ships encoded icons: built as first written, it would encode an encoded `%3C` again. The Touches line now leaves a URL lt has already encoded alone.

## Correction (code-check round 5, 2026-12-23)

Batch 19's section credited #111 with two asks its body does not make: #111 asks to keep the printed object's attributes because `regmatches<-` drops its class, and names neither `knit_meta` nor `research/table-functions.md`. The section now gives those two as the batch's own. Round 5 enumerated 76 claims in the 12 added backlog lines and #113's body and 10 copies in this plan; this was its one finding.
