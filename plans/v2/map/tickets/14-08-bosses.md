# Bosses per arena setting and valley
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Waves, encounters and bosses: earlier decisions
Needs from other branches: 16-02 Which maps 2.0 ships + 16-03 What each 2.0 map is for, and its size and layout (which map each arena setting is played on)
Sources: 02-breadth.md (14: settle the bosses); 00-state/E2-world.md section 2; 00-state/G-animation.md section 10

## Question
Which boss does each arena setting use, does the valley have its own bosses, and does a boss still come every 5th wave? The choices per setting are: Keep as built: the boss each arena setting lists today; keep the boss listed today; change it to another row of the data; drop the boss.

## Facts it rests on
- Boss per arena setting (`endless_arena.gd:60-79`): Colosseum `human_hired_ogre`; Western Town `horde_minigun_demon` (large `horde_troll`); Fantasy Forest `monster_wendigo` (large `horde_troll`); Medieval Castle `monster_colossus` (E2 section 2).
- Boss every 5th wave (`BOSS_EVERY := 5`, `endless_arena.gd:31`) (E2 section 2).
- Boss rows: `barb_warlord`, 400 hp, 22 damage, "calls reinforcements at 50% h..." (row text cut off in the read, unchecked). Ogre Gladiator, 220 hp, 27.5 damage, knocks you down (`army_units.json`) (E2 section 2).
- The Colossus is covered by its own tickets (below).

## Resolution
Closed 2026-12-21 (D289). "Take all three". The Colosseum keeps its listed boss every 5th wave; valley bosses stay as built.
