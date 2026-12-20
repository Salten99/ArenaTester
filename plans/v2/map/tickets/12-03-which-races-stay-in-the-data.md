# Which races stay in the data
Type: grilling
Branch: 12 Races and the player's look
Status: closed
Blocked by: Do races exist in 2.0, and what do they do
Needs from other branches: 17-05 What barbarian camps are for in 2.0 (which camps use a race); 17-07 What tribes do in 2.0 (which tribes use a race)
Sources: plans/v2/00-state/C-data.md (START_HIDDEN_RACES, SHELVED_RACES); plans/v2/00-decisions-ledger.md D110, D71, D72

## Question
Keep as built (first option): the 20 race rows stay in the data as they are today, in their current groups.

Of the 20 race rows, which stay for 2.0? Choose per race: keep, park (row kept, not shown), or remove. The groups:
- Shelved in code, four: owl, elephant, dragon, fennec (D110 said set aside).
- Hidden from the start screen, six: gnome, gnoll, centaur, treekin, ratfolk, cat (valley).
- Playable, the dwarf (the only one you can start as, D72).
- The rest: elf, human, bird, orc, frog, minotaur, angel, demon, macaque.

Decide whether the four shelved races stay shelved, and what happens to the six hidden ones.

## Facts it rests on
- SHELVED_RACES holds owl, elephant, dragon, fennec (game/scripts/game_data.gd:29-30; C-data.md section 2).
- The rows stay in the JSON and load by id, so an old save with a shelved race still loads (C-data.md).
- Each race has a per-race look in the valley's model registry (C-data.md, races reader list).

## Resolution
Closed 2026-12-20 (D219). "Keep as built". All 20 race rows stay in their groups as built: owl, elephant, dragon, fennec stay shelved; gnome, gnoll, centaur, treekin, ratfolk, cat stay hidden from the start screen; the dwarf is playable; the rest are tribe peoples.
