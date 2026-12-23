# Write the code map
Type: wayfinder:task (AFK) · Status: closed · Assignee: Salten99 · Blocked by: Clear the junk

## Question

Write `docs/CODE_MAP.md`, a high-level map of how the game works, explained thoroughly in plain terms. Cover:
- The flow from the start menu through a run.
- Each folder (arena, autoload, combat, enemies, player, ui, visual) and its key scripts.
- How a hit travels from the input to the damage, the reaction and the effects.
- Where the tuning and data live, and how the tests work.
- The "why" behind each design choice.

## Resolution (2026-11-24)

Written: [docs/CODE_MAP.md](../../../docs/CODE_MAP.md). It has 13 sections:
- Godot basics.
- The folders.
- A run from the menu to death.
- The autoloads.
- The player (input, states, movement, attacks, spells, grab and chain).
- A hit, step by step.
- Enemies and taking turns.
- Models and animation.
- Effects.
- What to edit.
- The tests.
- The rules the code keeps.
- Known rough edges.

Each part says why it's built the way it is. The flows were traced with file:line references on 2026-11-24.
