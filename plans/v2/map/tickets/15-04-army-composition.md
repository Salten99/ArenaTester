# Army composition in a field battle
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: Allies, factions and armies: earlier decisions; Army and villager rows in use: check at runtime
Needs from other branches: 13-03 Enemy roles in a fight (the enemy roles, so each army type has a role)
Sources: 00-state/E2-world.md section 3; 00-decisions-ledger.md D91; 02-breadth.md (15)

## Question
Which soldiers make up the enemy army in a 2.0 field battle, and which make up your side? The enemy army in D91 has archers, mages and large units. Today the foe list has two types. The choices are: Keep as built: the two foe types the field battle has today; keep two foe types; add the archers, mages and large units named in D91; choose the list per map; or other.

## Facts it rests on
- Foes today: `horde_skeleton_warrior` and `orc_axe_warrior` (`field_battle.gd:19`). Your side: `human_man_at_arms` (`field_battle.gd:18`) (E2 section 3).
- Regiments: `REGIMENTS := 20`; `REG_COLS 5`; `REG_ROWS 4`; `SPACING 1.8` m; `FULL_FIGHTERS := 24` (`field_battle.gd:35-40`) (E2 section 3).
- D91: 400 enemy soldiers with archers, mages and large units (ledger D91, holds for the arena field battle).
- `army_units.json` has Ranged, Magic and Boss roles (E2 section 3).

## Resolution
Closed 2026-12-21 (D298). "Take all five". The Field Battle enemy army gets archers, mages and large units (D91), not only today's two foe types.
