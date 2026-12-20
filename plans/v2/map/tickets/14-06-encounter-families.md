# Encounter families and their modes
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Waves, encounters and bosses: earlier decisions; Encounter data: check the columns and rows read
Needs from other branches: 17-06 Is there a home base in 2.0, and what is it for; 03-02 Modes and flow: which modes stay and what happens to the rest (the three modes and where encounters sit in each)
Informs: 17-07 What tribes do in 2.0 (the encounter families can be decided before what tribes do)
Informs: 17-05 What barbarian camps are for in 2.0 (the encounter families can be decided before what camps are for)
Sources: 02-breadth.md (14: clear encounters per mode); 00-state/E2-world.md section 6; 00-state/C-data.md section 4

## Question
Which encounter families does 2.0 keep, and in which mode does each one run: Pantheon Valley only, Play as well, or neither? The choices per family are: Keep as built: each family in the mode it runs in today; keep in the valley; keep in Play as well; drop; or other.

## Facts it rests on
- Families and row counts: raid defense, clear camp, escort caravan, hunt beast, border defense; champion duel; apostle in peril, war party, camp purge, shrine trial; raid home, first raid. 14 rows in total (E2 section 6).
- Play (the arena) reads the encounters table at `arena/arena.gd:386` (C-data section 1). What it reads is the task ticket's question.
- The brief's three modes are Pantheon Valley, Play (with Tutorial) and Field Battle (brief, scope in).

## Resolution
Closed 2026-12-20 (D201). "Keep as built". Encounter families kept as built: Tribe Missions, Champion Trial, Wild God, Barbarian and Evil Tribe, all in the valley; Play has none. The 4 never-spawned rows (tm_escort_caravan, tm_hunt_beast, ba_raid_home, ev_assault) stay in the data until branch 17 trims.
