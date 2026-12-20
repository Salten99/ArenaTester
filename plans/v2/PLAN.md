# Pantheon Valley 2.0: the plan

Written 2026-12-20 at the end of Stage 4 (the deep plan's fold-back). Approved by the user on 2026-12-20 (D162). Everything here links to the file that holds the detail.

## Destination
Pantheon Valley 2.0: a playable game built to a release standard, not published (that comes later). Every mode works, there are no major bugs, play is smooth and correct, and the art and assets are at a stable point. For friends and family. Full brief: [01-brief.md](01-brief.md).

## Scope
- **In:** three modes: Pantheon Valley (an open valley run), Play (endless arena, with its Tutorial) and Field Battle (an army battle played as one soldier); Test stays as a developer tool. Today's five gods: Lord of the Forge, Warden of Winter, Storm Caller, Lord of Beasts, Dune Keeper. Windows, mouse and keys plus gamepad. Music (no voices). Destruction and modular building (the user makes the pieces).
- **Out:** multiplayer, translation, consoles and mobile, mod support, publishing; Jail, Practice and Custom battle (no screens or music, D156; their code is 03-02); the 10 shelved gods; generated assets of any kind, models, sound and music included (D154).

## How we work
- **Plan first, then build (D187, replaces D159's timing):** everything is planned in depth on [the map](map/MAP.md) first. No playtests and no building until the whole game is planned. Then each chunk is built and playtested piece by piece, and what a playtest teaches can reopen or change tickets.
- **One decision ticket per session.** Questions are multiple choice, recommendation first, with an Other box. Task and research tickets ("AFK": Claude runs them, no answer needed) run alongside.
- **Fewer sessions (D160):** "keep as built" is the first option wherever something already exists, so a branch with nothing to change closes fast. The 34 "earlier decisions" tickets are worked in batches. Sound and music are down to a handful of tickets. The asset plan is filled in from the other branches.
- **A map check after every 10 closed tickets** (R3-2). Each check also compares the open count with the last check. If the open count did not drop, the check flags it and the user decides whether to cut; a cut takes whatever serves the pillars least (D165). Each check updates the dashboard.
- Claude does the work and explains it plainly; the user decides, plays, and makes levels, maps, modular pieces, lore and some models.

## Key decisions so far
All of them are in [00-decisions-ledger.md](00-decisions-ledger.md) (D1-D161). The ones that shape the work most:
- **Stage 1 ([answers](01-stage1-answers.md)):** a game to release, published later (R2-1); merge into Pantheon Valley 2.0 (Q4); nothing off limits (Q5); 5-10 hours a week, no deadline (Q6, Q7); the Council XI gate dropped (R2-6); the look picked from a prototype (R2-9); GodsGame kept as a read-only reference (R2-8).
- **Stage 2 ([breadth](02-breadth.md)):** how far each of the 34 branches changes. Four are rebuilt (levels, art, sound effects, UI); destruction keeps its plan.
- **Stage 2c ([links](02-links.md)):** D154 no generated assets of any kind; D156 cut modes have no screens; D157 shelved data is a code question.
- **Stage 3 ([council](03-council.md)):** D158 play each mode now; D159 build as we go; D160 fewer sessions; D161 the council's fixes folded in (done; see Stage 4 below).

## Top risks and mitigations
From the council ([03-council.md](03-council.md), ranked):
1. **Planning takes 6-14 months** (the producer's estimate before the session cuts). Mitigation: D160's cuts; build as we go; measure the first 10 tickets and redo the estimate (33-11 sizes the building).
2. **Feel is decided without play.** Mitigation: the feel tickets that need a recording (06-02, 07-04, 08-06 and those waiting on them) stay open until the play phase (D187).
3. **The look never gets picked, so all the art waits.** Mitigation: 20-01 and 20-02 early, in one session. The prototype (20-03) uses licence-checked models only.
4. **Sound and music sources never close.** Mitigation: 24-05 and 25-04 can close on "none found", with silence or a Kenney stand-in.
5. **Deaths aren't logged, so the playtest log can't be trusted.** Mitigation: 34-08 (a test death) and 34-02/34-03, early.
6. **Big-file edits repeat the merge damage.** Mitigation: 29-02 (split policy) before the destruction and debris code.
7. **Gamepad layout chosen without a pad.** Mitigation: a 30-minute real-pad test before 27-03, and 27-02's docs check rerun.

## The frontier: what to do next, in order
**0. Play (D158; moved to after planning by D187).** Play one run each of Play, Tutorial, Pantheon Valley and Field Battle. In the same sitting, record the movement (06-02), the camera in first and third person (07-04) and a hit in a horde (08-06). Write down what feels good, bad and missing. This is input only; nothing is built.

**1. AFK checks (Claude, any time, in parallel), 22 tickets with nothing blocking them:**
- **Code checks:** 07-02, 08-02, 09-02, 13-04, 13-06, 14-02, 14-05, 14-09, 15-03, 17-02, 17-03, 23-11, 24-07, 26-12, 27-05, 27-08, 28-09, 29-09, 29-11, 30-04, 31-05, 34-08.
- **Planning task:** 33-11 (size estimate for building) runs once the milestones (33-02) exist.
- **Waiting for the user's review:** the findings in 20-05, 21-02, 24-05, 27-02 (rerun its docs check), 28-06 and 28-07.

**2. The earlier-decisions batch (D160), 34 tickets in about five sessions:**

| Session | Branches |
|---|---|
| Direction | 1-5 |
| Player | 6-12 |
| World | 13-19 |
| Look and sound | 20-27 |
| Making it | 28-34 |

**3. The tickets that hold up the most others:**
1. 01-02 the pillars
2. 33-03 the weekly rhythm
3. 33-04 the cut rule
4. 01-04 the smallest 2.0: the first piece to build and playtest (after 03-02)
5. 05-02 does a death end a valley run
6. 26-02 which screens 2.0 has
7. 16-07 what makes a map done
8. 29-02 when to split the big files
9. 08-21 the feel target
10. 09-03 which weapon classes stay
11. 08-19 the world pace
12. 20-01 and 20-02 the looks to prototype

**4. The first piece (D168: Play with its Tutorial).** Built once the whole game is planned (D187): build it, playtest it, fold what you learned back into the map. Then the next piece.

## Where everything is
| What | File |
|---|---|
| Where the game is today | [00-state/STATE.md](00-state/STATE.md) and the lane reports in `00-state/` |
| Every earlier plan and source | [00-sources.md](00-sources.md) |
| How this plan was made | [00-plan-for-the-plan.md](00-plan-for-the-plan.md) |
| The map: 360 tickets (346 open), the frontier, fog per branch | [map/MAP.md](map/MAP.md) |
| Coverage: 419 items, 0 gaps | [02-coverage.md](02-coverage.md) |
| Links and conflicts | [02-links.md](02-links.md), [map/needs.md](map/needs.md), [map/links-fixes.md](map/links-fixes.md) |
| Council | [03-council.md](03-council.md) and `council/` |
| Progress dashboard | https://claude.ai/artifact/6YvPuUnmv8sGPN7vBaYmEq |
| Map tools | `map/make_map.py` (index and frontier), `map/coverage.py`, `map/check_links.py` (0 loops) |

## Stage 4 changes (what the fold-back did)
- **15 new tickets:**

  | Ticket | Subject |
  |---|---|
  | 01-04 | the smallest 2.0 |
  | 03-05 | the button list |
  | 08-21 | the feel target |
  | 13-10 | navigation owner |
  | 16-07 | map done |
  | 20-11 | import rules and checker |
  | 20-12 | texture policy |
  | 24-13 | sound file rules |
  | 26-10 | valley HUD |
  | 26-11 | Field Battle HUD |
  | 26-12 | find the end screens |
  | 29-11 | count the typed numbers |
  | 33-11 | building size estimate |
  | 34-07 | first 15 minutes with a friend |
  | 34-08 | a test death |

- **Closed in the merge:**

  | Closed | Moved into |
  |---|---|
  | 24-02 | 24-08 |
  | 24-12 | 24-04 |
  | 25-03 | 25-02 |
  | 31-11 | 18-19 |
  | 11-06 | 29-04 |
  | 06-14 | filing; owner branch 10 (10-07) |

- **198 tickets** got "keep as built" as their first option.
- **The council's blocker fixes** are in, and the old rule's wording ("before building") is updated to D159.
- **Checks:** 0 loops, 0 unknown links, coverage 0 gaps.
