# Seat 5: Level and encounter designer (branches 3, 13-19)

## 1. Top risks
1. **Rebuilding every map from pieces has no end point.** Branch 16 is "Rebuild" and 16-04 only picks the first map. Mitigation: define "map done" in 16-03 (layout, size, pieces placed, one test run) and ship only the maps 16-02 keeps. Everything else stays on today's layout until its turn.
2. **Maps wait on destruction measurements the user must run.** 16-04 and 18-25 depend on 18-21 (bench on the user's PC). If the bench slips, all level work slips. Mitigation: 18-21 gives one number, the largest piece count at a target frame time, and the user runs it in one session. Levels use that number as a fixed budget, not a waiting point.
3. **Unread code and unmeasured pacing.** About 3,100 lines of valley generation are unaudited (17-02). Zero deaths in 55 logged runs (STATE, E2/O) means run length and wave mix (03-04, 14-03) are guesses. Mitigation: 17-02, 14-02, 14-05 and 17-03 are all unblocked tasks; run them first, then decide length from one timed run per mode.

## 2. Missing or wrong decisions
- **Missing link:** 16-05 (field battle map size) lists only 31-03 as a need. It should also need 15-02 (paper fights). The paper design was written for the 400 m square; 160 m by 700 m changes it.
- **Missing decision on generated models:** 14-09 and 14-10 use `monster_colossus`, whose only file is `gen/unit_angel_marble_colossus.glb` (a generated model). D154 bans generated assets. 14-10 asks role and model but not "cut or replace". Add that.
- **Wrong question:** 13-04 asks to check the crowd cap, but its facts already say B13 chose "hold at range" on 2026-12-18. Turn it into a confirm-or-change question.
- **Unclear link:** 14-10 (Colossus role) should wait on 16-02 (which maps ship), since the Colossus appears only in the Medieval Castle setting. Unchecked whether it does.
- **Missing link:** 17-16 (swimming in valley) should need 06-11 (swimming). Unchecked against the ticket.

## 3. Assumptions I'd challenge
- The Colosseum is the right first map (16-04). It is the main arena today, but no pieces exist yet (18-12, the first kit, is open).
- The 2-4 hour valley run (17-11, D75) is still a target. It was marked UNCLEAR for 2.0.
- Four arena settings each need a boss and a wave mix (14-08, 16-02). That is four sets of tuning to close.
- Shrines and dungeons (17-10, 17-14) are worth keeping before 17-02 shows what the generator builds.

## 4. Recommendations
- Set 16-03's "map done" rule first, so 16-04 and 16-05 have an end point.
- Run first, with no blockers: 17-02, 17-03, 14-02, 14-05, 15-03, 13-06.
- Make 14-10 choose "cut or replace the Colossus" before any model work.
- Add 15-02 to the needs of 16-05; add 06-11 to 17-16 (unchecked).
- Keep 17-09 (tower gap) waiting on 06-04 (jump height). The 3.6 m and 4.3 m question depends on the jump.
- Keep 18-24 valley digging cosmetic first, as the plan suggests.

## 5. What I'd rule out
- Shipping all four arena settings (16-02). Keep the ones the modes use.
- Real collision for dug valley ground before the arena works (18-24).
- Porting paper fights into the valley before 16-05 picks a field size (15-02).
- Any generated Colossus or other generated model in 2.0 (D154).
- Keeping dungeons (17-10) if the audit finds no dungeon code.

Facts checked against the ticket and fog files for branches 3, 13-19, 02-breadth.md, 02-links.md and the STATE summary. Not checked: fog files for branches 13-19, the decisions ledger rows, and the source code (no code read, per the brief). Items marked "unchecked" need that check.
