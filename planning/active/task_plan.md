# Task: Backlog move 13: lt from CRAN (#106)

**If we do it:** chef installs lt from CRAN, so `R CMD check` and every install read a released lt, and a commit on lt's default branch can no longer change what chef's checks see. **If we never do:** chef keeps installing lt's GitHub head, which moved on to its next version the day lt 1.0 reached CRAN, and a change there can fail chef's checks with no commit in chef, as it did on 2026-12-15.

## Decided at the gate

No plan gate ran in this pane: the phases were drafted here and wait for the coordinator's plan gate. The issue body says there is nothing to decide. Mechanism decided while drafting:

- **Local testing uses a scratch library for lt 1.0.** An lt installed before this change can be below the new floor, and `load_all()` refuses that. The shared R library is not changed.
- **`Bump: patch`** in the PR body: no R code changes, only where lt comes from and its floor.
- **The `Remotes:` field goes altogether**, as `yihui/lt` is its only entry.
- **`xfun (>= 0.63)` stays** (issue body): lt 1.0 requires 0.64 itself.
- **Older text stays:** the 0.2.0 NEWS entry and the research files' lt 0.5.32 measurements record what was true then.

## Phase 1: Batch 17, lt from CRAN (#80)

The Plan review (`review-plan.md`) changed the scratch-library command, added a test baseline, made the test and resolution checks able to fail, reworded the forwarder edits, moved the commit to the end and dropped a cache deletion.

`<L>` below is a new directory in the session scratchpad. Write its literal path into each command: shell variables do not persist between calls.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" origin 106 106-backlog-move-13-lt-from-cran --batch 17` must print `FREE #80`. `T` is `soul_published_tree <soul checkout>`, after sourcing `<soul checkout>/skills/_shared/soul_shared.sh`, in the same call. On a failed run or any other line, build nothing and write the line under an `## Open decisions` heading.
- [x] Scratch library. `mkdir -p <L>`, then, whole: `R_LIBS=<L> Rscript -e 'L <- normalizePath(Sys.getenv("R_LIBS"), mustWork = TRUE); stopifnot(normalizePath(.libPaths()[1]) == L); r <- "https://cloud.r-project.org"; install.packages("xfun", lib = L, repos = r); install.packages("lt", lib = L, repos = r, type = "source")'`. R drops an `R_LIBS` entry that does not exist, so without the guard the install lands in the shared library.
- [x] Test baseline, before any edit: `R_LIBS=<L> Rscript -e 'stopifnot(packageVersion("lt") >= "1.0", packageVersion("xfun") >= "0.64", normalizePath(dirname(find.package("lt"))) == normalizePath(Sys.getenv("R_LIBS"))); devtools::test(stop_on_failure = TRUE)'`, output to a log. Record the exit status and the FAIL, SKIP, PASS counts, and the lt version, in `findings.md`.
- [x] `DESCRIPTION`: `lt (>= 0.5.32)` becomes `lt (>= 1.0)`; delete the `Remotes:` field and its `yihui/lt` line. Leave `Version` and `Date` alone.
- [x] `NEWS.md`: add `# chef (development version)` above `# chef 0.4.2`, with one bullet: chef now installs lt from CRAN instead of GitHub, and needs lt 1.0 or later (#80).
- [x] `research/table-functions.md`, the **Imports** bullet: replace "(from `Remotes: yihui/lt` until lt 0.6 is on CRAN, #80)" with lt 1.0 or later, from CRAN (#80). In the header line, add #80 to **Issues** and date the re-read of that bullet in **Verified**.
- [x] The test command again: exit status 0, and the same SKIP and PASS counts as the baseline.
- [x] `Rscript -e 'options(repos = c(CRAN = "https://cloud.r-project.org")); d <- pak::pkg_deps("local::."); x <- d[d$package == "lt", ]; stopifnot(nrow(x) == 1, package_version(x$version) >= "1.0", grepl("cloud.r-project.org", x$sources[[1]][1], fixed = TRUE))'` exits 0.
- [x] Forwarder issue in the fpr repo (public). Find it with `gh issue list --repo NewGraphEnvironment/fpr --state open --search "chef in:title"`. Save its body to a scratchpad file first (`gh issue view <N> --repo NewGraphEnvironment/fpr --json body -q .body`). Under "How fpr reaches chef", replace the sentences on where lt comes from, and the advice to list `Remotes: yihui/lt` in a report, with: "chef imports lt. lt 1.0, on CRAN since 2026-12-19, is the first CRAN release chef can use. A chef whose `DESCRIPTION` reads `Remotes: yihui/lt` has `pak` install lt from GitHub; one without that field takes lt 1.0 or later from CRAN (`NewGraphEnvironment/chef#80`). A report does not need to list `yihui/lt` for either." Keep the dated 2026-12-17 `pak::pkg_deps()` result as it is. Apply with `gh issue edit <N> --repo NewGraphEnvironment/fpr --body-file <new file>`.
- [x] The same for the forwarder issue in the staticimports repo (public), under "How a report reaches chef". Its sentence "`pak` resolved both from one `Remotes:` line (checked on a dependency dry run)" has no date: date it 2026-12-17.
- [x] Re-fetch both bodies and `diff --strip-trailing-cr` each against its saved copy: only the lt sentences changed.
- [x] `/code-check` on the diff, then commit with the boxes ticked.

## After the PR opens (before reporting)

Run these once the PR's checks finish; they need the pushed branch, so they are not boxes to tick before the archive.

- The PR body says `Fixes #80`, `Fixes #106` and `Bump: patch`.
- The PR's `R CMD check` passes, and its log proves what it tested. Take the run id from `gh run list --commit "$(git rev-parse HEAD)"`, then `gh run view <id> --log | grep -E ' lt +[0-9]|\[ FAIL'`. The session-info `lt` row reads 1.0 or later from RSPM or CRAN, not `Github`. The test line reads `FAIL 0 | ... SKIP 3 | PASS 992`, as `main`'s run on 8843a39 did (if `main` has since changed its tests, match its newest run).
- A restored cache holding GitHub's lt 1.0.1 is replaced by pak, which wants an identical version. If the row still reads `Github`, delete no cache: say in the PR body and the report that CI did not test CRAN's lt, and stop.
- The same `pkg_deps` assertion with `"NewGraphEnvironment/chef@106-backlog-move-13-lt-from-cran"` in place of `"local::."` exits 0 (the route the README's install line takes).

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
