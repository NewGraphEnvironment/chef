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


## Decisions

The owner, 2026-11-23, at the plan gate: build it, with these answers.

- 1 Git history (before Phase 1 commits): a, leave history as it is
- 2 The coordinator's in-flight comment on #68: a, delete the comment
- 3 Three false positives at the release PR's public scan: a, accept as binary noise


## Errors Encountered

| Error | Resolution |
|-------|------------|
