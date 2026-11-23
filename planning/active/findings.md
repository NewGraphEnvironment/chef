# Findings — Going public: release, README, ecosystem row and a private-reference sweep (#68)

## Issue context

**If we do it:** chef becomes a public package that anyone can install and that our public packages can import without reaching into a private repo. **If we never do:** every public package that wants chef's functions copies them or depends on a private repository, which an outside user cannot install.

## Going public (the owner, 2026-11-23)

The owner wants chef public. Before the flip, each of these holds:

- [ ] a tagged release, and a GitHub release for it
- [ ] a README a stranger can start from: what chef does, how to install it, one runnable example, and links to its pkgdown site
- [ ] a row in the org's ecosystem registry with its public visibility (the owner's PR there)
- [ ] the repo written public-safe: `.claude/visibility` set to `pre-public`, `CLAUDE.md` rebuilt with `/claude-md-init --public-clean`, and no `comms/` directory
- [ ] a sweep of the repo's issues, PRs, commit messages, NEWS and roxygen for private repo names, hosts, client or project identifiers and links to private repos (the feature-workflow convention's public-repo rule), each hit rewritten; edit history that carries one is listed for the owner to delete in the web UI
- [ ] pkgdown deployed from `gh-pages`, never the branch root

The flip of the repo's visibility on GitHub, and deleting leaked revisions, are the owner's.

## Measured at planning (2026-11-22)

- GitHub: `visibility: private`, `default_branch: main`, homepage
  https://www.newgraphenvironment.com/chef/; Pages source `gh-pages` at `/`, legacy build;
  0 releases, no tags; `main` holds only the initial commit, `scaffold` is the integration
  branch (316 commits).
- `.claude/visibility` reads `public`, tracked since the scaffold commit.
- No `comms/`. `DESCRIPTION` version 0.0.0.9000; no `CITATION.cff`.
- Repos chef's tracked text names by URL or `<repo>#N`: chef, fpr, staticimports, flows,
  pagedown, quarto-cli, orange-book, all public. No reference to the private conventions repo outside CLAUDE.md.
- Local paths in five archived review files; a login label in two archived progress files.
  No tracked binary (168 files under `research/table-engine/out`) carries a local path.

## Measured at the build (2026-11-23)

- The GitHub-side sweep's first run reported 0 hits because a GraphQL node-limit error was
  swallowed as a missing number; it now exits on any error but a missing number, and reads all
  68 numbers. Its first host pattern missed a label after `_`; widened.
- Current hits found: the conventions repo named in #36, #44, #61 and #68, and a host label in
  the coordinator's in-flight comment on #68. None in titles; no PR reviews exist.
- Tracked PDFs under `research/table-engine/out/typst/` are not seen as binary by `git grep -I`;
  every text sweep excludes `*.pdf`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| GraphQL: `requesting up to 1,000,000 possible nodes`, swallowed into "0 hits" | Smaller pages; any error but a missing number is fatal |
| Python `index('## Open decisions')` hit an inline mention and cut the gate decisions | Restored from HEAD; anchored the match to a heading line |
