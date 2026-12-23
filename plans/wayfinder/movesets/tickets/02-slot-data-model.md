# Slot data model
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: Infrastructure inventory

## Question

How do the five slots live in the data and in AbilityRunner? Which slot names go in the JSON (Special, Double Jump, Dash), how does the Movement slot move over, which god ids are used, how does the spreadsheet round-trip carry Sand, and which cooldowns apply (double jump: none; dash: the dodge's own)?

## Resolution

Grilled 2026-12-05.

- **Ids:** the game's ids win. The sheet's ids map back onto them: `ice_god` → `snow_god`, `earth_god` → `animal_god`, `sand_god` → `desert_god`. A row that already exists keeps its `ability_id`, and a new row gets `<god>_<slot>` (for example `snow_special`). Nothing in the code is renamed. The downloaded sheet must be brought into line with these ids before `save_moves_sheet.bat` runs. `desert_god` leaves `SHELVED_GODS` and joins `KEPT_GODS` in `moves_sheet.py`.
- **Rows:** each god gets five rows, with the slots `Signature`, `Special`, `Double Jump`, `Dash` and `Ultimate`. `Movement` is gone: today's Movement rows become the slot their move moves to (Rocket Jump → Double Jump, Ice Slide → Dash, Earth Surf → open, see the map). AbilityRunner casts Signature, Special and Ultimate. GodMoves reads the Dash and Double Jump rows for their numbers.
- **Cooldowns:** Special uses the sheet's `cooldown_s`. Double Jump has none. Dash uses the existing dodge cooldown and stamina, and the sheet's column is ignored.
- **Keys:** the E action is renamed `ability_movement` → `ability_special`, with the labels "Signature ability" for Q and "Special ability" for E. The HUD shows Q / E / R as Signature / Special / Ultimate. Code still to touch: `controls.gd`, `player_input.gd`, `player.gd` (the slot maps and stamina), `hud.gd`, `ability_runner.gd` (`remaining`, `_leap`, the lunge), and the tests in `tests_player.gd` and `tests_spells.gd`. A saved rebinding of E goes back to E.
