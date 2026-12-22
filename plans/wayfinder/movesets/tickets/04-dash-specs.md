# Dash specs per god
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: Infrastructure inventory, Dash and double-jump input

## Question

What exactly does each god's dash do? Forge leaves a fire trail; Ice slides 9 m on ice that slows; Storm teleports 5 m and shocks; Earth raises spikes that follow you; Sand leaves quicksand that drags enemies under. For each, settle: i-frames, distance, what it reuses, starting numbers, and what 'dragged underground' does (removed? stuck? damage?).

## Resolution

> Resolved by Claude on 2026-12-05 without grilling: the user asked for every ticket to be resolved and reported back. Each answer is the recommended option; review them in the report.

Every dash keeps the base dodge: `dodge_speed` 21.5, 0.22 s, 0.2 s of i-frames, 15 stamina. Effects that touch enemies use `god_move_dash_damage` (8) unless the row says otherwise.

| God | Dash | Build | Starting numbers |
|---|---|---|---|
| Forge | **Flame trail.** Ember Dash, plus burning patches left on the ground behind you that set on Fire anyone who walks in | `_update_dash` already drops a fire visual every 3 frames. Make each patch a short-lived burning ground (the Magma burn) | patches last 2.5 s, 1 m radius, 5 damage per 0.5 s, Fire status |
| Ice | **Ice Slide.** It replaces the dodge's movement: you slide 9 m on ice that slows enemies standing on it for 3 s. Frost Dash's shatter of a chilled enemy stays | `Spells._slide` (from the old E row), started from `on_dodge`. Keep the dodge's i-frames | as in the row: 9 m, 3 s slow, 1.5 m |
| Storm | **Teleport 5 m.** You vanish and reappear 5 m ahead, and every enemy on the line between gets shocked | set the position after a ray check (stop before walls), then hit along the segment. Bolt Step's speed boost is dropped | 5 m, 1.2 m line width, 12 damage, Lightning status |
| Earth | **Spikes follow you.** Stone spikes burst up along your path, lift what they hit, and sink back | the spike helper in `UltimateFx` every 1.5 m; launch with `god_move_launch` | a spike every 1.5 m, 1.2 m radius, 10 damage, sinks after 1 s |
| Sand | **Quicksand.** A quicksand patch opens where you dashed from. Enemies in it are pulled to its middle and sink (they're stuck and take damage). One killed there vanishes underground | a new hazard (`combat/hazard.gd`) with a pull and stuck state, plus the `sand` status. "Dragged underground" means stuck and sinking, and a kill there removes the body | 3 m radius, 3 s, pull 4 m/s, stuck while inside, 6 damage per 0.5 s |

Rock Armor and the old Stone Pillar dodge move out of the dash (the pillar goes to Earth's double jump).
