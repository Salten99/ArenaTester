# Encounter data: check the columns and rows read
Type: task
Branch: 14 Waves, encounters and bosses
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/C-data.md section 3 and section 8; 00-state/E2-world.md section 6; 00-state/C-data.md section 4 (barbarian_camps has no reader)

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. For the 14 rows of `data/encounters.json`, list each row's id, its family (the prefix: `tm_`, `ct_`, `wg_`, `ba_`), and its type column.
2. Check whether each of these columns is read, by literal name or by a computed key (`row.get` with a variable): `enemy_count_min`, `enemy_count_max`, `time_limit_s`, `reward`, `reputation_change`, `reveals_god`, `valid_regions`, `repeatable`, `objective`, `description`. C-data lists them as having no literal reader.
3. Check how `scripts/arena/arena.gd` (line 386) uses the encounters table: which rows it reads, and in which mode.
4. Check whether any encounter row or camp names a unit that is not in the unit tables.

## Facts it rests on
- 14 encounter rows, families: raid defense, clear camp, escort caravan, hunt beast, border defense (`tm_`); champion duel (`ct_`); apostle in peril, war party, camp purge, shrine trial (`wg_`); raid home, first raid (`ba_`) (E2 section 6).
- `encounters` is read by `arena/arena.gd:386` and by several valley scripts (C-data section 1).
- `barbarian_camps` has no code reader (C-data section 4); branch 17 owns camps.

## Resolution
(empty until closed; the row table and the column readers go here)
