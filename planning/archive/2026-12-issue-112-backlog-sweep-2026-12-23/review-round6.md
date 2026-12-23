# Code-check round 6: #112 backlog pass

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped; 25 other H3s not read (the diff changes planning prose only).
- code-check-r.md: no heading read in full, 137 not read (the diff changes no R code; the `regmatches<-` claim was checked by probe instead).
- code-check-shell.md: no heading read in full, 77 not read (no shell code in the diff).
- code-check-spatial.md: no heading read in full, 101 not read (nothing spatial).

## What was checked

1. Round 5's fix (section 19, "The issue's direction" sentence, changed by round 5).
   - Against #111's body (read from GitHub): the encoding list (`<`, `>`, `#`, `%`, and the quotes as `'`) matches the body's "Proposed solution" character for character, and "in what `knit_print.chf_lt()` returns" matches "in what `knit_print()` returns for a `chf_lt()` table". The batch's own asks (record the rewrite in `research/table-functions.md`) are not in #111's body, so giving them to the batch is right.
   - Probe, fresh knit, chef 0.4.3 and lt 1.0: `knitr::knit_print(chef::chf_lt(data.frame(a = 1:30, b = "x")))` has attributes `class` (`knit_asis html`), `lang` and `knit_meta` (one dependency, `chf_lt`), and holds 5 raw `data:image/svg+xml,<svg` URLs. After `regmatches(y, m) <- ...` its class is `character` and it has no attributes, so "`regmatches<-` would drop" its class and "also drops" its `knit_meta` both hold.
   - `research/table-functions.md` line 40 describes `chf_lt()`'s `knit_print()`, so "beside what it says of `chf_lt()`'s `knit_print()`" has a place to land.
   - Parse, on a copy in this round's own folder (the checkout's file unchanged, compared byte for byte afterwards): `list` reads moves 1-14 done and move 15 open (#113, batch 19, 1 issue, lane A, waits on —, sonnet) with no WARN; `next` and `free` name `/planning-init #113`; `lanes` and `prwaits` print nothing, rc 0; `unplaced` over #12, #36, #111, #112 prints only #112, the sweep's own (accepted). The carry line, the Touches line and `Members: #111.` are intact.
   - #113's body (read from GitHub) equals task_plan.md's copy apart from trailing blank lines; it asks to keep "its class and `knit_meta`", which section 19 still asks, so the fix contradicts neither.
2. The whole branch diff: `origin/main` is still 469304e after a fresh fetch; `planning/` and `research/` are in `.Rbuildignore`; no other claim checked contradicts the repo or the issues. Private-text check over the 570 added lines: searched for home-directory and cache paths, host and machine names, ports, tunnels, local env files, email addresses, repo-qualified issue references and links to other repositories; the only cross-repo issue reference and the repositories named are public (visibility read with `gh`). Nothing private found.

## Note, not a finding

Section 19 now renders #111's "Keep the printed object's attributes" as "keeping the output's class", and so credits the batch with keeping `knit_meta`, which "attributes" already covers (findings.md's 2026-12-23 measurement line says the same: `knit_meta` is among "the attributes the issue says to keep"; round 5's correction reads the body as naming neither). This narrows the issue's ask rather than widening it. No build step changes: section 19 and #113 both ask to keep the class and `knit_meta`. The one attribute neither names, `lang` (`".html"`), is read by no knitr, rmarkdown, htmltools or lt function found by a search of their namespaces.

## Clean

No issues found.

index, diff and changed files read from file
