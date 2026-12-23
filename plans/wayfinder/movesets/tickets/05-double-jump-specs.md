# Double-jump specs per god
Type: wayfinder:grilling (HITL) · Status: closed · Assignee: Salten99 · Blocked by: Infrastructure inventory, Dash and double-jump input

## Question

What exactly does each god's double jump do? Forge rocket jumps into a landing shockwave; Ice launches higher on icicles that hit below; Storm sends lightning from your feet; Earth launches on a pillar under you; Sand blasts up. Settle the height boost, who gets hit below, and the damage per jump, given there is no cooldown and spamming must not be abusable.

## Resolution

> Resolved by Claude on 2026-12-05 without grilling: the user asked for every ticket to be resolved and reported back. Each answer is the recommended option; review them in the report.

There's no cooldown, so spamming is held back by **once per airtime**: you have to land to get it back. Every double jump hits only enemies **below or near you** (within the radius, from your height down to the ground), and an enemy can't be hit by the same god's double jump again within 1 s.

| God | Double jump | Build | Starting numbers |
|---|---|---|---|
| Forge | **Rocket Jump.** A flame launches you up and ahead, and you land in a fire shockwave | `GodMoves.rocket_jump`, unchanged, now on the double jump | the row: 70 landing damage, 3.9 m; up 16, forward 9 |
| Ice | **Ice Jump.** Icicles shoot from your feet, launch you higher and stab what's below | `Spells._icicles` at your feet, plus an upward push | up 14, 2.5 m, 20 damage, Ice status |
| Storm | **Lightning from your feet.** A bolt fires down from your feet as you go up | `ElementFx.area` Lightning, plus a bolt drawn to the ground | up 13, 3.6 m, 20 damage (row), Lightning status |
| Earth | **Stone pillar under you.** It launches you and anyone caught on it | the Stone Pillar from today's `on_dodge`; it bursts from the ground under you, even in the air | up 11 (`god_move_pillar_up`), 2.5 m, 30 damage (row), launch |
| Sand | **Sand blast.** A blast of sand drives you up and hits all below | the same pattern as Storm, with sand chunks | up 13, 3 m, 18 damage, Sand status |

The sheet's double-jump cooldown column is ignored.
