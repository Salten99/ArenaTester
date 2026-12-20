# Enemy roster for 2.0
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Enemies and AI: earlier decisions
Needs from other branches: 16-03 What each 2.0 map is for, and its size and layout (which map or setting each arena enemy roster is used on); 03-02 Modes and flow: which modes stay and what happens to the rest (which modes use which roster)
Sources: 02-breadth.md (13: trim); 00-state/E2-world.md section 1; 00-state/C-data.md section 1 and 7; L-paper-trail.md section 2.1 (old ticket 09 "race enemies", stale in part: orc and minotaur as enemies)

## Question
Which enemy types does 2.0 keep, and in which mode does each one appear? The data holds far more types than any mode uses today. The choices are: Keep as built: every row in the enemy tables, as the data holds them today; keep every row in the enemy tables; keep only the types the arena and the valley use today (listed below); or trim to a named list that the user gives.

## Facts it rests on
- `data/barbarians_beasts.json` has 112 unit rows (barbarians, beasts, monsters, the Colossus). `data/army_units.json` has 100 rows (soldiers for armies and the field battle). `data/tribe_members.json` has 80 rows (villagers, not enemies). `data/evil_tribe.json` has 21 settings and no unit rows. (E2 section 1; C-data section 1)
- Arena roster in code: `scripts/arena/endless_arena.gd:9-53` names the caster `monster_gorgon`, the shooter `horde_goblin_archer`, the alternates `horde_goblin_warrior` and `horde_troll`, and the Colossus `monster_colossus`. Base units in `scripts/arena/wave_director.gd:10-13`: `horde_skeleton_warrior`, `barb_berserker`, `monster_cyclops`, `arcadian_beastman`. (E2 section 1)
- Field battle foes are `horde_skeleton_warrior` and `orc_axe_warrior` (`scripts/arena/field_battle.gd:19`). (E2 section 3)
- Shelved gods are not in this roster question; their statuses belong to branch 11. (C-data section 2)
- Old ticket 09 (race enemies) is stale in part: its orc and minotaur demo list is overtaken. (L-paper-trail section 2.1)

## Resolution
Closed 2026-12-20 (D180). The user: "Keep as built". Enemy roster kept as built: every row stays in the data; each mode keeps the types it uses today, and trimming waits until each mode is built. The Minigun Demon, Wendigo and Colossus lose their arena boss slots with D177.
