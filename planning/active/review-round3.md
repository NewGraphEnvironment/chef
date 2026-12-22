## Checklist read

- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), plus "Documentation Staleness" and "Do not write to an artifact a human is testing on"; the other headings under "Rules that stand alone", Security, and Spreadsheets and PDFs not opened.
- `code-check-r.md`: "pak Behavior", "Reproducibility", "Two repos pinning the same remote at different tags is an unsolvable install", "`package_version()` errors on a pre-release version string", "`load_all()` refuses an installed dependency below the `Imports:` floor"; the rest not opened.
- `code-check-shell.md`: none opened (the diff changes no script).
- `code-check-spatial.md`: none opened (the diff uses no spatial tool).
- index, diff and changed files read from file (the changed-files copy by outline; the diff carries every changed line).

## Clean

No issues found.

Checked against source:

- lt 1.0: on CRAN, published 2026-12-19, imports `xfun (>= 0.64)`; CRAN's archive holds nothing between 0.5 and 1.0. Posit's noble index lists lt 1.0 and xfun 0.64.
- Run 50951804950 (`main`, 8843a39): lt 1.0.1 from `yihui/lt@9067a5c`, `FAIL 0 | WARN 13 | SKIP 3 | PASS 992`.
- The bullet narrowed by an earlier round ("CI has already run lt 1.0's R code"): `R/` in CRAN's 1.0 tarball is identical to 5b2ce67; 9067a5c is one commit ahead, `DESCRIPTION` +1 -1 and `NEWS.md` +3; `lt-interactive.js` is 28,480 bytes from CRAN and 77,951 at 5b2ce67. The local suite on a copy of HEAD with CRAN's lt 1.0 and xfun 0.64 exited 0 with one skip (Linux-only `$TMPDIR` check), so the headless Chrome tests did run CRAN's assets.
- `pkgdepends::installedok_remote_cran` requires an identical version.
- Tags v0.2.0 to v0.4.2 and `origin/main` carry `Remotes: yihui/lt` and the 0.5.32 floor. Outside `planning/`, the only remaining statement that lt is installed from GitHub is the historical 0.2.0 NEWS entry.
- fpr#143 and staticimports#23: the lt sentences hold before and after the merge.
- Private text in the added lines (home paths, host names, private repository names): nothing beyond the accepted home-relative paths in `planning/active/progress.md`.
