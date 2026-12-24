# Code-check round 5 (enumeration) — #112 backlog pass

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped. 25 other headings not read.
- `code-check-r.md`: "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`"; "`pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`"; "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it"; "Tests that silently do not run"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". 132 not read.
- `code-check-shell.md`: "`gh` CLI". 76 not read.
- `code-check-spatial.md`: none apply (no spatial tool in the diff). 101 not read.

index, diff and changed files read from file

## How the claims were measured

All measurements taken 2026-12-23 UTC after `git fetch -q origin` (origin/main still 469304e), with lt 1.0 (CRAN), chef 0.4.3, rmarkdown 2.32, knitr 1.52, pandoc 3.9.0.2, headless Chrome through chromote (TMPDIR in this round's own folder, each session closed). Probes in this round's scratch folder:

- K: `knitr::knit_print()` of `chef::chf_lt(data.frame(a = 1:30, b = "x"))` and variants, each in a fresh knit (opts_knit saved and restored), counting `data:image/svg+xml,<svg` and `data:image/svg+xml,` with fixed matches.
- L: lt's own code, `lt:::knit_print.lt_tbl`, `lt:::knit_once`, `lt:::css_block`, `lt:::record_print.lt_tbl`, `lt::lt_interactive`, `lt::lt_serve`, and the installed `www/lt-interactive.css` and `www/lt.css`.
- R: the issue's reprex rendered as `html_document` self-contained (sc) and not (nsc), as `bookdown::html_document2` (bd), as `bookdown::html_vignette2` (vig), and a bare `lt::lt_interactive()` table self-contained (ltsc); then the same reprex with the issue's prescribed encoding applied in a replacement `knit_print.chf_lt` (`%`, `<`, `>`, `#` percent-encoded, `\"` written as `'`, only in URLs holding a raw `<`), rendered sc, nsc, bd and vig.
- B: a browser probe of every element matching lt's five icon selectors or carrying an SVG data URL in its computed `background-image` or `mask-image`: size, background colour, computed image, and the computed URL (CSS string unescaped) loaded as an `Image()`.
- P: the backlog parser's read-only verbs (`next`, `list`, `free`, `lanes`, `prwaits`, `unplaced`) on a copy of the branch's `planning/backlog.md`, and `tick` on a second scratch copy; `unplaced` on a copy of origin/main's file.
- G: GitHub reads (`gh`): chef issues #12, #36, #111, #112, #113, chef's open PRs and remote branches, the lt repository's commits, tags, releases, forks and issue search, the organisation's search for `chf_lt`, staticimports#23, repo visibility.

## Enumeration

76 claims checked: 52 in (A) (the `**Verified:**` line, the Moves and Order rows, the section's grammar and prose, and a private-text check), 24 in (B); then 10 task_plan.md copies, 86 rows in all. A (B) row that repeats an (A) claim says so (`= A..`). "Separates" says whether the evidence distinguishes the claim from its nearest rival reading.

### (A) `planning/backlog.md`, the 12 added lines

| # | line | claim | evidence measured now | separates? | verdict |
|---|---|---|---|---|---|
| A1 | 19 | Verified against 4 open issues | G: open now #12, #36, #111, #112, #113; #113 was filed by this pass (created 2026-12-23T05:48Z), so 4 at the pass | yes (the 5th is the pass's own umbrella) | holds |
| A2 | 19 | the open issue the file did not place is #111 | P: `unplaced` on origin/main's file with 12, 36, 111, 112 prints #111 and #112; #112 is the sweep's own | yes | holds |
| A3 | 19 | #111 read "and its comments" | G: #111 has 0 comments | n/a (vacuous) | holds |
| A4 | 19 | singles' activity since the last pass: none | G: #12, #36 updated 2026-12-18, before the 2026-12-19 pass; no comments on either | yes | holds |
| A5 | 19 | `knit_print()` of a `chf_lt()` table carries lt's stylesheet inline, five unencoded `data:image/svg+xml,<svg` URLs | K: 5 raw, 5 total; class `knit_asis html`; L: `css_block()` inlines by default | yes (fixed-match count) | holds |
| A6 | 19 | so a change to that output reaches them | R+B: the prescribed rewrite applied to that output makes every drawn icon load (150 px) in sc, nsc, bd, vig | yes (pre-fix sc: no computed URL at all) | holds |
| A7 | 19 | lt's GitHub head unchanged since its 1.0 release | G: head 9067a5c "start the next version", same timestamp as 5b2ce67 "CRAN release v1.0" and tag v1.0 (2026-12-19) | yes | holds |
| A8 | 19 | no lt issue or PR, open or closed, on icons in a self-contained page | G: lt search for svg, icon, self-contained, pandoc, data:image, mask: 13 hits, none on the subject (the one self-contained hit, #16, uses the word for per-table filtering) | yes | holds |
| A9 | 19 | the research check: no file flagged | ran on origin/main's `research/`: five files, all OK | yes | holds |
| A10 | 19 | searched fpr, staticimports and the organisation for `chf_lt`: the staticimports forwarder issue sends `my_dt_table()` to `chf_lt()` | G: staticimports#23 (public) titled so, body names `chf_lt` 12 times; fpr none; org adds only chef issues and one public article issue | yes | holds |
| A11 | 19 | so reports rendered self-contained meet the grey icons through it too | consequence of A10 and R: the forwarder returns a `chf_lt()` table, which breaks self-contained (sc, vig) | yes, once the forwarder lands | holds |
| A12 | 19 | nothing in flight edits `R/chf_lt.R` | G: chef has no open PR; the only remote branches are main, gh-pages and this one | yes | holds |
| A13 | 19 | the sweep's own issue, #112 | G: #112 "Backlog sweep 2026-12-23" | yes | holds |
| A14 | 19 | the line sits after the 2026-12-19 block, before "How to use this file" | read lines 17-21 | yes | holds |
| A15 | 51 | move 15, umbrella #113 | G: #113 "Backlog move 15: chf_lt() icons in a self-contained page" | yes | holds |
| A16 | 51 | batches cell `19: ... (1 issue)` | P: `list` reads batch 19, 1 issue; section 19 has one member | yes | holds |
| A17 | 51 | state `open: start here` | P: `next` prints `/planning-init #113`; moves 1-14 all `done` | yes | holds |
| A18 | 51 | lane A | P: `lanes` prints nothing (one open move); `free` prints lane A | n/a (no pair to compare) | holds |
| A19 | 51 | waits on — | P: `free` lists move 15 as free | yes | holds |
| A20 | 51 | model sonnet | P: `free` prints model sonnet; rubric judgement, not a fact | n/a | holds |
| A21 | 51 | seven cells, as the header | P: header has seven cells; `list` parses the row with no WARN | yes | holds |
| A22 | 77 | Order row: 19, #113, title: #111, 1 issue | read header (7 cells: # tracking batch issues gate headless why here); counts match section 19 | yes | holds |
| A23 | 77 | gate: rewrite now (dropped once lt ships encoded) or change nothing, grey squares until an lt release | L: lt's CSS is the only source; R: unfixed pages break; matches #113 (a)/(b) | yes | holds |
| A24 | 77 | posting a report to lt is the owner's word | convention (`agent-operations.md` §4, upstream posts need approval) | n/a | holds |
| A25 | 77 | headless — | judgement | n/a | holds |
| A26 | 77 | why here: one change to the string `knit_print.chf_lt()` returns | L: the stylesheet is written only into the returned string (`css_block(inline = TRUE)`), once a knit; K: only dependency in `knit_meta` is chef's `chf_lt` | yes | holds |
| A27 | 77 | proved by one self-contained render | #113's Done-when asks for both renders and a test; the self-contained render is the one that proves the fix, the other a control | summary only | holds (shorter than #113's Done-when, which governs) |
| A28 | 223 | section opens `### 19. ` | P: `list` and `tick` find it | yes | holds |
| A29 | 225 | carry line `- [ ] Carried by move 15, #113` | P: `tick` on a scratch copy ticks move 15 and this line together | yes | holds |
| A30 | 227 | Touches: `R/chf_lt.R`, `tests/testthat/test-chf_lt.R`, `research/table-functions.md`, `NEWS.md` | all four exist on origin/main; `research/table-functions.md` line 40 records `chf_lt()`'s `knit_print()`; NEWS opens `# chef 0.4.3` | yes | holds |
| A31 | 229 | lt writes its control icons into the table's inline stylesheet as unencoded SVG data URLs | L: `lt-interactive.css` holds 5 raw URLs, `lt.css` none; K: inline in the output | yes | holds |
| A32 | 229 | example form `mask:url("data:image/svg+xml,<svg ...>")` | L: 2 of the 5 are `mask:url(`, 3 `background:url(` | example, not a count | holds |
| A33 | 229 | self-contained: pandoc's embedding step reads the `<svg>` tags as HTML and rewrites their quotes | R: sc and bd hold `xmlns="\&quot;http...` ; nsc holds lt's text intact, so the rewrite is the self-contained step | yes (nsc is the control) | holds |
| A34 | 229 | so the URL no longer parses | B: sc computed `background-image` and `mask-image` are `none` on every icon element | yes | holds |
| A35 | 229 | each icon draws as a grey square | B: sc download button 13x13 background rgb(239,239,239); each funnel 12x12 filled rgb(51,51,51) at opacity .4 (vig: black at .4); the search inputs are 0x0, not drawn | yes, for every icon the reprex draws | holds |
| A36 | 229 | `bookdown::html_document2` does the same | R+B: bd identical to sc (no computed URL) | yes | holds |
| A37 | 229 | so does lt without chef | R+B: ltsc, a bare `lt::lt_interactive()` table, 5 rewritten URLs, no computed URL | yes | holds |
| A38 | 229 | "The issue's direction:" percent-encode `<`, `>`, `#`, `%`, quotes as `'`, in what `knit_print.chf_lt()` returns | G: #111 "Proposed solution" says exactly this | yes | holds |
| A39 | 229 | the issue's direction includes keeping the output's class **and `knit_meta`** | G: #111 says "Keep the printed object's attributes: `regmatches<-` drops its class"; it names attributes and class, not `knit_meta` | — | wrong as attribution (the fact itself holds: A40) |
| A40 | 229 | `regmatches<-` would drop class and `knit_meta` | K: after `regmatches<-` the output has no attributes (was class, lang, knit_meta) | yes | holds |
| A41 | 229 | the issue's direction includes recording the rewrite in `research/table-functions.md` | G: #111's body never names `research/` or `table-functions.md` | — | wrong as attribution (finding 1) |
| A42 | 229 | `research/table-functions.md` says something of `chf_lt()`'s `knit_print()` | read line 40 on origin/main | yes | holds |
| A43 | 229 | lt writes the stylesheet only with the first interactive lt table a knit prints | L: `int_first = !is.null(x$interactive) && knit_once(.int_flag)`, flag in `opts_knit`; K: second `chf_lt()` 0 URLs | yes | holds |
| A44 | 229 | which a `chf_lt()` table is and a bare `lt::lt()` table is not | L: `chf_lt()` calls `lt::lt_interactive()`; K: bare `lt()` first 0, then `chf_lt()` 5 | yes | holds |
| A45 | 229 | the rewrite covers a page unless an `lt::lt_interactive()` table prints before its first `chf_lt()` one | K: `lt_interactive()` first takes the 5, `chf_lt()` after 0. Rivals checked: `lt::lt_serve()` also sets `$interactive` but through `lt_interactive()`; an explicit `print()` of a `chf_lt()` table in a knit writes nothing at all (0 chars); an lt verb piped onto a `chf_lt()` table keeps class `chf_lt` | yes | holds |
| A46 | 229 | proof: reprex self-contained and not, each icon the page draws loading in a browser (computed URL loaded as an image) | B: pre-fix sc has no computed URL (fails); post-fix sc and nsc each drawn icon loads at 150 px | yes (fails before, passes after) | holds |
| A47 | 229 | since a computed `url(...)` reads the same whether its SVG loads or not | round 3's measurement; B adds: lt's raw URLs compute as `url("...\"...")`, which must be CSS-unescaped before loading or they fail even where the icon draws (nsc); the encoded URLs hold no `\"`, so the post-fix check reads true | yes | holds |
| A48 | 229 | a fresh-knit test finds lt's five icon URLs, none unencoded | K: 5 in a fresh knit; L: the flags live in `opts_knit`, which the existing test restores (`test-chf_lt.R` lines 225-226) | yes | holds |
| A49 | 229 | `NEWS.md` opens with the 0.4.3 release, so a new development heading | read origin/main `NEWS.md` line 1 `# chef 0.4.3` | yes | holds |
| A50 | 229 | gate, and the finding kept as an `upstream-draft` issue in the conventions repo either way, as there is no fork of lt | G: `NewGraphEnvironment/lt` 404; lt's four forks belong to others; convention: a stub on our fork, in the conventions repo if none; no such stub exists yet (search: 0), consistent with "is kept" as work owed | yes | holds |
| A51 | 229 | `Members: #111.` | P: `unplaced` over the branch's file prints only #112 | yes | holds |
| A52 | — | no private text in the 12 lines | searched for home paths, cache and scratch paths, host and machine names, ports, tunnels, local env files, private repository names and links; every repo named (fpr, staticimports, chef) is public | yes | holds |

### (B) #113's body

| # | claim | evidence measured now | separates? | verdict |
|---|---|---|---|---|
| B1 | If we do it: a `chf_lt()` table in a self-contained R Markdown or bookdown page shows its filter and download icons | R+B: post-fix sc (html_document), bd (html_document2) and vig (html_vignette2): download and both funnels load and draw | yes | holds |
| B2 | If we never do: each icon is a small grey square in those pages, offline and online | B: sc, bd, vig pre-fix, download 13x13 rgb(239,239,239), funnels 12x12 dark at opacity .4; data URLs need no network | yes | holds |
| B3 | unless a report encodes lt's icons itself | R: a report's setup chunk registering the rewrite fixed sc | yes | holds |
| B4 | Section 19 of `planning/backlog.md` | read line 223 | yes | holds |
| B5 | one phase per batch, one PR; split rule | instruction, matches the file's "How to use" | n/a | holds |
| B6 | lt 1.0 writes its control icons into the table's inline stylesheet as unencoded SVG data URLs | = A31 | yes | holds |
| B7 | what `knit_print()` returns carries that stylesheet: five such URLs, whatever the table's controls | K: 5 for `chf_lt()` default, `page_length = 5`, `cols_freeze_left = 1`, `caption`; and 5 for `lt_interactive(search = FALSE, filter = FALSE, download = NULL)` | yes | holds |
| B8 | pandoc's embedding step rewrites their quotes, so each URL stops parsing | = A33, A34 | yes | holds |
| B9 | stylesheet only with the first interactive lt table; `chf_lt()` is one, bare `lt::lt()` is not | = A43, A44 | yes | holds |
| B10 | one change to the returned string covers the page unless an `lt::lt_interactive()` table prints first | = A45 | yes | holds |
| B11 | Touches: percent-encode `<`, `>`, `#`, `%`, quotes as `'` | R+B: with that encoding all five of lt's URLs load as images (150 px each, loaded directly), and every drawn icon loads in sc, nsc, bd, vig | yes | holds |
| B12 | in each SVG data URL that still holds a raw `<`, leaving one lt already encoded alone | rule for the builder; K: today all 5 hold a raw `<` | n/a | holds |
| B13 | keeping class and `knit_meta`, which `regmatches<-` would drop | = A40 | yes | holds |
| B14 | `research/table-functions.md` is where `chf_lt()`'s `knit_print()` is recorded | = A42 | yes | holds |
| B15 | `NEWS.md`: a new development heading, since the file opens with the 0.4.3 release | = A49 | yes | holds |
| B16 | Done when: reprex self-contained and not, each icon it shows drawn in both, by loading that icon's computed URL as an image | = A46 | yes | holds |
| B17 | since a computed `url(...)` reads the same whether its SVG loads or not | = A47 | yes | holds |
| B18 | a test from a fresh knit, restoring knitr's options as the existing render tests do | `test-chf_lt.R` lines 221-232 save and restore `opts_knit` around `knit_print()`; the only `knit_print()` call in the tests; L: lt's flags are `opts_knit` entries | yes | holds |
| B19 | the returned output holds lt's five icon URLs, none unencoded, keeps class and `knit_meta` | K: 5; class `knit_asis html` and `knit_meta` present before any rewrite | yes | holds |
| B20 | (a) self-contained pages show the icons from chef's next release; the rewrite can be dropped once lt ships encoded icons | each `/gh-pr-merge` cuts a release (project `CLAUDE.md`); the raw-`<` condition leaves an encoded URL alone | yes | holds |
| B21 | (b) self-contained pages, the installed Get started vignette among them, show grey squares until an lt release | `vignettes/chef.Rmd` is `bookdown::html_vignette2` (self-contained by default) and evaluates `chf_lt(sites, ...)` in chunk `dt`; R+B: vig pre-fix shows the grey squares | yes | holds |
| B22 | either way an `upstream-draft` issue in the conventions repo, since there is no fork of lt | = A50 | yes | holds |
| B23 | posting a report to lt is the owner's word | = A24 | n/a | holds |
| B24 | table row: #111, "chf_lt(): icons are grey squares in a self-contained page" | G: #111's title is exactly that | yes | holds |

No private text in #113's body (same kinds searched as A52; no URL, path or host in it).

### Copies in `planning/active/task_plan.md`

| # | where | copied fact | agrees? |
|---|---|---|---|
| T1 | line 7 | 1 moves, 1 batches, 0 closures, 3/4 placed | yes: #111 batched, #12 and #36 singles, #112 exempt |
| T2 | line 13 | moves 8, 9, 13 gave one-issue work a move | yes: P `list` shows each with 1 issue |
| T3 | line 32 | batch 19 Touches | yes, the same four paths |
| T4 | line 32 | gate (next release; can be dropped once lt ships encoded; installed vignette) | yes, matches #113 (a)/(b) and A23 |
| T5 | line 32 | why here: covers every page unless an `lt_interactive()` table prints first; proved by one self-contained render | yes, matches A26, A27, A45 |
| T6 | line 32 | five unencoded URLs; `lt-interactive.css` holds them, `lt.css` none; only `knit_meta` dependency is chef's `chf_lt` | yes: L and K |
| T7 | line 32 | lt's head unchanged since 1.0 (2026-12-19); no lt issue; staticimports forwarder; nothing in flight | yes: A7, A8, A10, A12 |
| T8 | lines 46-72 | the umbrella body as filed | yes: byte-identical to #113's body save the trailing blank lines GitHub returns |
| T9 | line 79 | frozen 4, batched 1, singles 2, own 1, closed 0 | yes |
| T10 | last line | `next` names move 15; lanes prints no CLASH or UNKNOWN | yes: P |

## Findings

1. **[severity: fragile]** `planning/backlog.md:229` — the sentence "The issue's direction: percent-encode those URLs (...) in what `knit_print.chf_lt()` returns, keeping the output's class and `knit_meta`, which `regmatches<-` would drop, and recording the rewrite in `research/table-functions.md` beside what it says of `chf_lt()`'s `knit_print()`" attributes to #111 two things its body does not say. #111's "Proposed solution" asks for the encoding, in that output, and to keep the printed object's attributes because `regmatches<-` drops "its class". It never names `knit_meta` and never names `research/` or `table-functions.md`. Both added asks are sound: `regmatches<-` measurably drops `knit_meta` too (A40), and the research file does record `knit_print()` (A42). But the next sweep reads this section's prose as a record of what the issue asked, and the builder of move 15 is sent to section 19 by #113. Either would find in #111 a direction narrower than the one quoted here. #113's body, the spec, is not affected: it states both asks in its own voice, with no attribution. Remedy: end the attribution after "in what `knit_print.chf_lt()` returns, keeping the output's class, which `regmatches<-` would drop", and state the `knit_meta` and research-file asks as the batch's own (for example "The batch also keeps its `knit_meta`, which `regmatches<-` drops as well, and records the rewrite in ...").
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (its paragraph "Compression runs both ways": an attribution widened past its source)

No other claim is wrong or unbacked. Earlier rounds' fixes (round 2's coverage and five-URL wording, rounds 3-4's browser proof and Done-when, round 4's gate (a) and Touches line) were each re-measured here (A45, B7, A46-A48, B16-B20, B11-B12) and hold. Finding 1 touches none of them.
