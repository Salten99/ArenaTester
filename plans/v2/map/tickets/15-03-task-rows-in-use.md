# Army and villager rows in use: check at runtime
Type: task
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/E2-world.md sections 3 and 12 (unchecked items); 00-state/C-data.md sections 1 and 3

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. Which `army_units.json` row ids the field battle uses (`scripts/arena/field_battle.gd`, the `FOES`, `KINDS` and `ORDER` constants, lines 18-28), and which the valley armies use (`scripts/world/encounter_system.gd`, `scripts/valley/valley.gd`, `scripts/valley/world_events.gd`).
2. Which `tribe_members.json` rows `scripts/valley/village.gd` places in a village at runtime.
3. Which roles from `army_units.json` (Melee, Ranged, Magic, Boss) are used by any army, and which rows have no army use.
4. The columns `home_base_job` and `behavior_in_combat` of `tribe_members.json` (C-data says no literal reader): are they read by any code?

## Facts it rests on
- `army_units.json` has 100 rows with roles Melee, Ranged, Magic and Boss (E2 section 3).
- `tribe_members.json` has 80 rows (elders, artisans, soldiers) (E2 section 3).
- Field battle constants: `FOES = [horde_skeleton_warrior, orc_axe_warrior]` and an ally unit `human_man_at_arms` (`field_battle.gd:18-19`) (E2 section 3).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed; the lists go here with file:line)


## Findings
Read-only, from the code and data (no Godot run). Paths are under `game/`. Note two corrections to the ticket's facts: `army_units.json` has six roles, not four (Melee 20, Ranged 20, Magic 20, Cavalry 20, Large 19, Boss 1); and `tribe_members.json` has no soldiers: its 80 rows are 4 per race (20 races) with archetypes Elder, Artisan, Laborer, Mystic (e.g. dwarf: `dwarf_thane`, `dwarf_runesmith`, `dwarf_miner`, `dwarf_stone_speaker`).

**1. Rows used by the armies**
- Field battle (`scripts/arena/field_battle.gd`): ally `human_man_at_arms` (`:18`), foot `horde_skeleton_warrior` + `orc_axe_warrior` (`:19`, `KINDS.foot`, `:22`), archers `horde_goblin_archer`, mages `monster_gorgon`, large `horde_troll` + `monster_cyclops` (`:23-25`). Only `human_man_at_arms` and `orc_axe_warrior` are `army_units` rows; the other five are `barbarians_beasts.json` rows. `ORDER` (`:28`) only picks the kind of each regiment.
- Valley fights against a tribe or the evil tribe (`world/encounter_system.gd:82-95,104-112`): the pool is every `army_units` row of that race (all five roles), weighted by role (`ROLE_WEIGHT`, `:13`: Melee 5, Ranged 3, Magic 2, Cavalry 1, Large 1, Boss 0; Cavalry/Large only after wave 1, `:155`); the mini boss is the race's Large unit (`:116-120`). Count Fuckula's horde uses `barbarians_beasts` rows of faction Horde instead (`:111`).
- Valley, your side: your allies in the final battle take the Melee/Ranged/Magic rows of your race and of each allied race (`valley/valley.gd:679,747`); converted tribes' Melee/Ranged/Magic rows join the enemy line (`valley.gd:661`); the war chest spawns the first Melee row and the first Large row of your race (`run/war_chest.gd:45-55`). Only the dwarf is playable now (`autoload/game_data.gd` `PLAYABLE_RACES`).
- Village guards: the first row of each role, Melee x3, Ranged x2, Magic x1 for a tribe (`valley/village.gd:15,181-196`); evil lands use the horde's rows, Melee 4, Ranged 2, Magic 1, Large 1 (`:16`).
- World events: caravan friends take Melee/Ranged rows `army[k % size]` (`valley/world_events.gd:144`); another event posts the first Melee row of a race twice (`:258-262`).
- Custom battle (`valley.gd:906,941-950`): the first row of each role (Melee, Ranged, Magic, Large, Cavalry) per race, as many as the player picks.
- Not read at runtime: which races actually come up as the enemy in a given run (depends on the seed; unchecked).

**2. `tribe_members.json` rows placed by `valley/village.gd`.** `_spawn_villagers(count)` takes `members[i % members.size()]` for the village's race (`village.gd:162-173`): a full village makes 10 villagers (`:17,73`), so all 4 members of the race appear (Elder, Artisan, Laborer, Mystic, the first two twice). A hamlet makes 3 (`:18,61`), so the Elder, Artisan and Laborer, not the Mystic. A corrupted village makes none (guards instead, `:70-71`). Also used elsewhere: `world_events.gd:148-151,254-257,336-339` (event bystanders; falls back to human members, `:338`). So all 80 rows can appear; only the Mystic of a race that never has a full village would never show (not checked per run).

**3. Roles used.** Melee, Ranged, Magic, Cavalry and Large are all reachable (see 1). The one Boss row, `human_hired_ogre`, has weight 0 in the wave pick (`encounter_system.gd:13`), is never picked as a mini boss (that is the Large unit), and is not used by any army; the code that names it is the endless arena's boss list (`arena/endless_arena.gd:36,64`) and tests (`tests/tests_combat.gd:1015,1171,1439`). Cavalry rows: pool members only after wave 1 and the custom battle; the table's `mount_id` is outside this ticket. Rows with no army use: `human_hired_ogre` only, by static reading.

**4. `home_base_job` and `behavior_in_combat`: not read by any code** (grep over `scripts/` and `tests/` finds neither). The other free-text columns `settlement_role` and `look_notes` are not read either. `archetype` is read only as a test that a row is a civilian (`enemies/enemy.gd:118`, `unit.has("archetype")`), not for its value. `model_file` is read through `model_registry.gd` (`:143,194`).
