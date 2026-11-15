# Plan review — #19 (Plan agent, spawned 2026-11-15 22:17 UTC, delivered in reply)

Reproduced by the parent before acting (22:3x UTC): items 1, 3 and 5 below by probe.

1. **Blocker: `dat` is evaluated under the pin.** `chf_dt()` never reads `dat` before `dt()`; the
   promise is first forced inside `DT::datatable()`. Likewise `cols_freeze_left`, `page_length`,
   `col_align`, read when DT reads `options`. Force them before the pin; test
   `dat = data.frame(x = format(1.5))` stays "1,5". *Reproduced (parent's own probe agreed).*
2. **Gap:** put the force inside `dt()` so the `caption = tags$caption(...)` promise is forced too.
3. **Gap:** DT formats some caller values with `as.character()` under the pin: numeric `colnames`
   (`tableHeader` -> `tags$th`) and a numeric `caption`. Pinned, `1,5` becomes `1.5`. Name it in
   the list of what runs under the pin. *Reproduced: `<th>1,5</th>`, caption `2,5` on base.*
   Cells are serialised at print time, outside the pin.
4. **Assumption:** "whole numbers and Dates unaffected" is false with a negative `scipen`.
   *Reproduced: `1,5e+05`, `1,7040672e+12` under OutDec "," and scipen -9.* Pinning OutDec alone
   fixes both.
5. **Assumption:** the scipen rule should be "does JS unary `+` read it", which supports pinning
   OutDec only. *Agrees with the parent's measurement.*
6. **Acceptance:** only the bounds test can fail on base; the restore and caller-settings tests
   catch mutants. Add a restore-after-error test (`options` twice errors under the pin;
   *reproduced: "formal argument "options" matched by multiple actual arguments"*), and a test at
   OutDec "," with scipen -5 asserting the bounds parse as numbers.
7. **Ordering:** Phase 1 done; run the branch probe with scipen < 0 too; update the issue's
   "What" paragraph, which says whole numbers are unaffected.
8. **Gap:** `research/table-engine.md:357-359` says the widget is `identical()` to
   `my_dt_table()`'s; no longer true under a comma OutDec. Revise in Phase 5.
9. **Minor:** `list(...)` errors on an empty argument; already true when a caption is given.
   Accepted.
