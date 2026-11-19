# Findings — chf_kable(): a col_width_min outside the table's columns stops with kableExtra's error (#33), with #32

## Issue context: #33

If we do this, a `col_width_min` naming a column the table does not have stops with a message naming the argument; if we never do, the caller gets kableExtra's `attempt to select less than one element in get1index <real>`, which names nothing they passed.

## What

`chf_kable(dat, col_width_min = c(0, 99, NA))` passes the vector straight to `kableExtra::column_spec()`, which errors with `attempt to select less than one element in get1index <real>`. The same happens in every output and at every type size, so it is raised before any of chef's measuring. Found by an edge-input sweep in the #13 code check; identical on `scaffold` before #13, so not a regression.

## Options

- Check `col_width_min` in `chf_kable()`: whole numbers within the table's columns, no NA; stop naming the argument otherwise.
- Drop the columns that do not exist, with a warning.



## Order

Decided by the owner (2026-11-19): #34 shipped alone (PR #39, merged into `scaffold` 2026-11-18). **#33 and #32 are one move: one plan, one PR into `scaffold`, started with `/planning-init 33`.** #33 changes `R/chf_kable.R`'s argument checks; #32 changes `tests/testthat/helper-render.R`'s `render_chf_kable()`, which #34 has since given `before`, `toc` and `intro` arguments, so build on those. Suggested model: opus. #12 (List of Tables) follows this move, since it also changes `R/chf_kable.R`.

(Earlier, from the 2026-11-17 backlog pass: one move with #34, #33 and #32, started with `/planning-init 34`.)

## Issue context: #32

**If we do it:** running the paged render tests on a Mac stops piling Chrome scratch directories into the per-user temp dir. **If we never do:** every local `devtools::test()` adds two or three more; R CMD check never sees them, so nothing fails, and the folder just grows (452 on one machine, 2026-11-17).

## What

`render_chf_kable()` (`tests/testthat/helper-render.R`) runs `pagedown::chrome_print()` with `TMPDIR = tempdir()` (#16), which confines Chrome's `com.google.Chrome.*` scratch directories on Linux. macOS Chrome ignores `$TMPDIR` and writes them to the per-user temp dir (`getconf DARWIN_USER_TEMP_DIR`), and `chrome_print()` kills Chrome before Chrome can remove them. Each holds a `SingletonSocket` and `SingletonCookie`; `chrome_chrome_url_fetcher_` and `Unpacker_BeginUnzipping` dirs join them. See `research/chrome-print-temp-files.md`.

## Done when

- [ ] A paged render on macOS leaves no new `com.google.Chrome.*` in the per-user temp dir, measured by listing it before and after one `render_chf_kable(..., "paged")`. Candidates: Chrome's macOS temp-dir override, if it has one (unverified), with a short path, because the singleton socket path is capped at 104 bytes on macOS; or removing, after the print, only the directories created during it.



## Order

Decided by the owner (2026-11-19): #34 shipped alone (PR #39, merged into `scaffold` 2026-11-18). **#33 and #32 are one move: one plan, one PR into `scaffold`, started with `/planning-init 33`.** #33 changes `R/chf_kable.R`'s argument checks; #32 changes `tests/testthat/helper-render.R`'s `render_chf_kable()`, which #34 has since given `before`, `toc` and `intro` arguments, so build on those. Suggested model: opus. #12 (List of Tables) follows this move, since it also changes `R/chf_kable.R`.

(Earlier, from the 2026-11-17 backlog pass: one move with #34, #33 and #32, started with `/planning-init 34`.)

## Errors Encountered

| Error | Resolution |
|-------|------------|
