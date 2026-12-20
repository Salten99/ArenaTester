# Colossus: check its model name resolves
Type: task
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/G-animation.md section 10 and section 11 items 4 and 6; 00-state/E2-world.md section 2

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. The Colossus row `monster_colossus` in `data/barbarians_beasts.json` (line 1003 per E2): its `model_file` value and its rig value.
2. Whether that model file exists under `game/models/` (G says no file is named `monster_colossus*`; the only colossus model found is `gen/unit_angel_marble_colossus.glb`). Say how the model is resolved, if it is, through the data tables.
3. What the game shows if the file does not resolve (for example a fallback model, or nothing). Read the model loading code path for enemies.
4. Grep `game/tests` for `colossus` and list the tests found (E2 section 2 says test_arena spawns it at `test_arena.gd:86`).

## Facts it rests on
- `COLOSSUS := "monster_colossus"` at `endless_arena.gd:33`; the comment calls it a stand-in model (G section 10).
- The Colossus is in the Medieval Castle setting only (`endless_arena.gd:77`) (E2 section 2).
- The only colossus model file is `gen/unit_angel_marble_colossus.glb`, a generated model (G section 10).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed; the resolution path and the fallback go here)


## Findings
Read-only check, no Godot run, no edits.

**1. The row.** `game/data/barbarians_beasts.json:1003` is `monster_colossus`: faction Beast, role Boss, hp 720, damage 34, `model_file` = `monster_stone_giant.glb`, `rig_type` = "Colossus humanoid (stone)". The description says "Stand-in model until its own is made." (The row is not a `monster_colossus*` file name; the row points at another model.)

**2. Does the file resolve? Yes.** `game/models/gen/monster_stone_giant.glb` exists (with its `.import` and a paint png). So G's note is right that no file is named `monster_colossus*`, but nothing looks for one: the name comes from the `model_file` cell. Path through the code:
- `scripts/enemies/enemy.gd:146-147`: the row has no `race_id`, so it is not "living"; the look is `ModelRegistry.for_unit(unit_id)`.
- `scripts/visual/model_registry.gd:142-146` (`own_unit`) reads `model_file` from the unit row, then `own()` (`:51-62`) looks in `models/own/`, then people folders, then `models/gen/` (found here), then `models/free/`.
- The beast route (`enemy.gd:148`) is not taken: the id starts with `monster_`, not `beast_`/`animal_`, and is not in `ModelRegistry.BEASTS` (`model_registry.gd:188`). So it is built as a `CharacterModel` (`enemy.gd:157-163`), scaled by `size_scale`.
- Size: `enemy.gd:122` gives it `colossus_scale` (default 5.0, `combat/combat_tuning.gd:764`) because `rig_type` starts with "Colossus" (`enemy.gd:106-107`). The `unit_angel_marble_colossus.glb` (and the elf/minotaur colossus models) in `models/gen/` are not referenced by this row. So the Colossus looks like the Stone Giant, at 5x a man. The Stone Giant itself is also used by the Rocky hills biome (`valley/wilds.gd:50`) and is in the arena's hits-to-kill list (`endless_arena.gd:36`), so the two look identical.

**3. If it did not resolve.** `own()` returns "" → `own_unit` returns {} → `for_unit` falls back by role (`model_registry.gd:166-184`): role Boss is treated as "Large" → `barb_warlord.glb` (via `barbarian_of_any_race`, which can pick a race version at random). If even that is missing, `enemy.gd:165-167` builds the plain capsule with a glowing visor (`_build_capsule`, `enemy.gd:198`). Not the current case.

**4. Tests mentioning colossus** (`game/tests`): only `tests/tests_combat.gd:1453-1475`, `test_chain_colossus` (registered at `tests/test_runner.gd:28`). It spawns `EndlessArena.COLOSSUS` and checks the size is `colossus_scale`, that the chain picks it at a shoulder hook point, that it hooks on and the hook moves with the body, and that you can let go. No test checks which model it shows. The spawn E2 mentions is in game code, not a test: `scripts/arena/test_arena.gd:85-86` (key B spawns it). Other users: `endless_arena.gd:33` (const), `:36` (40 hits to kill), `:77` (Medieval Castle roster boss); chain hook points are placeholders (`player/chain.gd:55-56`: "Placeholder until its model has them").
