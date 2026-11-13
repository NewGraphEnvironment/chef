# Code-check round 3: #6 `chf_output()`

Diff: `git diff 2fcebf8...HEAD -- . ':(exclude)planning'` at `1c5f521`.

## Checklist read

- **code-check.md** (38 H3s): I read the prose of all 14 H3s under `## Mechanisms`, without the table rows or evidence blocks: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. I did not read the other 24, which are standalone rules and security rules that do not touch this diff.
- **code-check-r.md** (121 H3s): I read 9 in full: Tests that silently do not run; testthat counts an uncaught error under `error`, not `failed`; A `skip_if_not()` skips only its own `test_that()` block; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; `package_version()` errors on a pre-release version string; `tryCatch(warning = )` DISCARDS the value the expression produced; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; A `function(...)` mock hides arguments the real callee no longer accepts; `load_all()` refuses an installed dependency below the `Imports:` floor. I did not read the other 112.
- **code-check-shell.md** (71 H3s): I read none. The diff contains no shell, and I did not read 71.
- **code-check-spatial.md** (94 H3s): I read none. The diff has no spatial code, and I did not read 94.

## The mechanism

Round 1's defect came from one value carrying two meanings. The knit option was unset, and
that meant both "this is not a paged.js format" and "this pagedown is too old to say". The
code folded both into the definite answer `"web"`. This is code-check.md "Zero-length, empty,
and unset are three different things": a value that is absent or cannot be evaluated gets
folded into the nearest definite value. It is also "A guard that fails toward pass" under
"What the guard reads", which asks for unreadable to be treated as a third state.

The mechanism reaches the diff in three places:

1. `chf_pagedown_version()` returns `NULL`, which should mean only "pagedown is not loaded".
   No test pins that it reports a loaded pagedown, so a broken reader would collapse into the
   same `NULL` without any test noticing (finding 1).
2. The `!is.null(old)` arm, which reads "pagedown not loaded during a knit" as "web". This is
   the most common path in production, and no test reaches it (finding 2).
3. "Outside any knit" means both "at the console" and "inside a paged build, before
   knitting starts". Both return a confident `"web"` (finding 3).

## Findings

- **[severity: fragile]** tests/testthat/test-chf_output.R:85-110 and R/chf_output.R:52-57: the version reader that the stop depends on is never tested.
  - **What happens:** all four stop-path tests mock `chf_pagedown_version()` itself (lines 87, 93, 99, 106). That includes "a real knit with a pagedown older than 0.21 loaded stops": the knit in that test is real, but the version detection is the mock. So no test checks that the shipped reader reports a loaded pagedown.
  - **Mutation run:** I changed line 56 `getNamespaceVersion("pagedown")[[1]]` to `NULL`, which silently disables the stop for every real old pagedown and brings round 1's defect back. The suite stayed green: `test_local`, NOT_CRAN=true, failed=0 error=0 skipped=0, n=12. Baseline was also 12/12.
  - **Fix:** replace only the outside dependency and test the shipped helper. For example, after `requireNamespace("pagedown")`, `expect_identical(chf_pagedown_version(), as.character(getNamespaceVersion("pagedown")))`.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** R/chf_output.R:35: the `!is.null(old)` arm, a web-book knit in a session where pagedown was never loaded, is not tested.
  - **Why the tests miss it:** this is the usual production path, since a gitbook build in its own R process never loads pagedown. In the render tests the `html_paged` test (line 39) runs before the `gitbook` test (line 44) and loads pagedown first. So the gitbook test always goes through the version comparison and never reaches the `NULL` arm. The unit tests mock the reader to a non-NULL value.
  - **Mutation run:** I deleted `!is.null(old) &&`. The suite stayed green (12/12, failed=0 error=0). Yet with that mutation, `options(knitr.in.progress = TRUE); chf_output()` in a session without pagedown loaded errors with `missing value where TRUE/FALSE needed`. Every gitbook build would fail.
  - **Fix:** add a test that runs with the reader mocked to `NULL` and `knitr.in.progress = TRUE`, and expects `"web"`.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/chf_output.R:31-48 (and `@return`, line 19): with `new_session: yes`, a call from a `before_chapter_script` or `after_chapter_script` during a paged build reads a confident `"web"`.
  - **Why:** under `new_session: yes`, bookdown's `scripts/render_one.R` sources `before_chapter_script` (`args[4]`) before `rmarkdown::render()`, and before `readRDS(args[2])` has loaded the pagedown format. It sources `after_chapter_script` after `render()` returns.
  - **Measured** with pagedown 0.24, bookdown 0.47 and `output_format = "pagedown::html_paged"`:
    - `new_session: yes`: the chunk read `paged`, and `before.R` read `web`, with pagedown not loaded and `knitr.in.progress` unset.
    - `new_session: no`: both read `paged`, because there the script runs inside the knit.
  - **Effect:** in the `new_session: yes` case neither the `"paged"` answer nor the old-pagedown stop can fire. A report that sets its switch once per chapter in a `before_chapter_script` would give the PDF the web book's chunks without any error. That is round 1's symptom, reached with a current pagedown.
  - **Documented, but still worth raising:** the roxygen says `"web"` "including outside any knit", and the function is described for chunks. So this is a contract edge rather than a broken code path. The tests use `new_session: no` only, so they cannot reach it.
  - **Options:** the roxygen could say it must be called from a chunk or inline expression, not from a chapter script. Or, outside a knit, the function could return a third state or stop rather than `"web"`. That is the issue owner's call.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" ; code-check.md "A guard that fails toward pass"

## Checked and clean

- **Chunks in both modes:** with pagedown 0.24, the probe book read `paged` for `html_paged` and `web` for `gitbook` under both `new_session: no` and `new_session: yes`. bookdown serialises the output format, including `knitr$opts_knit`, into the child's RDS.
- **Which pagedown formats set the option:** pagedown sets `is.paged.js` in `html_format()` only when `.pagedjs = TRUE`. Every exported format that calls it uses paged.js: `html_paged`, `html_resume`, and through `html_paged()` also `html_letter`, `thesis_paged`, `book_crc` and `jss_paged`. The one exception is `poster_relaxed`, which does not use paged.js. So the roxygen's "every other paged.js format" holds for pagedown's exports.
- **After a failed paged render:** `rmarkdown::render()` with a chunk `stop()` left `is.paged.js` NULL and `knitr.in.progress` NULL, and `chf_output()` read `web`. Nothing leaks into the session.
- **Version compare:** `getNamespaceVersion()` always yields a valid R version string, so the `package_version()` pre-release trap does not apply.
- **Test dependencies:** every `pkg::` the tests reach (`bookdown`, `rmarkdown`, `withr`, `knitr`, `shiny`, `testthat`) is declared. `local_mocked_bindings` has the `testthat (>= 3.2.0)` floor it needs.

Mutations were run in a detached worktree, since removed. chef was installed only into a scratchpad library. No repo file other than this one was changed.
