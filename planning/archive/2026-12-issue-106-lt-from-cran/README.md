## Outcome

chef now takes lt from CRAN: `DESCRIPTION` drops `Remotes: yihui/lt` and needs `lt (>= 1.0)` (#80), with a NEWS bullet and the research file's Imports bullet to match. The forwarder issues in the fpr and staticimports repos were edited so their lt sentences hold before and after the merge. No R code changed. Three `/code-check` rounds over the branch were clean.

## Measurement

With lt 1.0 and xfun 0.64 from CRAN in a scratch library, `devtools::test()` gave `FAIL 0 | WARN 13 | SKIP 1 | PASS 1003` both before and after the edits (2026-12-22), and `pak::pkg_deps("local::.")` resolved lt 1.0 from CRAN. CI on `main` had already run lt 1.0's R code from GitHub, but not its JavaScript and CSS: CRAN ships them minified (`www/lt-interactive.js` is 28,480 bytes there, 77,951 at the GitHub release commit), so the scratch-library runs are what tested the CRAN build before the PR.

Closed by: the pull request for branch 106-backlog-move-13-lt-from-cran
