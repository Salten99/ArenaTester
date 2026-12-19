# Army and villager rows in use: check at runtime
Type: task
Branch: 15 Allies, factions and armies
Status: open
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
(empty until closed; the lists go here with file:line)
