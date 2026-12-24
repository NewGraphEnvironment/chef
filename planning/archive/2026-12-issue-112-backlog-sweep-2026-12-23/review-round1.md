# Code-check round 1: #112 backlog pass

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped; no "Rules that stand alone" section read, since none names a tool or shape this planning-text diff uses.
- code-check-r.md: no heading read in full (the diff changes no R code; the `regmatches<-` claim was checked by probe instead).
- code-check-shell.md: no heading read in full (no shell code in the diff).
- code-check-spatial.md: no heading read in full (nothing spatial).
- index, diff and changed files read from file.

## What was checked

- Parser, run read-only on a copy of `planning/backlog.md` with `BACKLOG_ROOT` set to the checkout: `next` prints `/planning-init #113`; `list` reads move 15 as open, seven cells, model `sonnet`; `free` names #113, lane A; `lanes` prints nothing, rc 0; `prwaits` prints nothing; `unplaced` over #12, #36, #111, #112, #113 prints only #112 (the sweep's own, exempt by number). `tick '#113' <url>` on a second copy printed `TICKED move 15 (#113): batches 19` and changed only the Moves row and the carry line of section 19.
- `## Order` row 19 has seven cells, matching its header; section `### 19. ` sits before `## Singles`, opens with `- [ ] Carried by move 15, #113`, then a `**Touches:**` line whose four paths all exist; members sentence `Members: #111.`
- No stand-in number left in `planning/backlog.md` (`9015` absent); #113 exists, open, titled `Backlog move 15: chf_lt() icons in a self-contained page`, and its body matches the umbrella drafted in `task_plan.md`.
- Counts: open issues now #12, #36, #111, #112, #113; frozen set of 4 plus the umbrella filed in the pass; `1 moves, 1 batches, 0 closures, 3/4 placed` holds (#111 batched, #12 and #36 singles, #112 exempt); "3 places" for the number substitution holds (Moves row, Order row, carry line).
- Claims re-measured against the repo: `knit_print.chf_lt()` spans `R/chf_lt.R` 180-201 (roxygen tag to closing brace); with lt 1.0 a first `knit_print()` of the reprex table holds 5 `data:image/svg+xml,<svg` URLs and a second 0; class `knit_asis html`; `regmatches<-` on the output drops both its class and its `knit_meta` (probe), so the batch text's "which `regmatches<-` would drop" is true of both; `NEWS.md` opens `# chef 0.4.3` with no development heading; `research/table-functions.md` records `chf_lt()`'s `knit_print()`; staticimports #23 forwards `my_dt_table()` to `chf_lt()`; no open PR in chef.
- Private text: the added lines were searched for home paths, host names, machine names, ports, local env files and private repository names; none found. fpr and staticimports are public; the one internal name the added lines use bare is on the convention's allowed list.

## Clean

No issues found.
