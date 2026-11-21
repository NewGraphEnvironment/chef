# Progress — Backlog move 1: the pkgdown site, a Get started article and the README (#53)

## Session 2026-11-21

- Plan-mode exploration — phases approved by user
- Created branch `53-backlog-move-1-the-pkgdown-site-a-get-st` off origin/scaffold
- Scaffolded PWF baseline from issue #53 with approved phases
- Next: start Phase 1

### Phase 1: the site (#43)

- `_pkgdown.yml` (url, reference index in four groups), `DESCRIPTION` `URL`, `.github/workflows/pkgdown.yaml` (push to main, scaffold and this branch until Phase 5), `CLAUDE.md` and `dev/dev.R` step 3.
- `pkgdown::check_pkgdown()`: no problems. `build_site()` in a scratch copy without `CLAUDE.md`: root pages 404, authors, index, LICENSE, LICENSE-text (all in flows' default `allowed-pages`); no `CLAUDE*` file; 0 matches for "claude" in `search.json`.
