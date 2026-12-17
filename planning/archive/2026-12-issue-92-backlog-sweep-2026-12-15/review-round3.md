# Code check round 3, branch 92-backlog-sweep-2026-12-15

## Checklist read

- code-check.md: by heading. Read the prose (table rows skipped) of the `## Mechanisms` H3s "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output" and "A guard's scope, escape hatches, and remedies" in full, and the opening of "A fix lands in one of two callers that share a harness". The other eight mechanism H3s and the `## Rules that stand alone`, Security and Spreadsheets and PDFs headings were not read: the diff is markdown only and touches no code, shell, writer or credential.
- code-check-r.md: no heading read (the diff holds no R); all headings unread.
- code-check-shell.md: no heading read (the only shell is the validation awk one-liner in task_plan.md, which I ran); all headings unread.
- code-check-spatial.md: no heading read (no spatial code); all headings unread.

## The mechanism behind rounds 1 and 2

All three earlier findings have one cause. Text written for one context was landed word for word in an artifact that has its own contract, and nobody checked the text against that contract.

- Round 1, #68's date: the wording of edit 6 was drafted at the 2026-12-15 park, before the owner answered. It was written as present fact at the 2026-12-17 build. The contract it broke is the date of writing.
- Round 1, the resume path: the coordinator's resume prompt was copied into progress.md. The contract it broke is that this repo is public.
- Round 2, `#92` in a placing line: round 1's prescribed rewording added a `#N` to `## Closed and transferred`. The contract it broke is the parser's grammar: `backlog_moves.sh unplaced` places every `#N` outside its provenance set.

The two lists that happened to agree are the author's idea of "a mention" and the parser's idea of "a placement". They also agree on "what was true when the plan was drafted" against "what is true when it is written". code-check.md, "A guard's scope, escape hatches, and remedies", covers this: a reviewer's prescribed wording is an unexecuted claim too, so execute it rather than adopting it.

## Every place that mechanism reaches in this diff, checked

1. **Placing sections of `planning/backlog.md`.** I listed every `#N` the diff adds outside provenance:
   - Moves row 11: umbrella `#94`. The other cells hold no number.
   - Order row 14: `#94` in the tracking cell and `#89` in the batch cell. The gate cell holds no number.
   - Section 14's prose places `#89` and `#78`. Placing `#78` there is accepted.
   - The `## Closed and transferred` line places `#68` only.
   - The header split sentence holds no number.
   - `#92` appears only in the new `**Verified:**` paragraph. That paragraph is closed by a blank line before "How to use this file", so the parser's `inver` span ends there.

   I ran `unplaced` over the frozen set plus #94. It prints exactly `#92`, which matches the plan's validation line and its placed count.
2. **The parser's other reads.**
   - `list` reads move 11 with seven cells, `open B — opus`, and refuses nothing.
   - `lanes` prints `FREE 4 10`, `FREE 4 11` and `FREE 10 11`.
   - `next` prints `/planning-init #56`. `free` lists #56, #86 and #94.
   - The `## Order` cell count, with code spans masked, is 7 on all 16 rows.
   - The parser finds the gate column by its header name, so the inserted `headless` column leaves the gate blanking intact.
   - On a copy, `tick` of #56, #86 and #94 ticks each Moves row and only its own carry lines, and `next` then reads `NONE: every move is ticked`.
3. **Plan text written verbatim into the file.**
   - Edit 1 (the `**Verified:**` line) and edit 6 (the #68 line) match `planning/backlog.md` byte for byte, by `grep -xF`.
   - Edit 2's list of provenance places (a `**Verified:**` paragraph, the move's state cell, the carry line, an Order `gate` cell) is a subset of the parser's set in its header, lines 90-98. A split recorded in any of them reads as provenance, so the sentence is true.
4. **Claims about actions at the build (2026-12-17), against GitHub, read 2026-12-17.**
   - #94 is open, and its title and body match the plan's umbrella text. The only difference is GitHub's trailing newline.
   - #92's body is OWNER and holds "### Answered at the plan gate, 2026-12-17 / - 1 #68: b".
   - #68 is open, with 0 `- [ ]` lines. Its last comment (13:54:27Z) is the plan's closure text with the decision-b last sentence.
   - Open issues are the frozen 14 plus #94.
   - #89 was created 2026-12-03, as findings.md says.
   - progress.md's Phase 1 entry (decision b, #94, #68's boxes and comment, lanes all FREE) holds. Its Commits line omits 0af0671 because that is the commit that wrote the entry.
5. **Text copied into this public repo.** I grepped the added lines for home paths, user and host names, private repo names and `<repo>#N`. The only hits are `chef#92` and `NewGraphEnvironment/chef`, both public. The conventions-repo script and list names in findings.md have precedent on `origin/main`, in the archived #68 plans.
6. **Dated claims written at the park.** The `**Verified:** 2026-12-15` line, the closure comment's "holds on 2026-12-15" and task_plan.md's report read as of that day, which the accepted list allows. The #68 Closed line now dates the owner's word 2026-12-17 and reads correctly before and after the merge. round-2's note about the dangling `## Open decisions` pointer is fixed: task_plan.md now reads "(decision 1, answered b on 2026-12-17)".

## Clean

No issues found.

index, diff and changed files read from file
