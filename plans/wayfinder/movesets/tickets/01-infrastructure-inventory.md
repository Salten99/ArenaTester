# Infrastructure inventory
Type: wayfinder:task (AFK) · Status: closed · Assignee: Salten99 · Blocked by: —

## Question

For each of the 25 sheet rows, what existing code does it reuse (Spells shape, AbilityRunner, GodMoves, UltimateFx, FireDragon, WitchCircle, the lightning beam, Projectile, Hazard, status effects), and what is missing? Also check: is there any air jump today (none was found in player.gd); how the dodge key and Ctrl are bound in controls.gd; whether Godot can read the mouse side buttons (MOUSE_BUTTON_XBUTTON1/2); why the sheet's ids (ice_god, storm_god, earth_god, sand_god) differ from gods.json (snow_god…, desert_god); and how the shelved list and save_moves_sheet.bat must change for Sand. Output: one table, row by row.

## Resolution

Gathered by reading the code (2026-12-05), not by playing.

### Cross-cutting facts

- **The mouse side button is already the dash.** `MOUSE_BUTTON_XBUTTON1` is bound to `slide`. In the arena (`slide_dashes`) a tap dodges once, which already calls `GodMoves.on_dodge`, and a hold slides. Ctrl is also bound to `dodge`. So "the dash is the dodge on the side button" needs no input work; only each god's effect changes.
- **There is no air jump.** `player.gd` has the ground jump (charged), the wall jump and the slide jump, but no second jump. The double jump is new, in `player.gd` beside `_jump_now`.
- **There are three slots today.** AbilityRunner knows Signature, Movement and Ultimate, and the JSON has 3 rows per god. The Movement rows (E) hold moves the sheet puts elsewhere: Rocket Jump moves to the double jump, Ice Slide to the dash, and Lightning Beam is reshaped into Thunder Clap.
- **The sheet's ids don't match the game.** The downloaded sheet renamed every id: `forge_sig`, `ice_god`, `earth_god`, `sand_god`… The game uses `forge_eruption`, `snow_god`, `animal_god`, `desert_god`… Running `save_moves_sheet.bat` on it now would append 25 duplicate rows instead of replacing the existing ones. Only `forge_god` and `storm_god` match.
- **Sand is shelved.** `desert_god` is in `SHELVED_GODS` (`game_data.gd`) and is missing from `KEPT_GODS` (`tools/moves_sheet.py`). Its 3 JSON rows are empty placeholders (shape None). The `sand` status already exists: a 15 % slow and 40 % of attacks missing, for 4 s.
- **The animation names exist.** The sheet's names (`Ranged_Magic_Raise`, `Dodge_Forward`, …) are in the KayKit rig already in use.
- **Two spots don't work yet.** The ultimates with damage_type Sand fall through to `UltimateFx` (a tornado that wanders on by itself). Ember Dash's trail is only a visual that never burns anyone who walks in later.

### Row by row

Each row is marked **Exists** (only rename or adjust), **Reuse+** (built from existing parts, with something added) or **New**.

| God · slot | Sheet move | What it builds on | Status |
|---|---|---|---|
| Forge Q | Fireball | Spells `Magma` (`forge_eruption`) | Exists |
| Forge E | Flame Lance | AbilityRunner `_lance` (Beam) and `fx/fire/forge_fire_lance.tscn`. Add a chest circle (`UltimateFx.circle`) and a launch on each hit | Reuse+ |
| Forge 2×Space | Rocket Jump | `GodMoves.rocket_jump` (today on E) | Exists, moves to the double jump |
| Forge dash | Flame trail | Ember Dash (`_update_dash`). Add burning ground that lingers (reuse the Magma burn) | Reuse+ |
| Forge R | Dragons of the Forge | `_fire_ultimate`: 5 circles, **1** dragon (`FireDragon`). The sheet wants dragons on curves from all 5 | Reuse+ |
| Ice Q | 90° icicle fan | today `Rings`. `Spells._icicles` and the `Fan` geometry; icicles shrink with distance | Reuse+ (new shape) |
| Ice E | Icicle minigun | `Projectile` and `UltimateFx.circle` | New |
| Ice 2×Space | Ice Jump | `Spells._icicles` under you, plus the new double jump | Reuse+ |
| Ice dash | Ice Slide | Spells `Slide` (`snow_ice_slide`, today on E); replaces Frost Dash | Exists, moves to the dash |
| Ice R | Frost Serpent | `Spells._snake_ride` (it rides on a set path). Add WASD steering | Reuse+ |
| Storm Q | Lightning Strike | Spells `Strike` | Exists |
| Storm E | Thunder Clap | `Fan` bolts and `_lance`. The 5 bolts that lock on and chain are new | Reuse+ |
| Storm 2×Space | Lightning from your feet | `ElementFx.area` Lightning, plus the double jump | Reuse+ |
| Storm dash | Teleport 5 m | Bolt Step (a faster dodge). The teleport itself is new (set position, hit along the line) | Reuse+ |
| Storm R | Kaminari | Spells `Cage` | Exists |
| Earth Q | Stone spikes | `_erupt` (Spikes) | Exists |
| Earth E | Aimed stone pillar | The Stone Pillar code in `on_dodge`, cast at the aimed spot (`_erupt_spot`) | Reuse+ |
| Earth 2×Space | Pillar under you | The Stone Pillar in `on_dodge`, almost as it is. Rock Armor and Earth Surf (`earth_surf`) have no slot any more | Exists, moves |
| Earth dash | Spikes following you | The spike helper in `UltimateFx` along the dodge path | Reuse+ |
| Earth R | Crushing Pillars | Spells `Crush` | Exists |
| Sand Q | Giant sand fists | nothing; `sand` status only | New |
| Sand E | Sand waves | the `Rings` rolling ring, made directional | Reuse+ |
| Sand 2×Space | Sand blast up | the same pattern as Storm's double jump | Reuse+ |
| Sand dash | Quicksand trail | `combat/hazard.gd` and the status | New |
| Sand R | Sand Demon | the `UltimateFx` Sand tornado (visual only). Add steering, damage, fling and the crocodile head | New (mostly) |

**Count:** 7 exist, 13 reuse with additions, 5 are new. All five Sand moves need work.
