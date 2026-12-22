# Dash and double-jump input
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: Infrastructure inventory

## Question

How do the new inputs fit the current movement? This covers the mouse side button already taps to dash and holds to slide, and Ctrl dodges too (keep both?), how a double jump sits alongside the charged jump and the wall jump, and whether a plain double jump exists for every god or only as the god move.

## Resolution

> Resolved by Claude on 2026-12-05 without grilling: the user asked for every ticket to be resolved and reported back. Each answer is the recommended option; review them in the report.

- **Dash keys:** keep them as they are. A tap of the mouse side button dashes, a hold slides, and Ctrl dodges. The tap and Ctrl both run the god's dash. There is no input change.
- **When the double jump works:** any time you're airborne (after a jump, falling off a ledge, after a wall jump), once until you land. A wall jump does not give it back.
- **How it fires:** an instant tap with no charge. The height comes from the move's row (or from tuning: `double_jump_velocity`, default 12, about half a charged jump's 22).
- **Always the god move:** there is no plain double jump. It cancels an air swing or a dodge, the same way a dodge cancels a swing.
- **Where it goes:** a `_double_jump_used` flag in `player.gd` beside `_jump_now`, cleared on the floor. Then `god_moves.on_double_jump(dir)` reads the god's Double Jump row.
- **Test:** one jump in the air, reset on landing, and it still works after walking off a ledge.
