# Code check, round 3 (branch `85-backlog-move-9-go-public` against `origin/main` at 98d71fb)

## Checklist read

- `code-check.md` (read by heading): the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness". Not read: the other 24 headings.
- `code-check-r.md` (read by heading): "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`.Rbuildignore` has no comment syntax — every line is a live regex". Not read: the other 134 headings.
- `code-check-shell.md` (read by heading): "A verification command can be shadowed by a shell function or alias". Not read: the other 76 headings.
- `code-check-spatial.md`: no heading names a tool, shape or pattern this diff uses; none read (101 headings).

## The mechanism behind round 1's defect

Hand-written prose on this branch translates each private repository into words ("the conventions
repo"), but that translation only covers text the author composes. Text carried in from a tool,
such as an error message, a file path, a script or function name, a URL or a commit subject, arrives
with the private name still inside it, and the one mechanical gate downstream (the push scan) reads
the conventions repo's name as an ordinary word and does not refuse it. Round 1's row was exactly
that: an error-message paraphrase that kept the repo name from the path in the error. Nothing
mechanical stood between it and the public tree. Only an explicit grep did, and that grep had not
been run yet. In code-check terms this is "A guard's scope, escape hatches, and remedies": the
scan's word-partition is an escape hatch that covers this one name.

## Where the mechanism reaches, and each check

The private list: `gh repo list NewGraphEnvironment --visibility private`, 77 names once chef is
dropped. (The `orgs/…/repos` endpoint in the brief answered 404 with this token, so the user-level
listing stood in for it.) Each scan matched whole words without regard to case, and its positive
control was the full `CLAUDE.md`, where it hit 6 names on 37 lines, all in the generated text below
the marker.

1. **Added lines of the branch** (`git diff origin/main...HEAD`, 271 `+` lines: CLAUDE.md, the
   workflow and dev.R comments, `.claude/*`, all six `planning/active/` files): 0 hits. A second,
   stricter pass also found 0. It stripped `-`, `_`, `.` and spaces from both sides and matched
   substrings of names five characters or longer, so it catches a name embedded in a path or
   identifier or spelled with the other separator.
2. **The branch's commit messages** (7 commits, `origin/main..HEAD`), which become public history
   at the merge: 0 hits on either pass.
3. **Quoted machine text in the added lines**: script and function names (`gh_repo_private_names_for`,
   `check_public_render.sh`, `ci_skip.sh`, `push_refs_check.sh`, `filter_conventions.sh`), skill
   names, the `FileNotFoundError` row, the `git grep` and `git log --grep` command lines, and the
   `templates/pkgdown.yaml` reference in `dev/dev.R`. None carries a repository name.
   `skills/_shared/filter_conventions.sh` is accepted.
4. **URLs and `owner/repo` forms** in the added text, the commit messages, `pkgdown.yaml`, `dev/dev.R`
   and the text above the `CLAUDE.md` marker: only `NewGraphEnvironment/chef` (the repo itself) and
   `NewGraphEnvironment/flows` (public, checked) appear. The other org repos `CLAUDE.md` names are
   below the marker and public.
5. **Issue references**: every `#N` in the added text and the commit messages (#43, #56, #68, #82,
   #85) resolves to a chef issue about this work or one it cites. No `name#N` form appears.
6. **Commit SHAs**: none of the 14 SHAs cited in the added text or the messages is a commit whose
   message names a private repository. Those commits were recomputed locally against the 77 names,
   and their list stays out of this file.
7. **Local paths and hosts** in the added text and messages: the only path-shaped hits are the
   generic `/Users/[a-z]` regex in a quoted command and `.claude/settings.local.json`, a filename.
8. **Touched or described tracked files, as they stand**: the text above the `CLAUDE.md` marker,
   `.github/workflows/pkgdown.yaml`, `dev/dev.R`, `.claude/settings.json`, `.claude/visibility`,
   `planning/backlog.md`, `.Rbuildignore`, `README.md`, `DESCRIPTION`, `NEWS.md` and
   `planning/active/*`: 0 hits. The `CLAUDE.md` marker line itself carries the conventions repo's
   name in capitals. It is unchanged context that the org's tooling writes and keys on, inside the
   accepted generated text, so it is not flagged.
9. **Wider control, the whole tracked tree except `CLAUDE.md`**: the only hits are in
   `planning/archive/` files this branch neither touches nor describes. Each is an ordinary English
   word, or a quotation of a conventions heading name, that happens to match a private repository's
   name. None is a reference to a repository.

## Clean

No issues found.

index, diff and changed files read from file
