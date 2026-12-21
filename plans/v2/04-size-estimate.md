# 2.0 build size estimate (ticket 33-11)

Written 2026-12-21, when planning ended. It is a guess, not a decision.

## How it was made

- **Your time is the limit.** You have 5 to 10 hours a week and no deadline (brief). Claude writes the code (D13), so a week's progress depends on four things: how many sessions you can run, how long you spend playtesting, how many models you make, and how fast you answer.
- **A week here means one week at 5 to 10 hours.** Each range runs from the 10-hour pace (the low number) to the 5-hour pace (the high number).
- **There is no past build to measure against.** The council's 28 to 60 weeks was a planning estimate (03-council.md), and planning in fact took about two days once tickets were bundled. So treat every range below as rough.
- **What each piece contains** comes from the closed tickets: their D rows in `00-decisions-ledger.md`.

## Ranges per piece, in build order (D476)

| Piece | Weeks | What makes it that size | Rests on |
|---|---|---|---|
| 0. Before building | 3-6 | Look prototype (looks A and B), destruction bench, physics-interpolation scene, the movement, camera and hit-stop recordings, revisiting the provisional answers they touch, deleting `gen/` and its tools, merging into main | D416, D402, D469, D353, D362, D367, D240, D477 |
| 1. Play with its Tutorial | 12-24 | No classes, so weapons balanced to equal damage per second and everyone parries; pickable wall weapons; capped reserve; the Colosseum rebuilt from your pieces, with destruction milestones A to D and the diggable pit; first sounds and effects; Settings screen; smoke test | D204, D210, D284, D206, D255, D391, D405, D407, D440, D451, D465 |
| 2. Pantheon Valley | 14-30 | Main mode (D224): shrines as a random respawn event, opening clip removed, tables cut (home base, starting options), the 4 camp types wired, tribe trade, real navigation, the Colossus in the final battle, cosmetic valley digging, gift rows trimmed, race pick only, H key for potions | D277, D250, D200, D213, D218, D202, D254, D388, D404, D288, D214, D217 |
| 3. Field Battle | 6-14 | Paper fights ported, archers, mages and large units, rout at 90%, HUD with army numbers, morale and rout, the five maps rebuilt from your pieces | D257, D298, D258, D329, D177 |
| 4. Finish | 4-8 | Music in four places, gamepad map and focus, five accessibility options, release build without cheat keys, credits file, a friends-and-family playtest round | D447, D455, D452, D344, D272, D314 |
| **Total** | **39-82** | About 9 months to 1.6 years | |

## What could move it

- **Models are the biggest unknown.** You make the modular pieces and the player body (D458). Each map waits on its pieces (D459), so the pace of your modelling may set the pace of everything else.
- **The provisional answers (129)** may change once the prototypes and recordings exist. Any answer that changes adds work to its piece.
- **Replacing every generated model (D240)** touches every enemy, villager and prop. Polyfork and free sources (D419, D458) keep that mostly to finding and importing, but every model still has to be checked and fitted.
- **Playtests:** 3 runs per mode before a result counts (D314). Long valley runs of 2-4 hours (D276) take a large share of a 5-hour week.

## Next

Merge valley-mode into main (D477), then start piece 0.
