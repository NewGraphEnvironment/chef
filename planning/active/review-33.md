# Plan review for #33 (with #32), 2026-11-19

Plan agent, spawned 2026-11-19T15:54:27Z, read-only probes. Findings as returned, condensed;
verdicts after probing are in findings.md.

1. Blocker (#32): Chrome's framework binary carries `MAC_CHROMIUM_TMPDIR`, which Chromium's
   macOS GetTempDir() reads before the system temp dir. Unlaunched. If it moves the singleton
   dirs, #32 is #16's fix: an env var and a private dir asserted empty; no snapshot, no lsof.
   Mind the 104-byte socket cap: use a short dir, not tempdir() (under R CMD check TMPDIR is
   `<tmp>/working_dir`).
2. Gap (#32): 1,382 hidden `.com.google.Chrome.*` files (~162 KB each, Chrome extension crx,
   component-update downloads) in the per-user temp dir, which `list.files()` without
   `all.files = TRUE` and the glob both miss. `--disable-component-update` may stop them and the
   fetcher/unpacker dirs at source; passing `extra_args` replaces pagedown's `--disable-gpu`.
3. Gap (#32): fetcher and unpacker dirs have no SingletonSocket, so decision 3's filter is
   undefined for them.
4. Acceptance (#32): a "no new entries" snapshot test can go red from other sessions' Chrome or
   the user's own Chrome; applying the same lsof filter in the test is not independent.
5. Gap (#33): `caption_text = c("a", "b")` passes the check (3 columns) and kableExtra then fails
   with `no applicable method for 'nodeset_apply'`: its read_kable_as_xml takes the outer table.
6. Gap (#33): chf_kable_cells() returns NULL for zero columns, or zero rows with col.names = NULL.
7. Assumption (#33): kableExtra takes the j-th child of every tbody row and the last thead row,
   so its usable count is the smallest row width, not the largest (escape = FALSE with a literal
   `<td>` in a cell).
8. Acceptance (#33): the approved message's "from 1 to <n>" has no n on a LaTeX kable.
9. Ordering: placement after kable_styling() is right; before or after footnote() makes no
   difference; refusing 2.5 changes nothing downstream. Inf must be refused for LaTeX too.
10. Scope (#32): find_chrome() may pick Chromium or Edge, whose prefixes differ; the #16 test
    does not depend on names. Plan's pagedown claims are right.
