# Crowd touch limit: how many can reach you
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Crowd touch limit: check the code; Enemies and AI: earlier decisions
Needs from other branches: 07-09 Camera: crowd readability, how close enemies read in a crowd (how close enemies read in a crowd); 08-20 Core combat: melee spacing, how close a fight gets (how close a fight gets)
Sources: 00-state/E2-world.md section 1; 00-state/N-bugs.md rows B13 and SCALE-4; 02-breadth.md (13: keep the crowd system)

## Question
How many enemies may be touching the player at once in 2.0, and do shooters count against that number? The choices are: Keep as built: one total limit of 6 touching, counting melee enemies only (full() today); keep a total limit of 6 for all enemies; set a limit per enemy type; keep the limit but let shooters stand outside it (as the B13 decision implies); or other.

## Facts it rests on
- `MAX_TOUCHING := 6` (`crowd_director.gd:87`); whether it is per token or total is answered by the check ticket (E2 section 1).
- Shooters are refused a token and hold at range (B13, decided 2026-12-18, code d1045ed; N row B13). `full()` still counts melee only.
- Crowd sizes: `battle_size := 35` on the field in an arena wave; the rest wait in the reserve (E2 section 1, `combat_tuning.gd:635`).
- Far crowd: soldiers past `crowd_impostor_range` are drawn as one MultiMesh per unit type (E2 section 1, `far_crowd.gd`).

## Resolution
Closed 2026-12-20 (D186). "Keep as built". Crowd attack limit kept as built: 4 melee attackers plus 1 shooter at a time (max_attackers, max_ranged_attackers), 8 on the field in Play; shooters without a turn hold at range (B13). MAX_TOUCHING 6 is the push-apart cap, not an attack limit (13-04 findings). Tuned after the Play playtest.
