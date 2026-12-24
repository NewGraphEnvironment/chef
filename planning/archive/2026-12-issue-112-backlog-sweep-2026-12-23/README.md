## Outcome

The 2026-12-23 backlog sweep, built from its parked plan through the coordinator's plan gate (0 closures). `planning/backlog.md` places all 4 open issues again: #111 (`chf_lt()` icons draw as grey squares in a self-contained page) became move 15 (umbrella #113, batch 19, model `sonnet`), #12 and #36 stay singles, and nothing closes but this sweep's own issue. `next` names `/planning-init #113`. The code check took six rounds, and every finding was of one kind: a claim, or a check, whose evidence could not tell it from a rival reading. A probe printing two `chf_lt()` tables could not separate "the first lt table" from "the first interactive lt table" (it is the latter). A browser check that the computed `mask-image` is a `url(...)` reads the same whether the icon's SVG loads. An SVG round-trip clashed with the quoting the batch prescribes. Gate option (a)'s "does nothing once lt ships encoded icons" was false for the encoding as first written. And section 19 credited #111 with two asks its body does not make. Lesson: before writing a claim or an acceptance check into an umbrella, name the rival reading and check that the evidence tells them apart. `planning/backlog.md` and #113 carry the corrected text; the report and draft kept here do not, and `findings.md`'s `## Correction` sections record each change.

## Measurement

- Re-list at the build: 4 open against 4 frozen (#12, #36, #111, #112); coverage: all 4 placed, #112 exempt by number; scan clean; tick of move 15 on a copy clean; `lanes` prints nothing.
- With lt 1.0 and chef 0.4.3, each case a fresh knit: a bare `lt::lt()` table printed first holds 0 icon URLs and the `chf_lt()` table after it 5; an `lt::lt_interactive()` table printed first holds the 5 and the `chf_lt()` table after it 0. lt's `lt-interactive.css` holds five SVG URLs, three as `background` and two as `mask`.
- In headless Chrome a div masked with a data URL whose SVG root is misspelt computes `mask-image: url(...)`, while loading the same URL as an `Image()` fails.
- Code check: 6 rounds (findings 0, 1, 1, 3, 1, 0); round 4's two Done-when findings were inside round 3's fix; round 5 enumerated 86 claims in the 12 added backlog lines, #113's body and this plan's copies of them.

Closed by: the pull request for branch 112-backlog-sweep-2026-12-23
