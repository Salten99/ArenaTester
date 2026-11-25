# Clear the junk
Type: wayfinder:task (AFK) · Status: open · Assignee: — · Blocked by: —

## Question

Remove what's left over so the codebase is honest:
- Root screenshots and `shots/`: move them to a gitignored folder.
- The unused scenes `gladiator_arena.tscn` and `fire_dragon_preview.tscn`: confirm neither is used, then delete them.
- Old Pantheon Valley comments in breakable, enemy, race_active and hud; valley text in gods.json and races.json; and stale docs (REWORK_PLAN.md, ARCHITECTURE.md).
- Ask the user whether to commit or discard the uncommitted `ice_snake.blend`.

Tests must still pass.
