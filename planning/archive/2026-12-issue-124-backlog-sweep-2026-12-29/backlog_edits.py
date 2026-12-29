#!/usr/bin/env python3
"""The backlog pass of 2026-12-29, as edits on planning/backlog.md.

Usage: backlog_edits.py <file>. Edits the file in place. Each anchor must match exactly once;
a file that already holds the pass is refused. On any refusal nothing is written, exit 1.
"""
import sys

VERIFIED = (
    "**Verified:** 2026-12-29 against 7 open issues · **Produced by:** a read of the open issue the file did not "
    "place (#122, split from move 16) and its comments (none), and the singles' activity since the last pass (none) · "
    "#122's premise read on CRAN and in lt's development version on 2026-12-29: CRAN has lt 1.0, published on "
    "2026-12-19, and lt's development version (1.0.3, its NEWS headed 1.1) holds the change that takes the tags out "
    "of raw-HTML cells in the CSV (its export script leaves character references such as `&amp;` as written), so #122 "
    "waits on a release · the text #122 edits (the limit in `chf_lt()`'s help page and the "
    "table in `research/table-functions.md`) read on `origin/main`, where move 16 wrote it · what lt changed since 1.0: its "
    "export script, two lines of `lt.js`, and its documentation and tests, and neither its filters nor its icons, which are "
    "still unencoded · move 16 merged on 2026-12-29, between this pass's report and its writing, and closed three of the "
    "7 · the research check: no file flagged at the report; `research/table-functions.md` flagged at 3,458 words once "
    "move 16 had merged, with no issue filed for it yet, so the next pass proposes one · open issues and pull requests "
    "searched in lt, and across the organisation for `chf_lt` and `lt_html`: nothing in flight edits the files #122 "
    "names · the sweep's own issue, "
    "#124\n\n"
)

MOVE = (
    "| - [ ] 17 | #122 | 22: chf_lt() requires the lt release that takes the tags out of HTML cells in the CSV (1 issue) | "
    "**waiting** on a CRAN release of lt after 1.0 whose NEWS says CSV exports turn raw-HTML cells into text | A | — | "
    "sonnet |\n"
)

ORDER = (
    "| 22 | #122 | The CSV of an HTML column: #122 | 1 | — | likely | waits on an lt release on CRAN; "
    "its own issue is its umbrella, being one issue |\n"
)

SECTION = """### 22. The CSV of an HTML column

- [ ] Carried by move 17, #122

**Touches:** `DESCRIPTION`, `R/chf_lt.R`, `man/chf_lt.Rd`, `research/table-functions.md`, `NEWS.md`

#122: with lt 1.0, the floor in `DESCRIPTION`, the CSV downloaded from a `chf_lt()` table gives a column shown with `lt::lt_html()` as its HTML source. lt's development version takes the tags out and leaves character references as written, so a cell whose source is `Smith &amp; Sons` still reads `Smith &amp; Sons` in the CSV. Once a release with that change is on CRAN, the batch raises the floor to it, cuts the CSV sentence of the limit in `chf_lt()`'s help page (the bullet on a column shown as HTML) down to what the CSV still carries with that release, or out if nothing, and adds a `NEWS.md` bullet. In `research/table-functions.md` it brings up to date the entry "A column shown as HTML" (the versions and dates read, its table, and the sentence on which release chef will require), the Imports line, which says lt 1.0 or later, and the dates in the `**Verified:**` line. The wait is checked by hand: the version `https://crandb.r-pkg.org/lt` gives is above 1.0, and that release's NEWS says its CSV export turns raw-HTML cells into text (its wording may change before the release; the browser read below decides). Move 16 wrote the bullet and the table it edits. Done when `DESCRIPTION` requires that release, #115's reprex with a cell holding `&amp;` added, read in a browser against that release, gives a CSV holding `a` and `b` and no tag, `chf_lt()`'s help page and `NEWS.md` say what that read shows, the result is noted in `research/table-functions.md`, and `R CMD check` passes with lt from CRAN. The filters are not part of it: #115 was answered at move 16's plan gate, and chef leaves them to lt. No gate. Members: #122.

"""

CLOSED = "".join(
    f"- #{n}: closed 2026-12-29, done: move 16's pull request (PR #123) merged.\n" for n in (115, 116, 120)
)

EDITS = [
    ("the Verified block", "How to use this file: `/backlog-sweep` writes it.", VERIFIED, "before"),
    ("the Moves row", "\n\nNo tracks.\n", "\n" + MOVE.rstrip("\n"), "before"),
    ("the Order row", "\n\n### 1. Published docs\n", "\n" + ORDER.rstrip("\n"), "before"),
    ("batch section 22", "\n## Singles\n", "\n" + SECTION.rstrip("\n") + "\n", "before"),
    ("the closed issues", "- #46: closed, merged in PR #52.", CLOSED, "before"),
]

DONE = ["| - [ ] 17 |", "| - [x] 17 |", "\n### 22. ", "**Verified:** 2026-12-29 "]


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: backlog_edits.py <file>")
    path = sys.argv[1]
    with open(path, encoding="utf-8", newline="") as f:
        text = f.read()
    bad = [f"already there: {d.strip()!r}" for d in DONE if d in text]
    bad += [f"{name}: its anchor matches {text.count(a)} times, not once" for name, a, _, _ in EDITS if text.count(a) != 1]
    if bad:
        print("REFUSE: nothing written\n  " + "\n  ".join(bad))
        return 1
    for _, anchor, new, _ in EDITS:
        text = text.replace(anchor, new + anchor)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)
    print(f"EDITED: {len(EDITS)} edits in {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
