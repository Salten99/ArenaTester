# Clear the junk
Type: wayfinder:task (AFK) · Status: closed · Assignee: Salten99 · Blocked by: —

## Question

Remove what's left over so the codebase is honest:
- Root screenshots and `shots/`: move them to a gitignored folder.
- The unused scenes `gladiator_arena.tscn` and `fire_dragon_preview.tscn`: confirm neither is used, then delete them.
- Old Pantheon Valley comments in breakable, enemy, race_active and hud; valley text in gods.json and races.json; and stale docs (REWORK_PLAN.md, ARCHITECTURE.md).
- Ask the user whether to commit or discard the uncommitted `ice_snake.blend`.

Tests must still pass.

## Resolution (2026-11-24)

- **Screenshots:** the root PNGs moved into `shots/`, which is now gitignored.
- **Scenes:**
  - Deleted `fire_dragon_preview.tscn`, which nothing used.
  - **Kept** `gladiator_arena.tscn`: `arena.gd` loads it as the arena's world, so it was never junk.
- **Dead valley code:** removed the breakable-buildings half of `breakable.gd` (`attach_building`, `strike`, `nearest`, `_cut_up`, `_knock_off`; about 170 lines). Nothing called it.
- **Comments:**
  - Removed the Pantheon Valley comments from enemy.gd and hud.gd.
  - race_active.gd now has a `shortcut:` note saying it will be removed with the race actives.
- **Docs:** deleted `docs/REWORK_PLAN.md`. All seven of its phases are done and this map replaces it. `game/ARCHITECTURE.md` is kept as the technical reference Claude reads; the code map is the plain-language guide.
- **Left alone:**
  - The "valley" lore lines in gods.json and races.json belong to a shelved god and to races, which are hidden data.
  - `ice_snake.blend` still has uncommitted changes. It's the user's file; ask before committing or discarding it.
- Also committed two Godot `.uid` files that were missing from git.
- Tests: 933 checks pass.
