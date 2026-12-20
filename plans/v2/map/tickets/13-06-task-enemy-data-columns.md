# Enemy data columns: check what reads them
Type: task
Branch: 13 Enemies and AI
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/E2-world.md section 1 and section 7 item 7; 00-state/C-data.md section 3 and section 9 ("unchecked" list)

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. Does any code read the `behavior` column of the unit rows (in `barbarians_beasts.json` and `army_units.json`)? Grep the scripts for the column name, including quoted and computed keys.
2. Do any reads reach `group_size_min` and `group_size_max`, by literal or by a computed key? (C-data lists them as having no literal reader, unchecked for computed keys.) Check `scripts/arena/wave_director.gd`, `enemy.gd` and `crowd_director.gd`.
3. Count the rows in each `role` value across both tables, and list the role values found.

## Facts it rests on
- The `behavior` column is text and is unread for the one row checked (E2 section 1: "barb_raider" row). (E2 section 1)
- `group_size_min` and `group_size_max` have no literal reader in code (C-data section 3).
- Unit rows each carry a `role` column (E2 section 1).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed; the table of role values and the readers go here)

## Findings
(Read-only check, 2026-12-19. Data read with Python; code searched with grep over `game/scripts`, `game/tests`, `tools`.)

**1. `behavior` column.** One reader: `game/scripts/ui/bestiary.gd:151` (`GameData.text(r, "behavior")`), appended to the creature's info text at `:152-155`; the bestiary is opened from `scripts/flow/run_director.gd:133`. No other script, test or tool reads it. No computed-key access to it found (the shared helpers `GameData.num/text` at `scripts/autoload/game_data.gd:95-102` take the key as a text argument, and every call I found passes a literal). It does not drive any enemy behaviour: it is display text only. Rows: `barbarians_beasts.json` 112 rows (all text, most unique); `army_units.json` 100 rows with only 5 distinct texts (20 rows each: "Rushes the player in packs and surrounds." for Melee; "Slow and heavy; attacks knock the player down. Pack leader." for Large; "Keeps 15-25 m away and backs off if approached." for Ranged; "Stays behind the front line and casts its patron god's element." for Magic; "Charges in, tramples, then circles back for another charge." for Cavalry). (Boss row text not unique in that table's 1 Boss.)

**2. `group_size_min` / `group_size_max`.** No reader: the string `group_size` appears nowhere in `game/scripts`, `game/tests` or `tools` (checked `wave_director.gd`, `enemy.gd`, `crowd_director.gd` among them). No computed key found: there is no loop over unit columns and no string-built key in `scripts/arena` or `scripts/enemies` (only specific writes such as the giant scale at `enemy.gd:1780-1784`). Both columns exist on all 212 rows (112 + 100), none null. Not checked: the old spreadsheet-to-JSON tool outside the repo (none here per CLAUDE.md).

**3. `role` counts.**
| role | barbarians_beasts | army_units | total |
|---|---|---|---|
| Melee | 68 | 20 | 88 |
| Large | 27 | 19 | 46 |
| Ranged | 3 | 20 | 23 |
| Magic | 3 | 20 | 23 |
| Cavalry | 1 | 20 | 21 |
| Boss | 9 | 1 | 10 |
| Miniboss | 1 | 0 | 1 |
112 + 100 = 212 rows; 7 role values.
Where `role` is read (so the values matter): `enemy.gd:120` (default "Melee"), `:189` (only Melee/Ranged/Magic stay "person"), `:589` (Boss stands its ground), `:634` (Melee or Cavalry), `:1283, :1310` (Magic), `:1467` (Ranged); `wave_director.gd:90` (Magic); `grabber.gd:44`; `hud.gd:158` (Boss/Miniboss big bar), `:452`; `model_registry.gd:180`; `encounter_system.gd:118, 126, 143, 153` (Large; `ROLE_WEIGHT`); `war_chest.gd:46-47`; valley code `valley.gd:661-679, 747, 947`, `village.gd:189-191`, `world_events.gd:144, 258`; `bestiary.gd:153`.
Also: `attack_range_m` > 5 makes an enemy a shooter in code (`enemy.gd:1206`), independent of `role`: rows over 5 m: 9 in barbarians_beasts, 40 in army_units (so Ranged-role count and shooter count differ).
