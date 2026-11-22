# Code-check round 4: branch 53 (da1cda5...a2ccf67)

Note: the prompt's `diff.txt` predates rounds 1-3 (it still shows the one-line `git status` guard and the `chef` install line). Everything below was read from HEAD a2ccf67, in a detached worktree that has since been removed.

## Checklist read

- **code-check-r.md**: read 10 headings in full:
  - "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"
  - "A `data-raw/` script must load the source tree, not the installed package"
  - "Regenerated binaries churn git even when nothing changed"
  - "Reproducibility"
  - "A duplicate knitr chunk label fails the build, and reading the diff will not find it"
  - "`R CMD build` ships every top-level directory not in `.Rbuildignore`"
  - "`R CMD build` ships the `.git` FILE when you build from a worktree"
  - "`.Rbuildignore` has no comment syntax — every line is a live regex"
  - "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"
  - "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"
  - "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"

  Not read: 119.
- **code-check-shell.md**: read 2 headings in full: "Git plumbing calls whose default answers a different question" (the script's `git status` flags) and "`gh` CLI" (dev.R's `gh api` line). Not read: 71.
- **code-check-spatial.md**: read 0, because nothing in the diff is spatial. Not read: 96.
- **code-check.md**: read the prose of the `## Mechanisms` H3s (table rows skipped). The closest reading went to:
  - "A guard that fails toward pass": every paragraph, especially "Where the guard sits", "Defaults and normalisers" and "Provenance, and repair"
  - "Verification that reads its own output"
  - "A guard's scope, escape hatches, and remedies", including its closing paragraph on ending by enumeration

  Skimmed: the other Mechanisms H3s. Not read: the 24 standalone and security H3s.

## Enumeration: every claim about state, checked

**Probes run.** All of these ran in a detached worktree of a2ccf67, which has since been removed:
- chef installed to a scratch library (`R CMD INSTALL --library=<scratch>`), with `R_LIBS` pointing there
- `pkgdown::check_pkgdown()`
- `pkgdown::build_article("chef")`, `build_home()`, `build_news()` and `build_404()`, with `CLAUDE.md` removed first, as flows does
- `git status` with an untracked `.Rprofile` and an untracked `data/x.rda` in place
- `Rscript` with and without `--vanilla`
- the `gh` and `curl` reads listed in the table

| # | claim | file:line | source checked | verdict |
|---|---|---|---|---|
| 1 | `git()` stops when git fails, so a failed `git status` cannot read as a clean tree | data-raw/vignette_paged.R:25-31 | code, `attr(out, "status")`; the rule in code-check-r.md | holds (round 1 fix) |
| 2 | the sha is one 40-hex commit before anything loads | :42-43 | code | holds |
| 3 | untracked files count where `load_all()` and the helper read them (R/, inst/, the tests) | :32-36 | probe: an untracked `R/zzz.R` shows; `pkgdown/favicon/*` does not | holds (round 3 fix), for the set the comment names |
| 4 | "Run … on a clean tree, so the commit it records is the code it ran", with the command `Rscript data-raw/vignette_paged.R` | :13-15, :39 | probe: an untracked root `.Rprofile` (not gitignored) setting `chef.font_paged` passes both `git status` calls, and `Rscript` sources it (`getOption` gives 12; `--vanilla` gives unset). An untracked `data/` also passes, and `load_all()` loads it | **fails: finding 1** |
| 5 | nothing is written unless every id prints and no row splits | :12, :53-71 | code order: `ids_missing()`, `rows_split()` and `stopifnot(max(pages) …)` all come before `dir.create()` and `pdf_convert()` | holds |
| 6 | the word-level id check is stronger than a substring search | :52 | data: 3 ids appear in comments, as `6432.`, `7924.` and `57681)`. A PDF word keeps the punctuation, so none matches as a whole word | holds for this data |
| 7 | the recipe is a letter page, 30 mm margins, a 10 pt body, `chrome_print()` | :3-5 | `helper-render.R:56-61, :109` | holds |
| 8 | 110 dpi gives a letter page 935 px wide | :21 | 8.5 x 110 = 935 | holds |
| 9 | "Needs Chrome, pagedown, bookdown, pdftools and xml2" | :17 | the script also calls pkgload, withr and rmarkdown | holds as a non-exhaustive list; a missing one errors loudly. Not a finding |
| 10 | `system.file()` and `chef::` reach the source tree under `load_all()` | :45-49, helper :23, :50 | pkgload's shims are on the search path; `chef::` resolves to the loaded dev namespace | holds |
| 11 | provenance: commit 58f87a8 is the code that ran; 120 rows; table pages 3-16 | paged-provenance.dcf | `git diff --stat 58f87a8 HEAD -- R inst tests data-raw DESCRIPTION NAMESPACE` changes only the script's guards. `ids_missing` is in 58f87a8's helper | holds |
| 12 | 120 rows, 13 columns; 14 pages; two figure files; 9 and 11; console reads "web" | vignettes/chef.Rmd:41-47, 66-72, 89-91, 133-150 | each has a `stopifnot()`; the rendered article prints `120 13`, `"web"`, `11` and "All 120 rows print, on 14 pages" | holds |
| 13 | Tables and figures are numbered; the caption is shown with its table | chef.Rmd:49-59, 74-80 | built article: "Table 1:", "Table 2:", "Figure 1:", "Figure 2:"; the `caption-side` rule is present; the images are copied to `articles/figures/` | holds |
| 14 | on a web page the table sits in a scroll box | chef.Rmd:51 | `R/chf_kable.R:204-205` (`scroll <- !paged`) | holds |
| 15 | `\@ref(tab:` plus the label refers to the caption | chef.Rmd:52-53, 112 | `?chf_kable`, `?chf_dt`; the built page shows the literal in `<code>`, not a broken ref | holds |
| 16 | the header repeats and no row splits between pages (figure 2 caption) | chef.Rmd:78 | `paged-2.png` read: the header is at the top of page 2; `rows_split()` is 0 | holds |
| 17 | `chf_dt()`: a filter per column, Excel and CSV buttons, the first **three** columns frozen, a caption bookdown numbers | chef.Rmd:94-97 | `R/chf_dt.R:75, 117-118, 144-145, 97-100` | holds today; "three" has no `stopifnot()` (finding 2) |
| 18 | `chf_caption()` with `label` names the table's chunk | chef.Rmd:103-104 | `?chf_caption` | holds |
| 19 | `chf_output()` reads paged, web or Shiny from the knit | chef.Rmd:108-110 | `R/chf_output.R:34-53` | holds |
| 20 | `chef.font_paged` / `chef.font_web` default to 9 and 11 | chef.Rmd:122-127 | `R/chf_font.R:100-105` | holds |
| 21 | `renderDT(server = FALSE)` exports every filtered row | chef.Rmd:152-153 | `?chf_dt`, lines 30-32 | holds |
| 22 | the limits: #12; a too-wide table warns and breaks words; a too-tall row starts a page and warns; Helvetica, 1.3, 9 pt, 30 mm, `chef.width_paged` / `chef.height_paged` in px; #51; `cache = TRUE` | chef.Rmd:166-177 | `?chf_kable` (`R/chf_kable.R:31-115`); #12, #51 and #60 are OPEN | holds |
| 23 | the source is PSCIS, `WHSE_FISH.PSCIS_ASSESSMENT_SVW` | chef.Rmd:179, README.Rmd | `inst/testdata/README.md`; the catalogue URL answers 200 | holds |
| 24 | no duplicate chunk labels (the shown ```` ```{r crossings}`r ''` ```` is not a chunk) | chef.Rmd | label list; the build succeeded | holds |
| 25 | install from `@scaffold`; "on the `scaffold` branch until its first release" | README.Rmd:34-38 | round 3: `scaffold` exists and carries a DESCRIPTION; README.md matches README.Rmd | holds (round 2 fix) |
| 26 | the NEWS and Get started URLs | README.Rmd:38, 70 | the built site writes `news/index.html` and `articles/chef.html` | holds once deployed (Phase 5) |
| 27 | pagedown 0.21 or later | README.Rmd:39 | `R/chf_output.R:38-46`; DESCRIPTION | holds |
| 28 | "assessed in 2019"; `scroll = FALSE` gives no scroll box | README.Rmd:43-52 | rows 1-3 are 2019-07-09; `chf_kable.R:218` | holds |
| 29 | the README figure is the table's first page, 13 columns, rows whole | README.Rmd:26-29 | `paged-1.png` read; `file.copy(out[[1]], …)` | holds |
| 30 | root pages pass flows' allowlist (404 authors index LICENSE LICENSE-text) | workflow; flows | built root pages: 404, authors, index, LICENSE, LICENSE-text | holds |
| 31 | `check_pkgdown()` passes; every export is in the reference index | _pkgdown.yml | run: "No problems found" | holds |
| 32 | flows deploys on every event but a pull request; dispatch from any branch once the file is on main; each event deploys over the last | pkgdown.yaml:9-13 | flows v1: `if: inputs.deploy && github.event_name != 'pull_request'`; `deploy` defaults to true; concurrency has no cancel-in-progress | holds (round 1 fix) |
| 33 | the inputs are allowed-pages, deploy, extra-packages, runs-on, timeout-minutes | pkgdown.yaml:6 | the flows v1 `workflow_call` inputs | holds |
| 34 | the job needs `contents: write` | pkgdown.yaml:27-30 | flows header ("inherits the caller job's token permissions") | holds |
| 35 | flows removes CLAUDE.md before the build and deploys with `clean: true` | CLAUDE.md | flows v1 steps | holds |
| 36 | `main` holds only the initial commit | workflow, CLAUDE.md | round 3: `refs/heads/main` is 8e6fdbf | holds |
| 37 | dev.R is "the shared templates/pkgdown.yaml with scaffold added" | dev/dev.R:11-14 | the shared template: same jobs and permissions, `branches: [main]` | holds |
| 38 | `gh api … -f "source[branch]=gh-pages" -f "source[path]=/"` sends a nested `source` object | dev/dev.R:16 | `gh api --help` (gh 2.92.0): `key[subkey]=value` nests | holds |
| 39 | DESCRIPTION `URL`, `_pkgdown.yml` `url`: the site at www…/chef/ | DESCRIPTION, _pkgdown.yml | round 3: github.io 301s to www; `/drift/` answers 200 | holds for the domain; this site is **scheduled (Phase 5)** |
| 40 | "GitHub Pages serves the `gh-pages` branch", present tense | CLAUDE.md | Pages and `gh-pages` do not exist yet | **scheduled (Phase 5)**, not a finding |
| 41 | the repo homepage | task_plan Phase 5 | now an unticked Phase 5 box | **scheduled (Phase 5)**; the round 3 fix holds |
| 42 | `^doc$`, `^Meta$`, `^README\.Rmd$` in .Rbuildignore; `inst/doc`, `/doc/`, `/Meta/` in .gitignore | .Rbuildignore, .gitignore | anchored regexes with no comment lines; the paths are what `build_vignettes()` writes | holds |
| 43 | "A `stopifnot()` for every number the prose quotes", ticked | task_plan.md Phase 3, box 2 | chef.Rmd:96 "three columns", :168-169 "1.3", "9 pt", "30 mm" have no `stopifnot()` | **fails: finding 2** |

## Findings

- **[severity: fragile]** data-raw/vignette_paged.R:13-15 and :32-41. **The provenance guard passes on an untracked root `.Rprofile`.**
  - **What the guard promises.** The header and the error message say the clean-tree check makes "the commit it records … the code it ran".
  - **What gets through.** The documented command, `Rscript data-raw/vignette_paged.R`, sources a `.Rprofile` in the package root before the script starts. That file is code that runs, and neither `git status` call sees it:
    - the first call skips untracked files;
    - the second is scoped to R, inst, tests, DESCRIPTION and NAMESPACE;
    - `.Rprofile` is not gitignored (`git check-ignore` matches nothing).
  - **Why it matters.** chef reads options that change the print: `chef.font_paged`, `chef.width_paged` and `chef.height_paged`.
  - **Probe** (in a worktree):
    - `echo 'options(chef.font_paged = 12)' > .Rprofile`
    - both `git status` calls print nothing
    - `Rscript -e 'getOption("chef.font_paged")'` gives 12; with `--vanilla` it is unset
  - **Result.** The figures would be built at 12 px, and the dcf and the article would name a commit that does not produce them.
  - **Second gap, minor.** An untracked `data/` also passes, and `load_all()` loads it.
  - **Not affected today.** No such file exists, and the owner's `~/.Rprofile` sets no `chef.` or knitr option, so the committed figures are sound. The gap is in what the guard promises for the next run.
  - **Fix.** Either of these:
    - document and use `Rscript --vanilla data-raw/vignette_paged.R`;
    - or make `main()` refuse when `grep("^chef\\.", names(options()))` is non-empty. This also covers `~/.Rprofile` and an R session that sources the script.

    Optionally, add `data` to the scoped untracked paths.
  - **Rule:** code-check.md "A guard that fails toward pass". Its "Where the guard sits" paragraph: a comment stating a property is an unexecuted claim, so execute it over the population it quantifies over. Its "Defaults and normalisers" paragraph: an option fallback proceeds on a choice no rule made.

- **[severity: fragile]** planning/active/task_plan.md, Phase 3 box 2 (ticked), against vignettes/chef.Rmd:96. **The box says there is a `stopifnot()` for every number the prose quotes, and one number has none.**
  - **What is unguarded.** The article says `chf_dt()` freezes "the first three columns". That is `chf_dt()`'s default (`cols_freeze_left = 3`, `R/chf_dt.R:75`), and no chunk asserts it. If the default moves, the article goes stale with a green build. That is the failure r-packages.md's "Check every number the prose quotes" exists to stop.
  - **Lower risk.** "1.3", "9 pt" and "30 mm" (chef.Rmd:168-169) restate `?chf_kable` constants; they are lower risk, but are also unguarded.
  - **Fix.** Add `stopifnot(formals(chf_dt)$cols_freeze_left == 3)` to a hidden chunk, or reword the box to what is actually guarded.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (enumerate every claim a diff makes and execute it). No narrower heading fits.

**Earlier fixes.** Rounds 1-3 hold: the `git()` status check, the workflow comment on deploying events, the `@scaffold` install line, the homepage box moved to Phase 5, and the scoped untracked check, for the set its comment names.

**Scheduled for Phase 5, not findings:**
- Pages serving `gh-pages` at www…/chef/ (CLAUDE.md, DESCRIPTION, `_pkgdown.yml`)
- the NEWS and Get started links resolving
- the repo homepage
- removing the feature branch from the push trigger

**Side effect of this review.** `pkgdown::init_site()` in the probe worktree built favicons, which sends the logo to pkgdown's favicon service. The files went only into the temp worktree, which has been removed; nothing was written to the checkout except this file.
