# Morale, routs and the rally banner
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: Allies, factions and armies: earlier decisions
Needs from other branches: none
Sources: 00-state/E2-world.md section 3; 02-breadth.md (15: battle system)

## Question
How do morale, routs and the rally banner work in a 2.0 field battle? The choices are: Keep as built: the morale, rout and banner rules as they are today; keep the rules as they are today; change when an army routs; change how fast a banner strengthens allies; or other.

## Facts it rests on
- Routing: `ROUT_AT := 0.8` (the army routs when 80% have fallen, `field_battle.gd:42`); `FLEE_TIME := 6.0` (`field_battle.gd:44`) (E2 section 3).
- Morale numbers: `banner_rout_per_sec 0.01` and `banner_rout_cap 0.1` (`combat_tuning.gd:823-824`) (E2 section 3).
- A rally banner speeds and strengthens allies within reach (E2 section 3).
- Regiment retarget and break numbers are tuning values present in valley-mode (E2 section 3).

## Resolution
Closed 2026-12-21 (D258). "make it 90%". Field battle morale: an army routs when 90% of it has fallen (ROUT_AT 0.8 -> 0.9, read as the rout threshold); fleeing (6 s) and the rally banner (speed and strength near it, +1%/s enemy rout chance up to 10%) stay as built.
