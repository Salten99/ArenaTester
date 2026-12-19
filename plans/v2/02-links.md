# Stage 2c: links and conflicts

Done 2026-12-19 (plan Part 6). Every "Needs from other branches" line in the tickets now names the exact ticket that decides it.

## How the map is linked
- **Links:** about 316 cross-branch needs, each pointing at a ticket id. Full tables by source branch: [map/links-01-12.md](map/links-01-12.md), [map/links-13-23.md](map/links-13-23.md), [map/links-24-34.md](map/links-24-34.md). Every need in one list: [map/needs.md](map/needs.md).
- **Loops broken:** the links first formed 16 circles (A waits for B, B waits for A). 36 weaker edges became `Informs:` lines ("read it, but it does not block"), keeping the broader decision first. Each move and its reason: [map/links-fixes.md](map/links-fixes.md). `map/check_links.py` and a full check of every id both report 0 cycles, 0 unknown ids, 0 links to closed duplicates.
- **Missing deciders:** 20 needs had no ticket. 3 were folded into an existing ticket's question; 13 new tickets were written (07-09, 08-20, 13-09, 14-13, 17-14, 17-15, 17-16, 18-27, 19-14, 21-13, 21-14, 26-09, 31-11); the rest link to those. Details in [map/links-fixes.md](map/links-fixes.md).
- Links to the six closed duplicates were moved to the ticket that holds each question.

## Conflicts and how they were settled
Put to the user on 2026-12-19 (ledger D154-D157):

| Conflict | Tickets | Ruling |
|---|---|---|
| Generated sound and AI music offered, against the no-generated-assets rule | 24-06, 25-04, 25-05, 20-06 | **D154:** no generated assets of any kind, sound and music included. The generated options came out; 20-06 now asks only which files count as generated. |
| Tickets offering to build before the map is closed | 18-25, 23-01 (D86), 33-10 | **D155:** they plan build order only; nothing is built before every ticket is closed. D86 is marked overtaken in 23-01. |
| Cut modes still listed in UI tickets | 26-01, 26-02 (25-02 lists none) | **D156:** no screens or music for Jail, Practice or Custom battle; their code is 03-02's question. |
| Shelved gods' status rows "parked" in data | 11-02, 20-10 | **D157:** keeping data on disk is a code question for 11-02 and 29-07, not a scope conflict. |

Settled from facts already decided (no new question): 34-06 now notes that the three-runs gate is dropped (R2-6); 27-03 notes that any action with no gamepad button falls short of the gamepad target (R2-11); 33-02 notes that there is no deadline (Q7), so milestones are an order and dates are the user's choice. 09-06 and 12-08 asked the same fists question: 12-08 was already closed as a duplicate. 23-12's old-ticket-36 link: both possible targets were merged into 33-10.

Left open on purpose, linked rather than conflicting: 03-03 (race rule D72) and 12-05 (race in the pre-run pick); 03-04 and 05-04 (Play wave count); 06-13 and 07-08 (the mount through the spyglass).

## Scope check against the brief
After the rulings above, no open ticket offers multiplayer, translation, consoles or mobile, mod support, publishing, the cut modes, the shelved gods as playable, generated assets, or building before the map is closed.
